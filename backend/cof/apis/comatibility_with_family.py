from flask.json import jsonify
from cof.models.model import *
from flask import Blueprint
from cof.models import db
from sqlalchemy import or_, and_
from dateutil.parser import parse
from .auth import login_required


compatibility_with_family = Blueprint('compatibility_api', __name__, url_prefix='/api/compatibility-family-friends')

# Set to False to use real DB data
USE_DUMMY_DATA = False

DUMMY_RESPONSE = {
    'member_id': 0,
    'personality_code': 'INTJ',
    'compatibilities': [
        {'member_id': 1001, 'name': 'Family Member', 'personality_code': 'ENFP', 'compatibility_score': 92, 'compatibility_color': '#4CAF50', 'month_year': '03-2026'},
        {'member_id': 1002, 'name': 'Friend One', 'personality_code': 'INFP', 'compatibility_score': 78, 'compatibility_color': '#8BC34A', 'month_year': '03-2026'},
        {'member_id': 1003, 'name': 'Friend Two', 'personality_code': 'ENTJ', 'compatibility_score': 65, 'compatibility_color': '#FFC107', 'month_year': '02-2026'},
    ]
}


def _chart_rows_for_pair(member_name, other_name):
    """
    Same lookup as views/home.seeCompatibility: person_1 = viewer, person_2 = other.
    If no rows, try reversed names (some data may be stored the other way).
    Returns (rows, reversed_flag).
    """
    rows = (
        compatibility_test_results_highchart.query.filter(
            and_(
                compatibility_test_results_highchart.person_1 == member_name,
                compatibility_test_results_highchart.person_2 == other_name,
            )
        )
        .order_by(compatibility_test_results_highchart.month_year.asc())
        .all()
    )
    if rows:
        return rows, False
    rows = (
        compatibility_test_results_highchart.query.filter(
            and_(
                compatibility_test_results_highchart.person_1 == other_name,
                compatibility_test_results_highchart.person_2 == member_name,
            )
        )
        .order_by(compatibility_test_results_highchart.month_year.asc())
        .all()
    )
    return rows, True


def _latest_chart_row(rows):
    """Pick the row with the latest month_year (same idea as end of seeCompatibility timeline)."""
    if not rows:
        return None
    best = rows[0]
    best_dt = None
    for r in rows:
        try:
            dt = parse(r.month_year)
        except (ValueError, TypeError):
            dt = None
        if dt is not None:
            if best_dt is None or dt > best_dt:
                best_dt = dt
                best = r
        elif best_dt is None:
            best = r
    return best


def _other_personality_code_from_row(row, member_is_person_1_in_row):
    """Map chart row to the *other* person's personality code."""
    if member_is_person_1_in_row:
        return (row.code_2 or '').strip().upper()
    return (row.code_1 or '').strip().upper()


@compatibility_with_family.route('/<int:member_id>', methods=['GET'])
@login_required
def get_member_compatibility(current_user, member_id):
    """
    List compatibility with each approved connection, using the same chart rows as
    web seeCompatibility: compatibility_test_results_highchart filtered by
    Member.name as person_1 / person_2 (not generic code_1-only lookup).
    """
    try:
        if USE_DUMMY_DATA:
            dummy = dict(DUMMY_RESPONSE)
            dummy['member_id'] = member_id
            return jsonify(dummy), 200

        if current_user.id != member_id:
            return jsonify({'error': 'Unauthorized'}), 403

        member = Member.query.get(member_id)
        if not member:
            return jsonify({'error': 'Member not found'}), 404

        latest_test = (
            PersonalityTestResult.query.filter_by(member_id=member_id)
            .order_by(PersonalityTestResult.date_test_taken.desc())
            .first()
        )
        member_personality = None
        if latest_test:
            code = db.session.query(Personality.code).filter_by(id=latest_test.personality_id).scalar()
            if code:
                member_personality = code.strip().upper()

        approved_connections = personality_share_results_with.query.filter(
            and_(
                personality_share_results_with.approved_by_2 == 1,
                or_(
                    personality_share_results_with.member_1_id == member_id,
                    personality_share_results_with.member_2_id == member_id,
                ),
            )
        ).all()

        connected_ids = set()
        for conn in approved_connections:
            connected_ids.add(conn.member_1_id)
            connected_ids.add(conn.member_2_id)
        connected_ids.discard(member_id)

        results = []
        for other_id in sorted(connected_ids):
            other_member = Member.query.get(other_id)
            if not other_member:
                continue

            rows, swapped = _chart_rows_for_pair(member.name, other_member.name)
            member_is_p1 = not swapped  # person_1 is member when not swapped

            summary = _latest_chart_row(rows)
            if summary:
                other_code = _other_personality_code_from_row(summary, member_is_p1)
                if not other_code:
                    ot = (
                        PersonalityTestResult.query.filter_by(member_id=other_id)
                        .order_by(PersonalityTestResult.date_test_taken.desc())
                        .first()
                    )
                    if ot:
                        c = db.session.query(Personality.code).filter_by(id=ot.personality_id).scalar()
                        if c:
                            other_code = c.strip().upper()

                try:
                    formatted_month = (
                        parse(summary.month_year).strftime('%b-%y') if summary.month_year else 'Unknown'
                    )
                except (ValueError, TypeError):
                    formatted_month = summary.month_year or 'Unknown'

                results.append(
                    {
                        'member_id': other_member.id,
                        'name': other_member.name,
                        'personality_code': other_code or None,
                        'compatibility_score': summary.score,
                        'compatibility_color': summary.compatibility_color,
                        'month_year': summary.month_year,
                        'month_year_display': formatted_month,
                        'timeline_count': len(rows),
                    }
                )
            else:
                other_code = None
                ot = (
                    PersonalityTestResult.query.filter_by(member_id=other_id)
                    .order_by(PersonalityTestResult.date_test_taken.desc())
                    .first()
                )
                if ot:
                    c = db.session.query(Personality.code).filter_by(id=ot.personality_id).scalar()
                    if c:
                        other_code = c.strip().upper()
                results.append(
                    {
                        'member_id': other_member.id,
                        'name': other_member.name,
                        'personality_code': other_code,
                        'compatibility_score': None,
                        'compatibility_color': None,
                        'month_year': None,
                        'month_year_display': None,
                        'timeline_count': 0,
                        'note': 'No chart rows for this name pair (same as empty seeCompatibility heatmap)',
                    }
                )

        results.sort(
            key=lambda x: (x['compatibility_score'] is None, -(x['compatibility_score'] or 0))
        )

        return jsonify(
            {
                'member_id': member_id,
                'personality_code': member_personality,
                'compatibilities': results,
            }
        ), 200

    except Exception as e:
        return jsonify(
            {
                'error': 'An error occurred while processing the request',
                'details': str(e),
            }
        ), 500
