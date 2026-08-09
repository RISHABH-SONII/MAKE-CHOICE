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
# from cof.decorators import activate_required
from .auth import login_required
from flask.json import jsonify 


import base64

poll_api = Blueprint('poll_api', __name__, url_prefix='/api/poll')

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


def can_live(current_user, poll):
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

def generate_link(title: str) -> str:
    # Replace spaces with underscores
    link = title.replace(" ", "_")
    return f"https://www.makechoice.org/polls/{link}"



def ends_in(poll_created_at):
    elapsed_time = datetime.now().date() - poll_created_at.date()
    return 30 + 1 - elapsed_time.days

@poll_api.route('', methods=['GET'])
def api_polls():
    '''
    Get all polls based on status: live, closed, draft, or scholar with pagination.
    Query parameters:
    - status: live, closed, draft, or scholar (required)
    - page: page number (default: 1)
    - per_page: items per page (default: 10)
    '''
    from . import base_url
    statuses = ['live', 'closed', 'draft', 'scholar']
    status = request.args.get('status')
    
    # Pagination parameters
    page = request.args.get('page', 1, type=int)
    per_page = request.args.get('per_page', 10, type=int)
    
    # Validate the status parameter
    if status not in statuses:
        return jsonify({"error": "Invalid status parameter status should be one of these 'live', 'closed', 'draft', 'scholar'"}), 400

    # Base queries
    all_scholarpolls_query = db.session.query(ScholarPoll).order_by(ScholarPoll.created_at.asc())
    all_polls_query = db.session.query(Poll).order_by(Poll.created_at.asc())
    winners = db.session.query(Winner).all()
    ids = [i.scholarpoll_id for i in winners]

    # Get total counts based on status
    total_polls = 0
    total_scholarpolls = 0
    polls = []
    scholarpolls = []

    if status == 'live':
        polls = [poll for poll in all_polls_query if is_live(poll)]
        scholarpolls = [poll for poll in all_scholarpolls_query if is_live(poll)]
        total_polls = len(polls)
        total_scholarpolls = len(scholarpolls)
    elif status == 'closed':
        polls = [poll for poll in all_polls_query if is_closed(poll)]
        scholarpolls = [poll for poll in all_scholarpolls_query if is_closed(poll) or poll.id in ids]
        total_polls = len(polls)
        total_scholarpolls = len(scholarpolls)
    elif status == 'draft':
        polls = [poll for poll in all_polls_query if not is_live(poll) and not is_closed(poll)]
        scholarpolls = []
        total_polls = len(polls)
        total_scholarpolls = 0
    elif status == 'scholar':
        polls = []
        scholarpolls = [poll for poll in all_scholarpolls_query if not is_closed(poll) and poll.id not in ids]
        total_polls = 0
        total_scholarpolls = len(scholarpolls)

    # Apply pagination
    start = (page - 1) * per_page
    end = start + per_page
    
    paginated_polls = polls[start:end]
    paginated_scholarpolls = scholarpolls[start:end]

    response = {
        "status": status,
        "polls": [
            {
                "id": poll.id,
                "title": poll.title,
                "link": generate_link(poll.title),
                "ends_in": ends_in(poll.created_at) if is_live(poll) else None,
                "image": f"{base_url}static/poll_images/{poll.image}" if poll.image else None,
                "created_at": poll.created_at,
                "created_by": poll.author.name,
                "status": "live" if is_live(poll) else "closed" if is_closed(poll) else "draft"
            } for poll in paginated_polls
        ],
        "scholarpolls": [
            {
                "id": poll.id,
                "title": poll.title,
                "link": generate_link(poll.title),
                "created_at": poll.created_at,
                "status": "live" if is_live(poll) else "closed" if is_closed(poll) else "closed"
            } for poll in paginated_scholarpolls
        ],
        "pagination": {
            "page": page,
            "per_page": per_page,
            "total_polls": total_polls,
            "total_scholarpolls": total_scholarpolls,
            "total_pages": (max(total_polls, total_scholarpolls) + per_page - 1) // per_page,
            "has_next": end < max(total_polls, total_scholarpolls),
            "has_prev": start > 0
        }
    }
    return jsonify(response), 200

@poll_api.route('/<int:id>', methods=['GET'])
@login_required
def display_poll_api(current_user, id):
    from . import base_url
    # Fetch the poll by its underscore_title
    poll = db.session.query(Poll).filter_by(id=id).first()
    if poll is None:
        return jsonify({"error": "Poll not found"}), 404

    poll_id = poll.id

    # Fetch the user's vote if authenticated
    user_vote = None
    if current_user.is_authenticated:
        vote = db.session.query(Vote).filter(
            Vote.member_id == current_user.id,
            Vote.poll_id == poll_id
        ).first()
        if vote:
            user_vote = vote.choice  # Could be 'A' or 'B'

    # Check if the user can vote
    can_vote = (
        current_user.is_authenticated
        and user_vote is None
        and not is_closed(poll)
    )

    # Construct the response
    response = {
        "poll": {
            "id": poll.id,
            "title": poll.title,
            "link": generate_link(poll.title),
            "description": poll.description,
            "choice_a": poll.choice_a,
            "choice_b": poll.choice_b,
            "image": f"{base_url}static/poll_images/{poll.image}"  if poll.image else None,
            "category": poll.category.name if poll.category else None,
            "created_at": poll.created_at.strftime("%Y-%m-%d %H:%M:%S"),
            "is_live": is_live(poll),
            "is_closed": is_closed(poll),
        },
        "user": {
            "can_vote": can_vote,
            "has_voted": user_vote is not None,
            "vote": user_vote  # None if the user hasn't voted, 'A' or 'B' otherwise
        }
    }

    return jsonify(response), 200


@poll_api.route('/edit/<int:id>', methods=['GET', 'POST'])
@login_required
def edit_poll_api(current_user, id):
    from .import base_url

    # Fetch the poll by its underscore_title
    poll = db.session.query(Poll).filter_by(id=id).first()
    if poll is None:
        return jsonify({"error": "Poll not found"}), 404

    # Check if the poll belongs to the current user
    if poll.member_id != current_user.id:
        return jsonify({"error": "You do not have permission to edit this poll"}), 403

    if request.method == 'GET':
        # Return the poll details for editing
        return jsonify({
            "poll": {
                 "id": poll.id,
                "title": poll.title,
                "link": generate_link(poll.title),
                "description": poll.description,
                "choice_a": poll.choice_a,
                "choice_b": poll.choice_b,
                "image": f"{base_url}static/poll_images/{poll.image}"  if poll.image else None,
                "category": poll.category.name if poll.category else None,
                "created_at": poll.created_at.strftime("%Y-%m-%d %H:%M:%S")
            }
        }), 200

    elif request.method == 'POST':
        # Parse the JSON body
        data = request.get_json()
        if not data:
            return jsonify({"error": "Invalid JSON payload"}), 400

        title = data.get('title')
        description = data.get('description')
        choice_a = data.get('choice_a')
        choice_b = data.get('choice_b')
        image = data.get('image')
        category_name = data.get('category')

        # Validate the category
        category = db.session.query(PollCategory).filter(
            db.func.lower(PollCategory.name) == str(category_name).lower()
        ).first()
        if category is None:
            return jsonify({"error": "Invalid category"}), 400

        # Update the poll fields
        poll.title = title if title else poll.title
        poll.description = description if description else poll.description
        poll.choice_a = choice_a if choice_a else poll.choice_a
        poll.choice_b = choice_b if choice_b else poll.choice_b
        poll.image = image if image else poll.image
        poll.category_id = category.id

        db.session.commit()

        # Return the updated poll data
        return jsonify({
            "message": "Poll updated successfully",
            "poll": {
                "id": poll.id,
                "title": poll.title,
                "link": generate_link(poll.title),
                "description": poll.description,
                "choice_a": poll.choice_a,
                "choice_b": poll.choice_b,
                "image": f"{base_url}static/poll_images/{poll.image}"  if poll.image else None,
                "category": category.name,
                "updated_at": poll.updated_at.strftime("%Y-%m-%d %H:%M:%S") if hasattr(poll, 'updated_at') else None
            }
        }), 200

from collections import Counter

@poll_api.route('/vote/<int:poll_id>', methods=['POST'])
@login_required
def vote_api(current_user, poll_id):
    # Check if the user has test results
    from . import base_url
    if len(current_user.test_results) == 0:
        return jsonify({"error": "User has no test results"}), 403

    # Fetch the poll
    poll = db.session.query(Poll).filter(Poll.id == poll_id).first()
    
    if poll is None or not is_live(poll):
        return jsonify({"error": "Invalid or closed poll"}), 400

    # Check if the user has already voted
    existing_vote = db.session.query(Vote).filter(Vote.poll_id == poll_id, Vote.member_id == current_user.id).first()
    if existing_vote:
        return jsonify({"error": "User has already voted"}), 403

    # Get the user's choice
    choice = request.json.get('choice')
    if choice not in ['a', 'b']:
        return jsonify({"error": "Invalid choice"}), 400

    # Gather vote data
    option_a_votes = db.session.query(Vote).filter(Vote.choice == 'a', Vote.poll_id == poll_id).all()
    option_b_votes = db.session.query(Vote).filter(Vote.choice == 'b', Vote.poll_id == poll_id).all()

    user_personality = current_user.test_results[-1].personality
    same_cat_votes = db.session.query(Vote).filter(
        Vote.poll_id == poll_id, Vote.choice == choice, Vote.personality_id == user_personality.id
    ).all()
    same_cat_diffvotes = db.session.query(Vote).filter(
        Vote.poll_id == poll_id, Vote.choice != choice, Vote.personality_id == user_personality.id
    ).all()
    all_same_votes = db.session.query(Vote).filter(Vote.choice == choice, Vote.poll_id == poll_id).all()
    same_person_votes = db.session.query(Vote).filter(
        Vote.poll_id == poll_id, Vote.personality_id == user_personality.id
    ).all()

    # Generate the personalized report
    vote_distribution = Counter([vote.personality_id for vote in all_same_votes])
    report = ""
    if vote_distribution:
        top_personality_id = max(vote_distribution, key=vote_distribution.get)
        top_personality = db.session.query(Personality).filter_by(id=top_personality_id).first()
        report = (
            f"You are generally '{user_personality.int_ext}' and make decisions based on "
            f"'{user_personality.sen_feel_intu_think}'. In {poll.category.name} issues, you are more "
            f"'{top_personality.int_ext}' and decide based on '{top_personality.sen_feel_intu_think}'."
        )

    # Save the user's vote
    vote = Vote(
        poll_id=poll_id,
        member_id=current_user.id,
        report=report,
        choice=choice,
        personality_id=user_personality.id,
        same_cat_votes=len(same_cat_votes),
        same_cat_diffvotes=len(same_cat_diffvotes),
        same_person=len(same_person_votes)
    )
    db.session.add(vote)
    db.session.commit()

    # Return the response
    response = {
        "poll": {
            "id": poll.id,
            "link": generate_link(poll.title),
            "title": poll.title,
            "image": f"{base_url}static/poll_images/{poll.image}"  if poll.image else None,
            "category": poll.category.name if poll.category else None,
            "is_live": poll.is_live
        },
        "vote_summary": {
            "your_choice": len(same_cat_votes),
            "opposite_choice": len(same_cat_diffvotes),
            "option_a_count": len(option_a_votes),
            "option_b_count": len(option_b_votes),
            "same_personality_votes": len(same_person_votes)
        },
        "user": {
            "personality": {
                "int_ext": user_personality.int_ext,
                "sen_feel_intu_think": user_personality.sen_feel_intu_think
            },
            "report": report
        }
    }
    return jsonify(response), 201


@poll_api.route('/choice_options', methods=['GET'])
@login_required
def choice_options(current_user):
    if request.method == 'GET':
        categories = db.session.query(PollCategory).all()
        categories_list = [{"id": category.id, "name": category.name} for category in categories]
        return jsonify({"categories": categories_list}), 200


@poll_api.route('/new_poll', methods=['POST'])
@login_required
# @activate_required
def create_poll_api(current_user):
    """
    API to create a new poll.

    Request Body:
    - title (str): Title of the poll (required).
    - description (str): Description of the poll (optional).
    - choice_a (str): First choice (optional).
    - choice_b (str): Second choice (optional).
    - image (str): Image URL for the poll (optional).
    - category (str): Category name for the poll (required).

    Response:
    - 201 Created: On successful poll creation.
    - 400 Bad Request: If validation fails (e.g., duplicate title, invalid category).
    - 403 Forbidden: If the user has no test results.

    Returns:
    - JSON object containing poll details or error messages.
    """
    from . import base_url
    # Ensure the user has test results before creating a poll
    if len(current_user.test_results) == 0:
        return jsonify({"error": "User has no test results"}), 403
    data = request.get_json()
    # Get form data from the request
    title = data.get('title')
    description = data.get('description')
    choice_a = data.get('choice_a')
    choice_b = data.get('choice_b')
    image = data.get('image')
    category_name = data.get('category')

    # Validate title
    if not title:
        return jsonify({"error": "Title is required"}), 400
    same_title = db.session.query(Poll).filter_by(title=title).first()
    if same_title:
        return jsonify({"error": "A poll with the same title exists. Please use a different title."}), 400

    # Validate category
    category = db.session.query(PollCategory).filter(
        db.func.lower(PollCategory.name) == str(category_name).lower()
    ).first()
    if not category:
        return jsonify({"error": "Invalid category"}), 400

    # Generate a unique underscore title
    underscore_title = title.strip().replace(' ', '_').lower()

    # Create a new poll
    new_poll = Poll(
        title=title,
        underscore_title=underscore_title,
        description=description,
        choice_a=choice_a,
        choice_b=choice_b,
        member_id=current_user.id,
        image=image,
        category_id=category.id
    )
    db.session.add(new_poll)
    db.session.commit()
    image_path = os.path.join(UPLOAD_FOLDER, image)
    # Return the success response with poll details
    return jsonify({
        "message": "Poll created successfully",
        "poll": {
            
            "id": new_poll.id,
            "image": f"{base_url}static/poll_images/{new_poll.image}"  if new_poll.image else None,
            "title": new_poll.title,
            "link": generate_link(new_poll.title),
            "description": new_poll.description,
            "choice_a": new_poll.choice_a,
            "choice_b": new_poll.choice_b,
            "category": category.name,
            "created_by": current_user.name
        }
    }), 201




@poll_api.route('/upload', methods=['POST'])
@login_required
# @activate_required
def upload_image(current_user):
    from . import base_url
    if 'image' not in request.files:
        return jsonify({'error': 'Image is required'}), 400
    image = request.files.get('image')
    if image.filename == '':
        return jsonify({'error': 'Image is required'}), 400
    if image and not allowed_file(image.filename):
        return jsonify({'error': 'Not allowed file type'}), 400
    
    filename = uuid.uuid4().hex + '.' + image.filename.rsplit('.', 1)[-1].lower()
    image_path = os.path.join(UPLOAD_FOLDER, filename)
    
    image.save(image_path)
    image_url = f"{base_url}static/poll_images/{filename}"
    return jsonify({'filename': filename, 'path': image_path})


@poll_api.route('/remove', methods=['POST'])
@login_required
# @activate_required
def remove_image(current_user):
    data = request.get_json(silent=True) or {}
    filename = secure_filename(data.get('filename', ''))
    if not filename:
        return jsonify({'error': 'Filename is required'}), 400

    target_path = os.path.abspath(os.path.join(UPLOAD_FOLDER, filename))
    upload_root = os.path.abspath(UPLOAD_FOLDER)
    if not target_path.startswith(upload_root + os.sep):
        return jsonify({'error': 'Invalid file path'}), 400

    if not os.path.exists(target_path):
        return jsonify({'error': 'File not found'}), 404

    os.remove(target_path)
    return jsonify({'success': True}), 200

@poll_api.route('/my', methods=['GET'])
@login_required
def my_poll_api(current_user):
    from . import base_url
    statuses = ['live', 'closed', 'draft', 'scholar']
    status = request.args.get('status')

    if status not in statuses:
        return jsonify({"error": "Invalid status. Allowed values are: live, closed, draft, scholar"}), 400

    all_polls = db.session.query(Poll).filter(Poll.member_id == current_user.id).order_by(Poll.created_at.desc()).all()
    all_scholarpolls = db.session.query(ScholarPoll).filter(ScholarPoll.member_id == current_user.id).order_by(ScholarPoll.created_at.desc()).all()

    polls = []
    scholarpolls = []

    if status == 'live':
        scholarpolls = [poll for poll in all_scholarpolls if is_live(poll)]
        polls = [poll for poll in all_polls if is_live(poll)]
    elif status == 'closed':
        scholarpolls = [poll for poll in all_scholarpolls if is_closed(poll)]
        polls = [poll for poll in all_polls if is_closed(poll)]
    elif status == 'draft':
        polls = [poll for poll in all_polls if not is_live(poll) and not is_closed(poll)]
    elif status == 'scholar':
        scholarpolls = [poll for poll in all_scholarpolls if not is_closed(poll)]

    return jsonify({
        "status": status,
        "polls": [
            {   
                "id": poll.id,
                "title": poll.title,
                "link": generate_link(poll.title),
                "image"  :  f"{base_url}static/poll_images/{poll.image}"  if poll.image else None,
                "description": poll.description,
                "created_at": poll.created_at.strftime("%Y-%m-%d %H:%M:%S"),
                "status": "live" if is_live(poll) else "closed" if is_closed(poll) else "draft"
            }
            for poll in polls
        ],
        "scholar_polls": [
            {
                "id": scholar_poll.id,
                "link": generate_link(scholar_poll.title),
                "title": scholar_poll.title,
                "description": scholar_poll.description,
                "created_at": scholar_poll.created_at.strftime("%Y-%m-%d %H:%M:%S"),
                "status": "live" if is_live(scholar_poll) else "closed"
            }
            for scholar_poll in scholarpolls
        ]
    }), 200


@poll_api.route('/reaction', methods=['POST'])
@login_required
# @activate_required
def reaction(current_user):
    """
    Handle user reaction to a poll.
    This function processes a user's reaction to a poll. It retrieves the reaction
    and poll information from the request data, updates the database accordingly,
    and commits the changes. If the poll can go live based on the user's action,
    it updates the poll's status and creation time.
    Args:
        current_user (User): The user object representing the current user.
    Returns:
        Response: A JSON response indicating the success or failure of the operation.
    """
    data = request.get_json()
    reaction_name = data.get('reaction')
    poll_id = int(data.get('poll_id'))
    reaction = db.session.query(Reaction).filter(
        Reaction.name == reaction_name).first()
    if not reaction:
        return jsonify(False)
    poll = db.session.query(Poll).filter(Poll.id == poll_id).first()
    if poll is None:
        return jsonify(False)
    try:
        mem_poll_react = db.session.query(MemberPollReaction).filter(
            MemberPollReaction.poll_id == poll_id, MemberPollReaction.member_id == current_user.id).one()
        if mem_poll_react.reaction_id != reaction.id:
            mem_poll_react.reaction = reaction
        else:
            db.session.delete(mem_poll_react)
    except sqlalchemy.orm.exc.NoResultFound:
        new_react = MemberPollReaction(
            member_id=current_user.id, poll_id=poll_id, reaction_id=reaction.id)
        db.session.add(new_react)
    finally:
        db.session.commit()

    if can_live(current_user, poll):
        poll.is_live = True
        poll.created_at = datetime.now()
        db.session.commit()
    return jsonify(True)
