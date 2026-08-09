from flask import Blueprint, jsonify
from flask_login import login_required, current_user
from cof.models import personality_share_results_with, Vote, db

connection_comparison_with_vote = Blueprint('connection_comparison_with_vote', __name__, url_prefix='/api')

@connection_comparison_with_vote.route('/connections/<int:other_user_id>/comparison', methods=['GET'])
@login_required
def get_connection_comparison(other_user_id):
    # Connection check
    connection = personality_share_results_with.query.filter_by(
        member_1_id=other_user_id,
        member_2_id=current_user.id,
        approved_by_2=1
    ).first()

    if not connection:
        connection = personality_share_results_with.query.filter_by(
            member_1_id=current_user.id,
            member_2_id=other_user_id,
            approved_by_2=1
        ).first()

    if not connection:
        return jsonify({'error': 'Connection not found or not approved'}), 404

    user_id1 = connection.member_1_id
    user_id2 = connection.member_2_id

    # Match percentage calculate karna using Vote model
    answers1 = {a.poll_id: a.choice for a in Vote.query.filter_by(member_id=user_id1).all()}
    answers2 = {a.poll_id: a.choice for a in Vote.query.filter_by(member_id=user_id2).all()}
    common_questions = set(answers1.keys()) & set(answers2.keys())
    if not common_questions:
        match_percentage = 0
    else:
        matches = sum(1 for q in common_questions if answers1[q] == answers2[q])
        match_percentage = (matches / len(common_questions)) * 100

    # Percentile calculate karna
    connections = personality_share_results_with.query.filter(
        ((personality_share_results_with.member_1_id == current_user.id) | 
         (personality_share_results_with.member_2_id == current_user.id)) &
        (personality_share_results_with.approved_by_2 == 1)
    ).all()

    other_percentages = []
    for conn in connections:
        if (conn.member_1_id == user_id1 and conn.member_2_id == user_id2) or \
           (conn.member_1_id == user_id2 and conn.member_2_id == user_id1):
            continue
        other_user = conn.member_2_id if conn.member_1_id == current_user.id else conn.member_1_id
        answers_current = {a.poll_id: a.choice for a in Vote.query.filter_by(member_id=current_user.id).all()}
        answers_other = {a.poll_id: a.choice for a in Vote.query.filter_by(member_id=other_user).all()}
        common_questions_other = set(answers_current.keys()) & set(answers_other.keys())
        if common_questions_other:
            matches_other = sum(1 for q in common_questions_other if answers_current[q] == answers_other[q])
            other_percentages.append((matches_other / len(common_questions_other)) * 100)

    if not other_percentages:
        return jsonify({'percentile': 0, 'graph_data': {'match_percentage': match_percentage, 'other_percentages': []}}), 200

    below = sum(1 for p in other_percentages if p < match_percentage)
    percentile = (below / len(other_percentages)) * 100

    return jsonify({
        'match_percentage': match_percentage,
        'percentile': percentile,
        'graph_data': {'match_percentage': match_percentage, 'other_percentages': other_percentages}
    }), 200
    

@connection_comparison_with_vote.route('/connections/<int:other_user_id>', methods=['DELETE'])
@login_required
def delete_connection(other_user_id):
    # Connection check
    connection = personality_share_results_with.query.filter_by(
        member_1_id=other_user_id,
        member_2_id=current_user.id,
        approved_by_2=1
    ).first()

    if not connection:
        connection = personality_share_results_with.query.filter_by(
            member_1_id=current_user.id,
            member_2_id=other_user_id,
            approved_by_2=1
        ).first()

    if not connection:
        return jsonify({'error': 'Connection not found or not approved'}), 404

    try:
        db.session.delete(connection)
        db.session.commit()
        return jsonify({'message': 'Connection deleted'}), 200
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': 'Error deleting connection'}), 500