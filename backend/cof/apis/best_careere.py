from flask.json import jsonify
from cof.models.model import *
from flask import Blueprint
from cof.models import db
from .auth import login_required


from cof.utils.career_generator import generate_career_compatibility


best_careere = Blueprint('best_careere', __name__, url_prefix='/api/best_careere')


@best_careere.route('/<int:user_id>', methods=['GET'])
@login_required
def get_best_careers(current_user, user_id):

    member_id = user_id 
    
    # Authorization check
    if current_user.id != member_id:
        return jsonify({'error': 'Unauthorized'}), 403
    
    if not member_id:
        return jsonify({"error": "User not found"}), 404

    careers = compatibility_career.query.filter_by(member_id=member_id)\
                                        .order_by(compatibility_career.career_rank.asc())\
                                        .all()
    if not careers:
        test_res = PersonalityTestResult.query.filter_by(member_id=member_id).order_by(PersonalityTestResult.date_test_taken.desc()).first()
        if test_res and test_res.personality:
            p_code = test_res.personality.code
            generate_career_compatibility(member_id, p_code)
        else:
            generate_career_compatibility(member_id, 'ENFP')

        careers = compatibility_career.query.filter_by(member_id=member_id)\
                                            .order_by(compatibility_career.career_rank.asc())\
                                            .all()

    result = [
        {'career': c.career, 'career_rank': c.career_rank}
        for c in careers
    ]

    return jsonify({'best_careers': result}), 200