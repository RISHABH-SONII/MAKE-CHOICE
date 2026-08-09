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
from flask import Blueprint, render_template, redirect, request, abort
from cof.models import db
from flask_login import login_required, current_user
from cof.decorators import activate_required
import base64
from collections import Counter
scholarpoll = Blueprint('scholarpoll', __name__, url_prefix='/scholarpolls')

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


def can_live(scholarpoll):
    '''
    Decide if the poll can go live or not. The poll can only go live if it has at least 10 likes and hasn't gone live yet
    '''
    # Get the like list from the poll's reaction list
    return True
    if current_user.is_authenticated and current_user.role.name == 'admin':
        return True
    member_like_reactions = list(filter(is_like, scholarpoll.member_reactions))
    return len(member_like_reactions) >= 10 and not scholarpoll.is_live


def is_live(scholarpoll):
    '''
    Figure out if the poll is live or not. The poll is live only if it has been live less than or equal to 30 days
    '''
    if not scholarpoll.is_live:
        return False
    elapsed_time = datetime.now().date() - scholarpoll.created_at.date()
    if elapsed_time.days > 30:
        return False
    return True


def is_closed(scholarpoll):
    '''
    Figure out if the poll is closed or not. The poll is closed only if it has been live more than 30 days
    '''
    if not scholarpoll.is_live:
        return False
    elapsed_time = datetime.now().date() - scholarpoll.created_at.date()
    if elapsed_time.days > 30:
        return True
    return False


@scholarpoll.context_processor
def ends_in():
    '''
    Calculate the poll's remaining days
    '''
    def _ends_in(poll_created_at):
        elapsed_time = datetime.now().date() - poll_created_at.date()
        return 30 + 1 - elapsed_time.days
    return dict(ends_in=_ends_in)


@scholarpoll.route('/')
def index():
    '''
    Get all live posts, which has 10 or more votes
    '''
    statuses = ['live', 'closed', 'draft', 'scholar']
    status = request.args.get('status')
    if status not in statuses:
        status = 'live'
    all_scholarpolls = db.session.query(ScholarPoll).order_by(ScholarPoll.created_at.asc()).all()
    all_polls = db.session.query(Poll).order_by(Poll.created_at.asc()).all()
    polls = None
    winners = db.session.query(Winner).all()
    ids = [i.scholarpoll_id for i in winners ]
    if status == 'live':
        scholarpolls=[poll for poll in all_scholarpolls if is_live(poll)]
        polls = [poll for poll in all_polls if is_live(poll)]
    elif status == 'closed':
        scholarpolls = [poll for poll in all_scholarpolls if not is_closed(poll) or poll.id in ids ]
        polls = [poll for poll in all_polls if is_closed(poll)]
    elif status == 'draft':
        scholarpolls=[]
        polls = [poll for poll in all_polls if not is_live(
            poll) and not is_closed(poll)]
    elif status == 'scholar':
        polls=[]
        scholarpolls = [poll for poll in all_scholarpolls if not is_closed(poll) and poll.id not in ids ]


    return render_template('poll/index.html', polls=polls,scholarpolls=scholarpolls)


@scholarpoll.route('/<scholarpoll_underscore_title>', methods=['GET','POST'])
def display_poll(scholarpoll_underscore_title):
    scholarpoll = db.session.query(ScholarPoll).filter_by(underscore_title=scholarpoll_underscore_title).first()
    if scholarpoll is None and not scholarpoll_underscore_title.endswith('?'):
        scholarpoll = db.session.query(ScholarPoll).filter_by(
            underscore_title=scholarpoll_underscore_title + '?'
        ).first()
        if scholarpoll is not None:
            return redirect(
                url_for('scholarpoll.display_poll', scholarpoll_underscore_title=scholarpoll.underscore_title),
                code=301,
            )
    if scholarpoll is None:
        abort(404)
    scholarpoll_id = scholarpoll.id
    if current_user.is_authenticated:
        scholarvote =  db.session.query(ScholarVote).filter(ScholarVote.scholarpoll_id == scholarpoll_id, ScholarVote.member_id == current_user.id).first()
    
        if scholarvote:
            if request.method == 'GET':
            
                return render_template('poll/scholarvoteedit.html', poll=scholarpoll,scholarvote=scholarvote)
            elif request.method == 'POST':
           
                scholarvote.reason = request.form.get('reason')
                scholarvote.choice = request.form.get('choice')
                db.session.commit()
                return redirect(url_for('scholarpoll.display_poll', scholarpoll_title=scholarpoll.underscore_title))  
    title = scholarpoll.title.strip().replace(' ', '_').lower()
    # if scholarpoll_title != title:
    #     return redirect(url_for('scholarpoll.display_poll', scholarpoll_title=scholarpoll.underscore_title))
    can_vote = True
    if can_vote:
        return render_template('poll/scholarpoll.html', poll= scholarpoll, title=title, scholarpoll_id=scholarpoll_id)
    else:
        return render_template('poll/scholarpoll.html', poll= scholarpoll, title=title) if not current_user.is_authenticated else redirect(url_for('scholarpoll.vote', poll_id=scholarpoll_id))


@scholarpoll.route('/<int:scholarpoll_id>/edit', methods=['GET', 'POST'])
def edit_poll(scholarpoll_id):
    # TODO: Create the edit.html page which is just a copy of the new poll page
    scholarpoll = db.session.query(ScholarPoll).filter(ScholarPoll.id == scholarpoll_id).first()
    if scholarpoll is None:
        if request.method == 'GET':
            abort(404)
        else:
            abort(400)
    if request.method == 'GET':
        return render_template('poll/scholaredit.html', scholarpoll= scholarpoll)
    elif request.method == 'POST':
        scholarpoll.title = request.form['title'] 
        scholarpoll.description = request.form.get('description')
        scholarpoll.reward = request.form.get('reward')
        scholarpoll.choice_a = request.form.get('choice_a')
        scholarpoll.choice_b = request.form.get('choice_b')
        scholarpoll.image = request.form.get('image')
        category = db.session.query(PollCategory).filter(PollCategory.name == request.form.get('category')).first()
        if category is None:
            abort(400)
        scholarpoll.category_id = category.id
        db.session.commit()
        return redirect(url_for('scholarpoll.display_poll', scholarpoll_underscore_title=scholarpoll.underscore_title))



@scholarpoll.route('/<int:scholarpoll_id>', methods=['GET','POST'])
@login_required
@activate_required
def vote(scholarpoll_id):
    if len(current_user.test_results) == 0:
        return redirect(url_for('test.index'))
    scholarpoll = db.session.query(ScholarPoll).filter(ScholarPoll.id == scholarpoll_id).first()
    scholarvote =  db.session.query(ScholarVote).filter(ScholarVote.scholarpoll_id == scholarpoll_id, ScholarVote.member_id == current_user.id).first()
    
    if scholarvote:
        if request.method == 'GET':
            abort(400)
            return render_template('poll/scholarvoteedit.html', poll=scholarpoll,scholarvote=scholarvote)
        elif request.method == 'POST':
           
            scholarvote.reason = request.form.get('reason')
            scholarvote.choice = request.form.get('choice')
            db.session.commit()
            return redirect(url_for('scholarpoll.display_poll', scholarpoll_title=scholarpoll.underscore_title))           
            
        
    else:
        if scholarpoll is None :
            abort(400)
        can_vote = db.session.query(ScholarVote).filter(ScholarVote.scholarpoll_id == scholarpoll_id, ScholarVote.member_id == current_user.id).first() is None
        
        if can_vote:
            reason = request.form.get('reason')
            choice = request.form.get('choice')
        if request.method=='GET':
            vote = db.session.query(ScholarVote).filter(ScholarVote.scholarpoll_id == scholarpoll_id ,ScholarVote.member_id == current_user.id).first()
            choice = vote.choice
            reason = vote.reason
        if choice:
            option_a = db.session.query(ScholarVote).filter( ScholarVote.choice=='a',ScholarVote.scholarpoll_id == scholarpoll_id).all()
            option_b = db.session.query(ScholarVote).filter( ScholarVote.choice=='b',ScholarVote.scholarpoll_id == scholarpoll_id).all()
            personality = db.session.query(Personality).filter( Personality.id== current_user.test_results[-1].personality.id).first()
            same_cat_votes = db.session.query(ScholarVote).filter(ScholarVote.scholarpoll_id == scholarpoll_id, ScholarVote.choice==choice,ScholarVote.personality_id==current_user.test_results[-1].personality.id).all()
            same_cat_diffvotes =  db.session.query(ScholarVote).filter( ScholarVote.scholarpoll_id == scholarpoll_id,ScholarVote.choice!=choice,ScholarVote.personality_id==current_user.test_results[-1].personality.id).all()
            all_same_votes = db.session.query(ScholarVote).filter( ScholarVote.choice==choice,ScholarVote.scholarpoll_id == scholarpoll_id).all()
            same_person = db.session.query(ScholarVote).filter(ScholarVote.scholarpoll_id == scholarpoll_id,ScholarVote.personality_id==current_user.test_results[-1].personality.id).all()
            
            title = scholarpoll.title.strip().replace(' ', '_').lower()
            v = [i for i in same_cat_votes]                
            d = Counter(all_same_votes)
            p = [i for i in same_person]
            n = [i for i in same_cat_diffvotes]
            a = [i for i in option_a]
            b = [i for i in option_b]

            if not d:
                ans = "You are the first one from "+personality.name+" personality type to answer this poll "
            else:
                
                d = max(d, key = d.get) 
                
                
                if len(p)//2 <= len(v):
                    ans="You are '"+ personality.name +"' kind of personality. In '"+d.scholarpoll.category.name +"' kind of issues "
                else:
                    ans="You are generally '"+ personality.name  +"' . In '"+d.scholarpoll.category.name +"' kind of issues you tend to react more like '"+d.personality.name+"' "            

            if request.method=='POST':
                vote = ScholarVote(scholarpoll_id= scholarpoll_id,report=ans,choice=choice,reason=reason,member_id=current_user.id, personality_id=current_user.test_results[-1].personality.id)
                db.session.add(vote)
                db.session.commit()

            return render_template('poll/scholarvoteedit.html', poll=scholarpoll,scholarvote=scholarvote)
        abort(400)


@scholarpoll.route('/new', methods=['GET', 'POST'])
@login_required
@activate_required
def new_poll():
    if len(current_user.test_results) == 0:
        return redirect(url_for('test.index'))
    if request.method == 'GET':
        categories = db.session.query(PollCategory).all()
        return render_template('poll/scholar.html', categories=categories)
    elif request.method == 'POST':
        title = request.form['title']
        underscore_title = title.strip().replace(' ', '_').lower()
        description = request.form.get('description')
        reward = request.form.get('reward')
        sponsored_by = request.form.get('sponsored_by')
        choice_a = request.form.get('choice_a')
        choice_b = request.form.get('choice_b')
        image = request.form.get('image')
        category = db.session.query(PollCategory).filter(
            db.func.lower(PollCategory.name) == str(request.form.get('category')).lower()).first()
        if category is None:
            abort(400)
        scholarpoll = ScholarPoll(title=title, underscore_title = underscore_title, description=description, reward=reward, sponsored_by=sponsored_by, choice_a=choice_a, choice_b=choice_b,
                    member_id=current_user.id, image=image, category_id=category.id)
        db.session.add(scholarpoll)
        db.session.commit()
        return redirect(url_for('scholarpoll.display_poll', scholarpoll_underscore_title=scholarpoll.underscore_title))



@scholarpoll.route('/upload', methods=['POST'])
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


@scholarpoll.route('/remove', methods=['POST'])
@login_required
@activate_required
def remove_image():
    data = request.get_json()
    filename = data.get('filename')
    os.remove(os.path.join(UPLOAD_FOLDER, filename))
    return json.dumps({'success': True}), 200, {'ContentType': 'application/json'}


@scholarpoll.route('my')
@login_required
@activate_required
def my_poll():
    statuses = ['live', 'closed', 'draft', 'scholar']
    status = request.args.get('status')
    if status not in statuses:
        status = 'live'
    all_scholarpolls = db.session.query(ScholarPoll).filter(ScholarPoll.member_id == current_user.id).order_by(ScholarPoll.created_at.desc()).all()
    all_polls = db.session.query(Poll).filter(Poll.member_id == current_user.id).order_by(Poll.created_at.desc()).all()
    polls = None

    if status == 'live':
        scholarpolls=[poll for poll in all_scholarpolls if is_live(poll)]
        polls = [poll for poll in all_polls if is_live(poll)]
    elif status == 'closed':
        scholarpolls = [poll for poll in all_scholarpolls if is_closed(poll)]
        polls = [poll for poll in all_polls if is_closed(poll)]
    elif status == 'draft':
        scholarpolls=[]
        polls = [poll for poll in all_polls if not is_live(
            poll) and not is_closed(poll)]
    elif status == 'scholar':
        polls=[]
        scholarpolls = [poll for poll in all_scholarpolls if not is_closed(poll)]

    return render_template('poll/index.html', my=True, polls=polls, scholarpolls=scholarpolls)


@scholarpoll.route('/scholar_reaction', methods=['POST'])
@login_required
@activate_required
def reaction():
    data = request.get_json()
    reaction_name = data.get('reaction')
    scholarpoll_id = int(data.get('scholarpoll'))
    reaction = db.session.query(Reaction).filter(
        Reaction.name == reaction_name).first()
    if not reaction:
        return jsonify(False)
    scholarpoll = db.session.query(ScholarPoll).filter(ScholarPoll.id == scholarpoll_id).first()
    if scholarpoll is None:
        return jsonify(False)
    try:
        # Update the reaction if the user has already reacted
        mem_scholar_poll_react = db.session.query(MemberScholarPollReaction).filter(
            MemberScholarPollReaction.scholarpoll_id == scholarpoll_id, MemberScholarPollReaction.member_id == current_user.id).one()
        if mem_scholar_poll_react.reaction_id != reaction.id:
            # Update the reaction if the user choose different reaction
            mem_scholar_poll_react.reaction = reaction
        else:
            # Delete the current reaction if the user choose the same reaction
            db.session.delete(mem_scholar_poll_react)
    except sqlalchemy.orm.exc.NoResultFound:
        # Create the new reaction if the user hasn't reacted
        new_react = MemberScholarPollReaction(
            member_id=current_user.id, scholarpoll_id= scholarpoll_id, reaction_id=reaction.id)
        db.session.add(new_react)
    finally:
        db.session.commit()

    # Make the poll live if it satisfies the conditions
    if can_live(poll):
        poll.is_live = True
        poll.created_at = datetime.now()
        db.session.commit()
    return jsonify(True)
