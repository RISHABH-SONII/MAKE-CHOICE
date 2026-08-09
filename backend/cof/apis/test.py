from datetime import datetime, timedelta
from flask import json
from sqlalchemy import desc
from flask.helpers import url_for
from cof.decorators import activate_required
from flask.json import jsonify
from cof.models.model import Member, Personality, PersonalityTestResult, TestQuestion
from flask import Blueprint, session, abort, redirect
from flask.globals import request
from flask.templating import render_template
from ..models import db
from cof.decorators import corporate_admin_required
from .auth import  login_required

test_api = Blueprint('test_api', __name__, url_prefix='/api/test')

def generate_question_and_images(questions):
    result = []
    for i,  j in enumerate(questions):
        record = j.serialize
        index= i+1
        record["img_a"] = f"static/img_ques/{index}-a.jpg"
        record["img_b"] = f"static/img_ques/{index}-b.jpg"
        result.append(record)
    return result


@test_api.route('/')
@login_required
def index(current_user):
    emotions = ["ang", "plea", "love",
                "naug", "hap", "sadd"]
    is_available = check_member_availability(current_user)
    return render_template('test/index.html', is_available=is_available, emotions=emotions, next_test_date=get_next_test_date(current_user))
 

@test_api.route('/take', methods=['POST'])
def take():
    data = request.get_json()
    session['mood'] = data.get('mood')
    questions = db.session.query(TestQuestion).all()
    response = generate_question_and_images(questions)
    return jsonify(response), 200


@test_api.route('/finish', methods=['POST'])
@login_required
# @activate_required
def finish(current_user):
    data = request.get_json()
    # Ensure the session contains the mood
    mood  =  data.get('mood')
    if not mood:
        return jsonify({'error': 'Mood not found in request'}), 400

    # data = request.get_json()
    # Get the user's answers from the form
    answers = data.get('answers')
    if not answers:
        return jsonify({'error': 'Please submit answer to proceed further.'}), 400
    # Find the personality code based on the answers
    personality_code = find_personality_code(answers)

    # Query the personality from the database
    personality = db.session.query(Personality).filter(
        Personality.code == personality_code).first()

    # If personality exists, save the test result
    if personality is not None:
        test_result = PersonalityTestResult(
            member_id=current_user.id,
            personality=personality,
            mood= mood #session.get('mood')
        )
        # Remove the mood from the session after storing it
        # del session['mood']

        # Add and commit the new personality test result to the database
        db.session.add(test_result)
        db.session.commit()

        # Return a JSON response with the test result details
        return jsonify({
            'result_id': test_result.id,
            'personality_code': personality.code,
            'personality_name': personality.name,
            'mood': test_result.mood,
            'message': 'Test completed successfully',
            'first_time': True
        }), 200

    # If no matching personality was found, return a server error
    return jsonify({'error': 'Internal server error, personality not found'}), 500


@test_api.route('/result/<int:result_id>', methods=['GET'])
@login_required
def get_test_result(current_user, result_id):
    # Retrieve the test result from the database
    res = db.session.query(PersonalityTestResult).filter(
        PersonalityTestResult.id == result_id
    ).first()

    # If the result does not exist, return a 404 error
    if res is None:
        return jsonify({'error': 'Result not found'}), 404
    # Check if the current user is authorized to view this result
    if current_user.id != res.member_id:
        return jsonify({'error': 'Forbidden access'}), 403

    # Serialize the result data
    result_data = {
        'result_id': res.id,
        'member_id': res.member_id,
        'personality_code': res.personality.code,
        'personality_name': res.personality.name,
        'mood': res.mood,
        'test_date': res.date_test_taken.strftime('%Y-%m-%d %H:%M:%S')
    }
    return jsonify(result_data), 200

@test_api.route('/api/<int:user_id>/results', methods=['GET'])
@login_required
def get_user_results(current_user, user_id):
    # Ensure the current user is authorized to view the results
    if current_user.role.name != 'company':
        if current_user.id != user_id:
            return jsonify({'error': 'Forbidden access'}), 403

    # Retrieve the member information
    member = db.session.query(Member).filter(Member.id == user_id).first()

    # If the member does not exist, return a 404 error
    if member is None:
        return jsonify({'error': 'Member not found'}), 404

    # Get all personality types
    personality_types = db.session.query(Personality).all()

    # Get personality test results for the given user, ordered by test date
    personality_data = db.session.query(PersonalityTestResult).filter(
        PersonalityTestResult.member_id == user_id
    ).order_by(PersonalityTestResult.date_test_taken.asc()).all()

    # Serialize personality types
    types = [p.name for p in personality_types]

    # Serialize test results
    results = [
        {
            'result_id': result.id,
            'personality_code': result.personality.code,
            'personality_name': result.personality.name,
            'mood': result.mood,
            'date_test_taken': result.date_test_taken.strftime('%Y-%m-%d %H:%M:%S')
        }
        for result in personality_data
    ]

    # Return the data as a JSON response
    return jsonify({
        'member': {
            'id': member.id,
            'name': member.name,  # Assuming `name` is a field in Member
            'email': member.email  # Assuming `email` is a field in Member
        },
        'personalities': types,
        'results': results
    }), 200


def check_member_availability(current_user):
    # Get the latest test (the last item in the array)
    test_results = db.session.query(PersonalityTestResult).filter(PersonalityTestResult.member_id == current_user.id).order_by(PersonalityTestResult.date_test_taken.asc()).all()
    #print(db.session.query(PersonalityTestResult).filter(PersonalityTestResult.member_id == current_user.id).order_by(PersonalityTestResult.date_test_taken).all())

    if len(test_results) > 0:
        latest_test = test_results[-1]
        delta_time = datetime.now().date() - latest_test.date_test_taken.date()
        
        if int(delta_time.days) >= 30:
            return True
        else : return False
    return True


def get_next_test_date(current_user):
    if len(current_user.test_results) == 0:
        return None
    test_results = db.session.query(PersonalityTestResult).filter(PersonalityTestResult.member_id == current_user.id).order_by(PersonalityTestResult.date_test_taken.asc()).all()    
    latest_test = test_results[-1]
    
    return latest_test.date_test_taken.date() + timedelta(days=30)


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




@test_api.route('/result/list', methods=['GET'])
@login_required
def list_all_result(current_user):
    # Retrieve the test result from the database
    result = db.session.query(PersonalityTestResult).filter(
        PersonalityTestResult.member_id == current_user.id
    ).order_by(desc(PersonalityTestResult.date_test_taken)).all()
   
    result_data = {"result" : [{
        'result_id': res.id,
        'personality_code': res.personality.code,
        'personality_name': res.personality.name,
        'mood': res.mood,
        'test_date': res.date_test_taken.strftime('%Y-%m-%d %H:%M:%S')
    } for res in result ]}
    return jsonify(result_data), 200
