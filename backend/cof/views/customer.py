from flask import Blueprint, render_template, redirect, request, session, flash, g
from flask.helpers import url_for
from ..models import Customer, ForumPost, Personality, TestQuestion, db

customer = Blueprint('customer', __name__, url_prefix='/user')

@customer.before_request
def check_login():
    g.customer = None
    if session.get('customer'):
        g.customer = session.get('customer')
    elif session.get('member'):
        customer = db.Query(Customer).filter(Customer.id == session.get('member').id).first()
        session['customer'] = customer
        g.customer = customer

'''
Display the customer dashboard on customer main page.
This page will show the personality insight, customer's issues and treatments
'''
@customer.route('/', strict_slashes=False)
def index():
    if not g.customer:
        flash('You have to log in to access the page')
        return redirect(url_for('home.login'))
    customer = g.customer 
    g.issues = customer.issues
    g.personalities = customer.personalities
    return render_template('customer/index.html')

'''
Display the profile page and update profile page
'''
@customer.route('/profile', methods=['GET', 'POST'])
def profile():
    if not g.customer:
        flash('You have to log in to access the page')
        return redirect(url_for('home.login'))
    if request.method == 'GET':
        return render_template('customer/profile.html')
    elif request.method == 'POST':
        return redirect('/user/profile')

'''
Display edit profile page
'''
@customer.route('/profile/edit')
def display_edit_profile():
    if not g.customer:
        flash('You have to log in to access the page')
        return redirect(url_for('home.login'))

    return render_template('customer/edit_profile.html')

'''Test'''
@customer.route('/test', methods=['GET', 'POST'])
def test():
    if not g.customer:
        flash('You have to log in to access the page')
        return redirect(url_for('home.login'))

    if request.method == 'GET':
        return render_template('/customer/test_intro.html')
    elif request.method == 'POST':
        mood = request.form['mood']
        session['mood'] = mood
        questions = db.Query(TestQuestion).all()
        return render_template('/customer/test_take.html', questions=questions)

@customer.route('/test/finish', methods=['POST'])
def finish_test():
    if not g.customer:
        flash('You have to log in to access the page')
        return redirect(url_for('home.login'))

    answers = request.form['answers']
    personality_code = find_result(answers)
    personality = db.Query(Personality).filter(Personality.personality_code == personality_code).first()

    # TODO: Redirect to the test result where the user can share it
    return redirect('/')

def find_result(answers):
    result = [0,0,0,0,0,0,0,0]
    for i in range(0,len(answers)):
        off= 0
        if answers[i] == 'b' :
            off= 1
        if (i%7) == 0:
            result[0+off] += 1
        elif (i%7) == 1 or (i%7) == 2 :
            result[2+off] += 1
        elif (i%7) == 3 or (i%7) == 4 :
            result[4+off] += 1
        else:
            result[6+off] += 1

    ans = ""
    if result[0] > result[1] :
         ans = ans + "E"
    else:
         ans = ans + "I"

    if result[1] > result[2] :
         ans = ans + "S"
    else:
         ans = ans + "N"

    if result[3] > result[4] :
         ans = ans + "T"
    else:
         ans = ans + "F"

    if result[5] > result[6] :
         ans = ans + "J"
    else:
         ans = ans + "P"

    return ans

# Don't use this code, please. This is function is hard-coded
def find_result_detail(ans):

    cat_code = ""
    name = ""
    category = ""

    if ans[1] == 'N' and (ans[2] == 'T' or ans[2] == 'F'):
        cat_code = ans[1]+ans[2]
    else:
        cat_code = ans[1]+ans[3]

    if cat_code == 'NT':
        category = 'Analyst'
    elif cat_code == 'NF':
        category = 'Diplomats'
    elif cat_code == 'NF':
        category = 'Sentinels'
    else:
        category = 'Explorers'

    if ans == 'INTJ':
        name = 'Architect'
    elif ans == 'INTP':
        name = 'Logician'
    elif ans == 'ENTJ':
        name = 'Commander'
    elif ans == 'ENTP':
        name = 'Debater'

    elif ans == 'INFJ':
        name = 'Advocate'
    elif ans == 'INFP':
        name = 'Mediator'
    elif ans == 'ENFJ':
        name = 'Protagonist'
    elif ans == 'ENFP':
        name = 'Campaigner'

    elif ans == 'ISTJ':
        name = 'Logistician'
    elif ans == 'ISFJ':
        name = 'Defender'
    elif ans == 'ESTJ':
        name = 'Executive'
    elif ans == 'ESFJ':
        name = 'Consul'

    elif ans == 'ISTP':
        name = 'Vituoso'
    elif ans == 'ISFP':
        name = 'ESTP'
    elif ans == 'Adventurer':
        name = 'Entrepreneur'
    elif ans == 'ESFP':
        name = 'Entertainer'

    return cat_code, category, name

'''Forum'''
@customer.route('/forum')
def display_forum():
    if not g.customer:
        flash('You have to log in to access the page')
        return redirect(url_for('home.login'))

    category = request.args.get('category')
    # Get customer's posts
    # Get posts from people who have the same personality
    # Get all posts
    # Get newest posts
    # Get popular posts
    # Get unanswered posts
    posts = db.Query(ForumPost).all()
    return render_template('customer/forum.html', posts = posts)

@customer.route('/forum/posts/new', methods=['GET', 'POST'])
def new_post():
    if not g.customer:
        flash('You have to log in to access the page')
        return redirect(url_for('home.login'))

    if request.method == 'GET':
        return render_template('customer/new_post.html')
    if request.method == 'POST':
        return redirect('/forum?category=my')

@customer.route('/forum/posts/<id>/edit', methods=['GET', 'POST'])
def edit_post():
    if request.method == 'GET':
        return render_template('customer/post')
    elif request.method == 'POST':
        return redirect('/forum/posts')

@customer.route('/forum/posts/<id>/delete')
def delete_post():
    return redirect('/forum/posts')