from operator import attrgetter
from flask_login.utils import login_required
import sqlalchemy
from cof.models.model import Answer, Issue, MemberAnswerReaction, ForumPost, MemberRole, Reaction, db
from flask import Blueprint, json, redirect, request, abort, jsonify
from flask.helpers import url_for
from flask.templating import render_template
from flask_login import current_user
from cof.decorators import activate_required

forum = Blueprint('forum', __name__, url_prefix='/forum')

def is_like(member_reaction):
    '''
    Filter condition to filter out the like reaction in the reaction list
    '''
    return member_reaction.reaction.name == 'like'

@forum.context_processor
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

@forum.route('/')
def index():
    # Category definition here. The 'For me' category can only be accessed by logged in user
    categories = ['me', 'all', 'new', 'pop', 'un']
    post_category = request.args.get('cat')
    if post_category not in categories:
        post_category = 'all'
    elif post_category == 'me' and not current_user.is_authenticated:
        return redirect(url_for('forum.index', cat='all'))
    posts = []
    posts_query = db.session.query(ForumPost)
    if post_category == 'me':
        # The user is authenticated, then find all the post which is posted by the member who has the same personality in the latest test result
        if len(current_user.test_results) == 0:
            posts = None
        else:
            posts = posts_query.filter(
                ForumPost.personality_id == current_user.test_results[-1].id).all()
    elif post_category == 'all':
        posts = posts_query.order_by(ForumPost.id).all()
    elif post_category == 'new':
        posts = posts_query.order_by(ForumPost.date_posted.desc()).all()
    elif post_category == 'pop':
        # Subquery avoids GROUP BY on forum_post + ORDER BY label issues (PG) and heavy .count() on grouped queries.
        answer_counts = (
            db.session.query(Answer.post_id, db.func.count(Answer.id).label('cnt'))
            .filter(Answer.post_id.isnot(None))
            .group_by(Answer.post_id)
            .subquery()
        )
        posts = (
            db.session.query(ForumPost)
            .outerjoin(answer_counts, ForumPost.id == answer_counts.c.post_id)
            .order_by(db.func.coalesce(answer_counts.c.cnt, 0).desc(), ForumPost.id.desc())
            .all()
        )
    elif post_category == 'un':
        posts = posts_query.outerjoin(Answer).filter(Answer.id == None).all()
    return render_template('forum/index.html', cat=post_category, posts=posts)


@forum.route('posts/new', methods=['GET', 'POST'])
@login_required
@activate_required
def new_post():
    
    if request.method == 'GET':
        issues = db.session.query(Issue).order_by(Issue.name).all()
        return render_template('forum/new.html', can_post=(len(current_user.test_results) > 0), issues=issues)
    elif request.method == 'POST':
        
        if not current_user.test_results:
            return redirect('forum.new_post')
        content = request.form['content']
        issue_id = request.form['issue']
        # Check if issue existed
        issue = db.session.query(Issue).filter(Issue.id == issue_id).first()
        if issue is None:
            abort(400)
       
        post = ForumPost(author=current_user, content=content,
                         personality_id=current_user.test_results[-1].personality_id, issue_id=issue_id)

        db.session.add(post)
        db.session.commit()
        return redirect(url_for('forum.display_post', post_id=post.id))


@forum.route('posts/<int:post_id>')
def display_post(post_id):
    post = db.session.query(ForumPost).filter(ForumPost.id == post_id).first()
    if post is None:
        abort(404)
    return render_template('forum/post.html', post=post)


@forum.route('posts/<int:post_id>/answer', methods=['POST'])
@login_required
def answer_post(post_id):
    post = db.session.query(ForumPost).filter(ForumPost.id == post_id).first()
    if post is None:
        abort(400)
    answer_content = request.form['content']
    answer = Answer(post=post, author=current_user, content=answer_content)
    db.session.add(answer)
    db.session.commit()
    return redirect(url_for('forum.display_post', post_id=post_id))


@forum.route('reaction', methods=['POST'])
@login_required
@activate_required
def reaction():
    '''
    The client will make an ajax request to this path to update the reaction
    This method will update the reaction counter in the database and then return the counter value to the client. It will abort 400 if the client send bad request.
    '''
    data = request.get_json()
    print(request.get_json())
    reaction_name = data.get('reaction')
    post_id = int(data.get('post'))
    answer_index = int(data.get('answer'))

    # Check if the reaction is allowed in the system
    reaction = db.session.query(Reaction).filter(
        Reaction.name == reaction_name).first()
    if not reaction:
        return jsonify(False)

    # Check if the post is existed
    post = db.session.query(ForumPost).filter(ForumPost.id == post_id).first()
    if post is None or answer_index < 0 or answer_index >= len(post.answers):
        return jsonify(False)

    try:
        # Update the reaction if the user has already reacted
        cust_ans_react = db.session.query(MemberAnswerReaction).filter(
            MemberAnswerReaction.answer_id == post.answers[answer_index].id, MemberAnswerReaction.member_id == current_user.id).one()
        if cust_ans_react.reaction_id != reaction.id:
            # Update the reaction if the user choose different reaction
            cust_ans_react.reaction = reaction
        else:
            # Delete the reaction if the user choose the current reaction
            db.session.delete(cust_ans_react)
    except sqlalchemy.orm.exc.NoResultFound:
        # Create new reaction if the user hasn't reacted
        new_react = MemberAnswerReaction(
            answer_id=post.answers[answer_index].id, member_id=current_user.id, reaction_id=reaction.id)
        db.session.add(new_react)
    finally:
        db.session.commit()
    return jsonify(True)
