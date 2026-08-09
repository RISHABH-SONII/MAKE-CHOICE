from operator import attrgetter
from .auth import login_required
import sqlalchemy
from cof.models.model import Answer, Issue, MemberAnswerReaction, ForumPost, MemberRole, Reaction, MemberIssue, db
from flask import Blueprint, json, redirect, request, abort, jsonify
from flask.helpers import url_for
from flask.templating import render_template
# from flask_login import current_user
from cof.decorators import activate_required
import os 
forum_api = Blueprint('forum_api', __name__, url_prefix='/api/forum')

root_dir = os.path.dirname(os.path.dirname(__file__))
static_dir = os.path.join(root_dir, 'static')

def is_like(member_reaction):
    '''
    Filter condition to filter out the like reaction in the reaction list
    '''
    return member_reaction.reaction.name == 'like'
AVATAR_UPLOAD_FOLDER = os.path.join(static_dir, 'img_avatars')

@forum_api.context_processor
def post_top_answer():
    '''
    Get the post's most liked answer content
    '''
    def _post_top_answer(post):
        top_answer = None
        like_num = 0
        for answer in post.answers:
            current_like_num = len(list(filter(is_like, answer.reactions)))
            if like_num < current_like_num:
                like_num = current_like_num
                top_answer = answer
        return top_answer
    return dict(post_top_answer=_post_top_answer)

# @forum_api.route('/')
# @login_required
# def index(current_user):
#     # Category definition here. The 'For me' category can only be accessed by logged in user
#     categories = ['me', 'all', 'new', 'pop', 'un']
#     post_category = request.args.get('cat')
#     if (post_category not in categories) or (post_category == 'me' and not current_user.is_authenticated):
#         return redirect(url_for('forum.index', cat='all'))
#     posts = []
#     posts_query = db.session.query(ForumPost)
#     if post_category == 'me':
#         # The user is authenticated, then find all the post which is posted by the member who has the same personality in the latest test result
#         if len(current_user.test_results) == 0:
#             posts = None
#         else:
#             posts = posts_query.filter(
#                 ForumPost.personality_id == current_user.test_results[-1].id).all()
#     elif post_category == 'all':
#         posts = posts_query.order_by(ForumPost.id).all()
#     elif post_category == 'new':
#         posts = posts_query.order_by(ForumPost.date_posted.desc()).all()
#     elif post_category == 'pop':
#         q = db.session.query(ForumPost, db.func.count(Answer.id).label(
#             'answer_count')).outerjoin(Answer).group_by(ForumPost.id).order_by(db.text('answer_count desc'))
#         res = q.all()
#         posts = [r[0] for r in res]
#     elif post_category == 'un':
#         posts = posts_query.outerjoin(Answer).filter(Answer.id == None).all()
#     return render_template('forum/index.html', cat=post_category, posts=posts)
@forum_api.route('/posts', methods=['GET'])
@login_required
def get_posts(current_user):
    """
    Get forum posts based on the category with pagination.
    Query parameters:
    - `cat`: Category of the posts (me, all, new, pop, un)
    - `page`: Page number (default: 1)
    - `per_page`: Items per page (default: 10)
    """
    categories = ['me', 'all', 'new', 'pop', 'un']
    post_category = request.args.get('cat', 'all')
    
    # Pagination parameters
    page = request.args.get('page', 1, type=int)
    per_page = request.args.get('per_page', 10, type=int)
    
    if (post_category not in categories) or (post_category == 'me' and not current_user.is_authenticated):
        return jsonify({"error": "Invalid category or unauthorized access"}), 403

    posts_query = db.session.query(ForumPost)
    posts = []

    # Fetch posts based on the category
    if post_category == 'me':
        if len(current_user.test_results) == 0:
            posts = []
            total_posts = 0
        else:
            personality_id = current_user.test_results[-1].id
            posts_query = posts_query.filter(ForumPost.personality_id == personality_id)
            total_posts = posts_query.count()
            posts = posts_query.order_by(ForumPost.id).offset((page - 1) * per_page).limit(per_page).all()
    elif post_category == 'all':
        total_posts = posts_query.count()
        posts = posts_query.order_by(ForumPost.id).offset((page - 1) * per_page).limit(per_page).all()
    elif post_category == 'new':
        total_posts = posts_query.count()
        posts = posts_query.order_by(ForumPost.date_posted.desc()).offset((page - 1) * per_page).limit(per_page).all()
    elif post_category == 'pop':
        q = db.session.query(ForumPost, db.func.count(Answer.id).label('answer_count')) \
                     .outerjoin(Answer) \
                     .group_by(ForumPost.id) \
                     .order_by(db.text('answer_count desc'))
        total_posts = q.count()
        posts = [r[0] for r in q.offset((page - 1) * per_page).limit(per_page).all()]
    elif post_category == 'un':
        q = posts_query.outerjoin(Answer).filter(Answer.id == None)
        total_posts = q.count()
        posts = q.offset((page - 1) * per_page).limit(per_page).all()

    posts_data = [
        {
            "id": post.id,
            "content": post.content,
            "date_posted": post.date_posted,
            "posted_by": post.member_id,
            "personality_id": post.personality_id,
            "answers_count": len(post.answers),
            "answers": [
                {
                    "id": answer.id,
                    "content": answer.content,
                    "date_posted": answer.date_posted,
                    "reaction_count": len([1 for reaction in answer.reactions if reaction.reaction_id == 1])
                } for answer in post.answers
            ]
        }
        for post in posts
    ]

    response = {
        "category": post_category,
        "posts": posts_data,
        "pagination": {
            "page": page,
            "per_page": per_page,
            "total_posts": total_posts,
            "total_pages": (total_posts + per_page - 1) // per_page,
            "has_next": page < (total_posts + per_page - 1) // per_page,
            "has_prev": page > 1
        }
    }
    
    return jsonify(response), 200



@forum_api.route('/posts/issue_list', methods=['GET'])
@login_required
# @activate_required
def issue_list(current_user):
    
        issues = db.session.query(Issue).order_by(Issue.name).all()
        issues_list = [{'id': issue.id, 'name': issue.name} for issue in issues]
        return jsonify({
            'can_post': len(current_user.test_results) > 0,
            'issues': issues_list
        }), 200


@forum_api.route('/posts/question', methods=['POST'])
@login_required
# @activate_required
def post_question(current_user):
    # Ensure the user has completed necessary tests
    if not current_user.test_results:
        return jsonify({'message': 'User has not completed the required tests.'}), 403
    
    data = request.get_json()
    content = data.get('content')
    issue_id = data.get('issue_id')

    # Check if the issue exists
    issue = db.session.query(Issue).filter(Issue.id == issue_id).first()
    if issue is None:
        return jsonify({'error': 'Issue not found'}), 400

    # Create and save the new post
    post = ForumPost(
        author=current_user,
        content=content,
        personality_id=current_user.test_results[-1].personality_id,
        issue_id=issue_id
    )

    db.session.add(post)

    # Automatically associate issue with current_user so it appears in /api/ist/ (Concerns List)
    existing_member_issue = db.session.query(MemberIssue).filter(
        MemberIssue.member_id == current_user.id,
        MemberIssue.issue_id == issue_id
    ).first()
    if not existing_member_issue:
        new_member_issue = MemberIssue(member_id=current_user.id, issue_id=issue_id, is_solved=False)
        db.session.add(new_member_issue)

    db.session.commit()

    return jsonify({
        'message': 'Post created successfully',
        'post_id': post.id,
        'redirect_url': f'/api/forum/posts/{post.id}'
    }), 201


@forum_api.route('/posts/<int:post_id>', methods=['GET'])
@login_required
def display_post(current_user, post_id):
    from .import base_url
    
    post = db.session.query(ForumPost).filter(ForumPost.id == post_id).first()
    
    if post is None:
        return jsonify({'error': 'Post not found'}), 404
    answers = []
    for i in post.answers:
        answer = {}
        answer["id"] = i.id
        answer["answered_on"]  = i.date_posted.strftime("%m-%d-%Y")
        answer["content"] = i.content
        if i.author:
            author_name_str = (i.author.name or "").strip()
            avatar_name_str = (i.author.avatar_name or "").strip()
            if author_name_str and author_name_str != "default_avatar_name":
                answer["author"] = author_name_str
            elif avatar_name_str and avatar_name_str != "default_avatar_name":
                answer["author"] = avatar_name_str
            else:
                answer["author"] = author_name_str or avatar_name_str or "Anonymous"
        else:
            answer["author"] = "Deleted_User"
        answer["author_image"] = base_url+"/static/img_avatars/"+i.author.avatar_image if i.author else "Deleted_User"
    
        answer["current_user_liked"] = len([1 for reaction in i.reactions if reaction.reaction_id == 1 and reaction.member_id == current_user.id]) > 0
        answer["current_user_disliked"] = len([1 for reaction in i.reactions if reaction.reaction_id == 2 and reaction.member_id == current_user.id]) > 0 
        
        answer["reaction_count"]= len([1 for reaction in i.reactions if reaction.reaction_id == 1])
        answer["dislike_count"]= len([1 for reaction in i.reactions if reaction.reaction_id == 2])
        answers.append(answer)
    post_data = {
        'id': post.id,
        'author_id': post.author.id,
        'author_name': post.author.name,
        'content': post.content,
        'personality_id': post.personality_id,
        'issue_id': post.issue_id,
        'answers' : answers,
        'created_at': post.date_posted.strftime('%Y-%m-%d %H:%M:%S')
        
    }

    return jsonify({'post': post_data}), 200


@forum_api.route('/posts/<int:post_id>/answer', methods=['POST'])
@login_required
def answer_post(current_user, post_id):
    # Check if the post exists
    post = db.session.query(ForumPost).filter(ForumPost.id == post_id).first()
    if post is None:
        return jsonify({'error': 'Post not found'}), 404

    # Get answer content from JSON request
    data = request.get_json()
    answer_content = data.get('content')

    if not answer_content:
        return jsonify({'error': 'Answer content is required'}), 400

    # Create and save the answer
    answer = Answer(post=post, author=current_user, content=answer_content)
    db.session.add(answer)
    db.session.commit()

    return jsonify({
        'message': 'Answer posted successfully',
        'answer_id': answer.id,
        'post_id': post_id
    }), 201


@forum_api.route('/reaction', methods=['POST'])
@login_required
def reaction(current_user):
    '''
    This method will update the reaction counter in the database and then return the counter value to the client. It will abort 400 if the client sends a bad request.
    '''
    data = request.get_json(silent=True) or {}
    reaction_ = data.get('reaction', None)
    try:
        post_id = int(data.get('post_id'))
        answer_id = int(data.get('answer_id'))
    except (TypeError, ValueError):
        return jsonify({"message": "post_id and answer_id are required", "status": False}), 400

    if reaction_ == True:
        reaction_name = "like"
    elif reaction_ == False:
        reaction_name = "dislike"
    else:
        return jsonify({"message": "reaction must be true or false", "status": False}), 400
    # Check if the reaction is allowed in the system
    reaction = db.session.query(Reaction).filter(
        Reaction.name == reaction_name).first()
    if not reaction:
        return jsonify({"message": "reaction not found", "status": False})

    # Check if the post exists
    post = db.session.query(ForumPost).filter(ForumPost.id == post_id).first()
    if not post:
        return jsonify({"message": "post not found", "status": False})

    # Check if the answer exists
    answer = db.session.query(Answer).filter(Answer.id == answer_id).first()
    if not answer:
        return jsonify({"message": "answer not found", "status": False}), 404

    # Check if the user has already performed this reaction on the answer
    existing_reaction = db.session.query(MemberAnswerReaction).filter_by(
        answer_id=answer_id, member_id=current_user.id).first()
    if existing_reaction:
        if existing_reaction.reaction_id == reaction.id:
            return jsonify({"message": "action already performed", "status": False})
        else:
            # Update the reaction type
            existing_reaction.reaction_id = reaction.id
            db.session.commit()
            
            # Fetch the total reaction count for the answer
            like_reaction_count = db.session.query(MemberAnswerReaction).filter(
                MemberAnswerReaction.answer_id == answer_id, MemberAnswerReaction.reaction_id == 1).count()
            return jsonify({
                "message": "reaction updated",
                "status": True,
                "reaction_count": like_reaction_count
            })

    # Add the reaction to the database
    new_react = MemberAnswerReaction(
        answer_id=answer_id, member_id=current_user.id, reaction_id=reaction.id)
    db.session.add(new_react)
    db.session.commit()

    # Fetch the total reaction count for the answer
    like_reaction_count = db.session.query(MemberAnswerReaction).filter(
        MemberAnswerReaction.answer_id == answer_id, MemberAnswerReaction.reaction_id == 1).count()
    # impo
    return jsonify({
        "message": "reaction added",
        "status": True,
        "reaction_count": like_reaction_count
        
    })
