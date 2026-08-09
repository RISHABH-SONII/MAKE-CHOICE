from flask.json import jsonify
from cof.models.model import *
from flask import Blueprint
from cof.models import db
from .auth import login_required
from sqlalchemy import or_
from dateutil.parser import parse

compatibility_result = Blueprint('compatibility_result', __name__, url_prefix='/api/compatibility_result')

def get_member_by(user_id):
    user_entity = db.with_polymorphic(Member, '*')
    return db.session.query(user_entity).filter(Member.id == user_id).first()

@compatibility_result.route('/<int:user_id>', methods=['GET'])
@login_required
def get_compatibility_result(current_user, user_id):
    # Authorization check
    if current_user.id != user_id:
        return jsonify({'message': 'Unauthorized'}), 403

    member_id = user_id 
    # Fetch the member
    member = Member.query.get(member_id)
    if not member:
        return jsonify({'message': 'Member not found'}), 404

    member_name = member.name  # Use actual member name, avoid hardcoding
    # member_name = "Prashant"

    # Get latest test result
    test_result = PersonalityTestResult.query.filter_by(member_id=member_id).order_by(PersonalityTestResult.date_test_taken.desc()).first()
    if not test_result:
        return jsonify({'message': 'No test results found'}), 404

    # Fetch compatibility scores for person_1 OR person_2
    scores = compatibility_test_results_highchart.query.filter(
        or_(
            compatibility_test_results_highchart.person_1 == member_name,
            compatibility_test_results_highchart.person_2 == member_name
        )
    ).all()

    # Process scores to avoid duplicates
    scores_data = []
    seen_pairs = set()  # Track unique (other_person, month_year) pairs
    for s in scores:
        # Determine current user and other person
        if s.person_1 == member_name:
            other_person = s.person_2
            pair_key = (other_person, s.month_year)
        else:
            other_person = s.person_1
            pair_key = (other_person, s.month_year)

        # Only include if pair hasn't been seen
        if pair_key not in seen_pairs:
            seen_pairs.add(pair_key)
            scores_data.append({
                "person_2": s.person_2,
                "code_1": s.code_1,
                "code_2": s.code_2,
                "score": s.score,
                "color": s.compatibility_color,
                "month_year": parse(s.month_year).strftime("%b-%y") if s.month_year else "Unknown"
            })

    data = {
        "date_test_taken": test_result.date_test_taken.isoformat(),
        "mood": test_result.mood,
        "personality": test_result.personality.name if test_result.personality and hasattr(test_result.personality, 'name') else None,
        "compatibility_scores": scores_data
    }

    if not scores_data:
        data["message"] = "No compatibility scores found"

    return jsonify(data)
