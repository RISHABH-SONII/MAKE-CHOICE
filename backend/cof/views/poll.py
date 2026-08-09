import os
import json
import uuid
from datetime import datetime
from flask.helpers import url_for
from flask.json import jsonify
import sqlalchemy
from werkzeug.datastructures import FileStorage
from werkzeug.utils import secure_filename
from cof.models.model import *
from flask import Blueprint, render_template, redirect, request, abort, flash
from cof.models import db
from flask_login import login_required, current_user
from cof.decorators import activate_required
import base64

poll = Blueprint('poll', __name__, url_prefix='/polls')

# Get the path of static folder
root_dir = os.path.dirname(os.path.dirname(__file__))
static_dir = os.path.join(root_dir, 'static')
UPLOAD_FOLDER = os.path.join(static_dir, 'poll_images')
ALLOWED_EXTENSIONS = {'png', 'jpg', 'jpeg', 'gif'}


def allowed_file(filename):
    return '.' in filename and filename.rsplit('.', 1)[1].lower() in ALLOWED_EXTENSIONS


def is_like(member_reaction):
    '''
    Filter condition to filter out the like reaction in the reaction list
    '''
    return member_reaction.reaction.name == 'like'


def can_live(poll):
    '''
    Decide if the poll can go live or not. The poll can only go live if it has at least 10  and hasn't gone live yet
    '''
    # Get the like list from the poll's reaction list
    if current_user.is_authenticated and current_user.role.name == 'admin':
        return True
    member_like_reactions = list(filter(is_like, poll.member_reactions))
    return len(member_like_reactions) >= 10 and not poll.is_live


def is_live(poll):
    '''
    Figure out if the poll is live or not. The poll is live only if it has been live less than or equal to 30 days
    ''' 

    if not poll.is_live:
        return False
    elapsed_time = datetime.now().date() - poll.created_at.date()
    if elapsed_time.days > 30:
        return False
    return True


def is_closed(poll):
    '''
    Figure out if the poll is closed or not. The poll is closed only if it has been live more than 30 days
    '''
    if not poll.is_live:
        return False
    elapsed_time = datetime.now().date() - poll.created_at.date()
    if elapsed_time.days > 30:
        return True
    return False


@poll.context_processor
def ends_in():
    '''
    Calculate the poll's remaining days
    '''
    def _ends_in(poll_created_at):
        elapsed_time = datetime.now().date() - poll_created_at.date()
        return 30 + 1 - elapsed_time.days
    return dict(ends_in=_ends_in)


@poll.route('/')
def index():
    '''
    Get all live posts, which has 10 or more votes
    '''
    statuses = ['live', 'closed', 'draft', 'scholar']
    status = request.args.get('status')
    # Default in-handler (200) so /polls/ is indexable; canonical must not target a 302.
    if status not in statuses:
        status = 'live'
    all_scholarpolls = db.session.query(ScholarPoll).order_by(ScholarPoll.created_at.asc()).all()
    all_polls = db.session.query(Poll).order_by(Poll.created_at.asc()).all()
    winners = db.session.query(Winner).all()
    ids = [i.scholarpoll_id for i in winners ]
    polls = None
    if status == 'live':
        scholarpolls=[poll for poll in all_scholarpolls if is_live(poll)]
        polls = [poll for poll in all_polls if is_live(poll)]
    elif status == 'closed':
        scholarpolls = [poll for poll in all_scholarpolls if  is_closed(poll) or poll.id in ids ]
        polls = [poll for poll in all_polls if is_closed(poll)]
    elif status == 'draft':
        scholarpolls=[]
        polls = [poll for poll in all_polls if not is_live(poll) and not is_closed(poll)]
    elif status == 'scholar':
        polls=[]
        scholarpolls = [poll for poll in all_scholarpolls if not is_closed(poll) and poll.id not in ids ]
       
    return render_template('poll/index.html', polls=polls,scholarpolls=scholarpolls)


@poll.route('/<int:poll_id>/<path:legacy_slug>', methods=['GET'])
def display_poll_legacy(poll_id, legacy_slug):
    """301 from old /polls/<id>/<slug> URLs to canonical underscore_title path."""
    poll = db.session.query(Poll).filter(Poll.id == poll_id).first()
    if poll is None:
        abort(404)
    return redirect(
        url_for('poll.display_poll', poll_underscore_title=poll.underscore_title),
        code=301,
    )


@poll.route('/<poll_underscore_title>', methods=['GET'])
def display_poll(poll_underscore_title):
    poll = db.session.query(Poll).filter_by(underscore_title=poll_underscore_title).first()
    # Titles ending in "?" store as "...?" but bare paths like /polls/foo (no %3F) 404; 301 to encoded canonical.
    if poll is None and not poll_underscore_title.endswith('?'):
        poll = db.session.query(Poll).filter_by(underscore_title=poll_underscore_title + '?').first()
        if poll is not None:
            return redirect(
                url_for('poll.display_poll', poll_underscore_title=poll.underscore_title),
                code=301,
            )
    if poll is None:
        abort(404)
    poll_id = poll.id
    if current_user.is_authenticated:
        vote = db.session.query(Vote).filter(Vote.member_id == current_user.id,Vote.poll_id == poll_id).first()
    
    
    title = poll.title.strip().replace(' ', '_').lower()
    # if poll_title != title:
    #     return redirect(url_for('poll.display_poll', poll_title=title))
    can_vote = current_user.is_authenticated and db.session.query(Vote).filter(Vote.poll_id == poll_id, Vote.member_id == current_user.id).first() is None and not is_closed(poll)
    if can_vote:
        return render_template('poll/poll.html', poll=poll, title=title)
    else: 
        return render_template('poll/poll.html', poll=poll, title=title) if not current_user.is_authenticated else redirect(url_for('poll.vote', poll_id=poll_id))

@poll.route('/edit/<poll_underscore_title>', methods=['GET', 'POST'])
def edit_poll(poll_underscore_title):
    # TODO: Create the edit.html page which is just a copy of the new poll page
    poll = db.session.query(Poll).filter_by(underscore_title = poll_underscore_title).first()
    if poll is None:
        if request.method == 'GET':
            abort(404)
        else:
            abort(400)
    if request.method == 'GET':
        return render_template('poll/edit.html', poll=poll)
    elif request.method == 'POST':
        poll.title = request.form['title']
        poll.description = request.form.get('description')
        poll.choice_a = request.form.get('choice_a')
        poll.choice_b = request.form.get('choice_b')
        poll.image = request.form.get('image')
        category = db.session.query(PollCategory).filter(
            PollCategory.name == request.form.get('category')).first()
        if category is None:
            abort(400)
        poll.category_id = category.id
        db.session.commit()
        return redirect(url_for('poll.display_poll', poll_underscore_title=poll.underscore_title))

from collections import Counter
@poll.route('/<int:poll_id>', methods=['GET', 'POST'])
@login_required
@activate_required

def vote(poll_id):
   
    if len(current_user.test_results) == 0:
        
        return redirect(url_for('test.index'))
    poll = db.session.query(Poll).filter(Poll.id == poll_id).first()
    if poll is None or not poll.is_live:
        abort(400)
    can_vote = db.session.query(Vote).filter(Vote.poll_id == poll_id).first() is None

    if can_vote:

        choice = request.form.get('choice')
    if request.method=='GET':
        vote = db.session.query(Vote).filter(Vote.poll_id == poll_id).first()
        if vote is None:
            return render_template('poll/report.html', poll=poll, vote=vote)
        choice = vote.choice
    if choice:
        option_a = db.session.query(Vote).filter( Vote.choice=='a',Vote.poll_id == poll_id).all()
        option_b = db.session.query(Vote).filter( Vote.choice=='b',Vote.poll_id == poll_id).all()
        personality = db.session.query(Personality).filter( Personality.id== current_user.test_results[-1].personality.id).first()
        same_cat_votes = db.session.query(Vote).filter(Vote.poll_id == poll_id, Vote.choice==choice,Vote.personality_id==current_user.test_results[-1].personality.id).all()
        same_cat_diffvotes =  db.session.query(Vote).filter( Vote.poll_id == poll_id,Vote.choice!=choice,Vote.personality_id==current_user.test_results[-1].personality.id).all()
        all_same_votes = db.session.query(Vote).filter( Vote.choice==choice,Vote.poll_id == poll_id).all()
        same_person = db.session.query(Vote).filter(Vote.poll_id == poll_id,Vote.personality_id==current_user.test_results[-1].personality.id).all()

        member = db.session.query(Member).filter(Member.id == current_user.id).first()
        personalities = db.session.query(Personality).all()
        if member is None:
            abort(404)
 
        title = poll.title.strip().replace(' ', '_').lower()
        v = [i for i in same_cat_votes]                
        d = Counter(all_same_votes)
        p = [i for i in same_person]
        n = [i for i in same_cat_diffvotes]
        a = [i for i in option_a]
        b = [i for i in option_b]

        if not d:
            ans =""
        else:
            
            d = max(d, key = d.get) 
            
            ans="You are generally '"+ personality.int_ext +"' and make decision based on '"+personality.sen_feel_intu_think +"'. In  "+d.poll.category.name+" kind of issues you are more '"+d.personality.int_ext+"' and decide based on '"+ d.personality.sen_feel_intu_think+ "'"  
            
        if request.method=='POST':
            vote = Vote(poll_id= poll_id,member_id=current_user.id,report=ans, choice=choice, personality_id=current_user.test_results[-1].personality.id,same_cat_votes=len(v),same_cat_diffvotes=len(n),same_person=len(p))
            db.session.add(vote)
            db.session.commit()

        return render_template('poll/report.html', poll=poll, ans=ans, title=title,customer=member, personalities=personalities, is_closed=is_closed(poll),yourchoice=len(v),opp_choice=len(n),a=len(a),b=len(b),personality=personality, can_live=can_live(poll))
    abort(400)



@poll.route('/new', methods=['GET', 'POST'])
@login_required
@activate_required
def new_poll():
    if len(current_user.test_results) == 0:
        return redirect(url_for('test.index'))
    if request.method == 'GET':
        categories = db.session.query(PollCategory).all()
        return render_template('poll/new.html', categories=categories)
    elif request.method == 'POST':
        title = request.form['title']
        same_title = db.session.query(Poll).filter_by(title = title).first()
        underscore_title = title.strip().replace(' ', '_').lower()
        if same_title is not None and title == same_title.title:
            categories = db.session.query(PollCategory).all()
            flash('Please use a different title. A poll with the same title exists.', 'danger')
            return redirect(url_for('poll.new_poll', categories = categories))
        description = request.form.get('description')
        choice_a = request.form.get('choice_a')
        choice_b = request.form.get('choice_b')
        image = request.form.get('image')
        category = db.session.query(PollCategory).filter(
            db.func.lower(PollCategory.name) == str(request.form.get('category')).lower()).first()
        if category is None:
            abort(400)
        poll = Poll(title=title, underscore_title = underscore_title, description=description, choice_a=choice_a, choice_b=choice_b,
                    member_id=current_user.id, image=image, category_id=category.id)
        db.session.add(poll)
        db.session.commit()
        return redirect(url_for('poll.display_poll', poll_underscore_title=poll.underscore_title))



@poll.route('/upload', methods=['POST'])
@login_required
@activate_required
def upload_image():
    if 'image' not in request.files:
        return 'Image is required', 400
    image = request.files.get('image')
    if image.filename == '':
        return 'Image is required', 400
    if image and not allowed_file(image.filename):
        return 'Not allowed file type', 400
    filename = uuid.uuid4().hex + '.' + \
        image.filename.rsplit('.')[-1].lower()
    print(filename)
    image.save(os.path.join(UPLOAD_FOLDER, filename))
    return str(filename)


@poll.route('/remove', methods=['POST'])
@login_required
@activate_required
def remove_image():
    data = request.get_json()
    filename = data.get('filename')
    os.remove(os.path.join(UPLOAD_FOLDER, filename))
    return json.dumps({'success': True}), 200, {'ContentType': 'application/json'}


@poll.route('/my')
@login_required
@activate_required
def my_poll():
    statuses = ['live', 'closed', 'draft']
    status = request.args.get('status')
    if status not in statuses:
        status = 'live'
    all_polls = db.session.query(Poll).filter(Poll.member_id == current_user.id).order_by(Poll.created_at.desc()).all()
    all_scholarpolls = db.session.query(ScholarPoll).filter(ScholarPoll.member_id == current_user.id).order_by(ScholarPoll.created_at.desc()).all()

    polls = None


    if status == 'live':
        scholarpolls=[poll for poll in all_scholarpolls if is_live(poll)]
        polls = [poll for poll in all_polls if is_live(poll)]
    elif status == 'closed':
        scholarpolls = [ poll for poll in all_scholarpolls if is_closed(poll) ]
        polls = [poll for poll in all_polls if is_closed(poll)]
    elif status == 'draft':
        scholarpolls=[]
        polls = [poll for poll in all_polls if not is_live(
            poll) and not is_closed(poll)]
    elif status == 'scholar':
        polls=[]
        scholarpolls = [poll for poll in all_scholarpolls if not is_closed(poll)]

    return render_template('poll/index.html', my=True, polls=polls,scholarpolls=scholarpolls)


@poll.route('/reaction', methods=['POST'])
@login_required
@activate_required
def reaction():
    data = request.get_json()
    reaction_name = data.get('reaction')
    poll_id = int(data.get('poll'))
    reaction = db.session.query(Reaction).filter(
        Reaction.name == reaction_name).first()
    if not reaction:
        return jsonify(False)
    poll = db.session.query(Poll).filter(Poll.id == poll_id).first()
    if poll is None:
        return jsonify(False)
    try:
        # Update the reaction if the user has already reacted
        mem_poll_react = db.session.query(MemberPollReaction).filter(
            MemberPollReaction.poll_id == poll_id, MemberPollReaction.member_id == current_user.id).one()
        if mem_poll_react.reaction_id != reaction.id:
            # Update the reaction if the user choose different reaction
            mem_poll_react.reaction = reaction
        else:
            # Delete the current reaction if the user choose the same reaction
            db.session.delete(mem_poll_react)
    except sqlalchemy.orm.exc.NoResultFound:
        # Create the new reaction if the user hasn't reacted
        new_react = MemberPollReaction(
            member_id=current_user.id, poll_id=poll_id, reaction_id=reaction.id)
        db.session.add(new_react)
    finally:
        db.session.commit()

    # Make the poll live if it satisfies the conditions
    if can_live(poll):
        poll.is_live = True
        poll.created_at = datetime.now()
        db.session.commit()
    return jsonify(True)
