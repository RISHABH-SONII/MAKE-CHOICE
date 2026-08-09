from datetime import datetime, timedelta
from flask import json

from flask.helpers import url_for
from cof.decorators import activate_required
from flask.json import jsonify
from cof.models.model import Member, Personality, PersonalityTestResult, TestQuestion
from flask import Blueprint, session, abort, redirect
from flask.globals import request
from flask.templating import render_template
from flask_login import login_required, current_user
from ..models import db
from cof.decorators import corporate_admin_required

test = Blueprint('test', __name__, url_prefix='/test')


@test.route('/')
@login_required
@activate_required
def index():
    emotions = ["ang", "plea", "love",
                "naug", "hap", "sadd"]
    is_available = check_member_availability()
    # print("is_available",is_available)
    return render_template('test/index.html', is_available=is_available, emotions=emotions, next_test_date=get_next_test_date())


@test.route('/take', methods=['POST'])
@login_required
@activate_required
def take():
    # Check if user is available for taking the test
    if not check_member_availability():
        return redirect(url_for('test.index'))
    session['mood'] = request.form['mood']
    questions = db.session.query(TestQuestion).all()
    return render_template('test/take.html', questions=json.dumps([question.serialize for question in questions]))


@test.route('/finish', methods=['POST'])
@login_required
@activate_required
def finish():
    if not session.get('mood'):
        return redirect(url_for('test.index'))
    answers = request.form.getlist('answers')
    personality_code = find_personality_code(answers)
    # Find the personality in the database
    personality = db.session.query(Personality).filter(
        Personality.code == personality_code).first()
    # Add new personality test result
    if personality is not None:
        test_result = PersonalityTestResult(
            member_id=current_user.id,
            personality=personality,
            mood=session.get('mood'),
            date_test_taken=datetime.utcnow()
        )
        del session['mood']
        db.session.add(test_result)
        db.session.commit()
        
        # Generate/update career compatibility records based on latest quiz result
        # This preserves historical records by linking to test_result_id
        try:
            from cof.utils.career_generator import generate_career_compatibility
            generate_career_compatibility(current_user.id, personality.code, update_existing=True)
        except Exception as e:
            # Log error but don't fail the request
            import logging
            logging.error(f"Failed to generate career compatibility for user {current_user.id}: {e}")
        
        return redirect(url_for('test.result', result_id=test_result.id, first_time=True))
    abort(500)


@test.route('/result/<int:result_id>')
def result(result_id):
    res = db.session.query(PersonalityTestResult).filter(
        PersonalityTestResult.id == result_id).first()
    if res is None:
        abort(404)
    if(current_user.id != res.member_id) : abort(403)
    return render_template('test/result.html', result=res)


@test.route('/<int:user_id>/results')
@login_required
def results(user_id):
    
    if (current_user.role.name != 'company') : 
        if(current_user.id != user_id) : abort(403)
    member = db.session.query(Member).filter(
        Member.id == user_id).first()
    personality_types = db.session.query(Personality).all()
    personality_data = db.session.query(PersonalityTestResult).filter(PersonalityTestResult.member_id == user_id).order_by(PersonalityTestResult.date_test_taken.asc()).all()

    types =[]
    for i in personality_types : 
        types.append(i.name)
    # print(types)

    is_available = check_member_availability_for_member(user_id)
    next_test_date = get_next_test_date_for_member(user_id)
    return render_template(
        'test/results.html',
        customer=member,
        personalities=types,
        data=personality_data,
        is_available=is_available,
        next_test_date=next_test_date,
    )


def check_member_availability_for_member(member_id):
    test_results = (
        db.session.query(PersonalityTestResult)
        .filter(PersonalityTestResult.member_id == member_id)
        .order_by(PersonalityTestResult.date_test_taken.asc())
        .all()
    )
    if len(test_results) > 0:
        latest_test = test_results[-1]
        delta_time = datetime.now().date() - latest_test.date_test_taken.date()
        if int(delta_time.days) >= 30:
            return True
        return False
    return True


def get_next_test_date_for_member(member_id):
    test_results = (
        db.session.query(PersonalityTestResult)
        .filter(PersonalityTestResult.member_id == member_id)
        .order_by(PersonalityTestResult.date_test_taken.asc())
        .all()
    )
    if len(test_results) == 0:
        return None
    latest_test = test_results[-1]
    return latest_test.date_test_taken.date() + timedelta(days=30)


def check_member_availability():
    return check_member_availability_for_member(current_user.id)


def get_next_test_date():
    return get_next_test_date_for_member(current_user.id)


def find_personality_code(answers):
    result = [0, 0, 0, 0, 0, 0, 0, 0]
    for i in range(0, len(answers)):
        off = 0
        if answers[i] == 'b':
            off = 1
        if (i % 7) == 0:
            result[0+off] += 1
        elif (i % 7) == 1 or (i % 7) == 2:
            result[2+off] += 1
        elif (i % 7) == 3 or (i % 7) == 4:
            result[4+off] += 1
        else:
            result[6+off] += 1

    ans = ""
    if result[0] > result[1]:
        ans = ans + "E"
    else:
        ans = ans + "I"

    if result[1] > result[2]:
        ans = ans + "S"
    else:
        ans = ans + "N"

    if result[3] > result[4]:
        ans = ans + "T"
    else:
        ans = ans + "F"

    if result[5] > result[6]:
        ans = ans + "J"
    else:
        ans = ans + "P"

    return ans
