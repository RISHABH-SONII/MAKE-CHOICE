from flask import Blueprint, request, jsonify, abort
from .auth import login_required
from cof.models.model import (
    Issue, IssueSymptom, MemberIssue, Symptom, IssuePersonality, PersonalityIssueTreatment
)
from cof.models import db
import sqlalchemy

ist_api = Blueprint('ist_api', __name__, url_prefix='/api/ist')

@ist_api.route('/')
@login_required
def index(current_user):
    """
    Display user's issues and treatments as JSON.
    Auto-syncs issues from the user's posted questions.
    """
    try:
        from cof.models.model import ForumPost
        user_posts = db.session.query(ForumPost.issue_id).filter(
            ForumPost.member_id == current_user.id,
            ForumPost.issue_id != None
        ).distinct().all()

        for (p_issue_id,) in user_posts:
            if p_issue_id:
                existing = db.session.query(MemberIssue).filter(
                    MemberIssue.member_id == current_user.id,
                    MemberIssue.issue_id == p_issue_id
                ).first()
                if not existing:
                    db.session.add(MemberIssue(member_id=current_user.id, issue_id=p_issue_id, is_solved=False))
                    db.session.commit()
    except Exception:
        db.session.rollback()

    member_issues = db.session.query(MemberIssue).filter(MemberIssue.member_id == current_user.id).all()
    issues = [
        {
            "issue_id": issue.issue.id,
            "issue_name": issue.issue.name,
            "is_solved": issue.is_solved,
        }
        for issue in member_issues if issue.issue
    ]
    return jsonify({"issues": issues})


@ist_api.route('/issues/add', methods=['GET'])
@login_required
def add_issue_api(current_user):
    # Retrieve the category parameter
    cat = request.args.get('cat', 'all2')  # Default to 'all2' if not provided
    categories = ['me', 'all', 'me2', 'all2']

    if cat not in categories:
        return jsonify({'error': 'Invalid category'}), 400

    # Fetch user's test results
    if len(current_user.test_results) == 0:
        issues = None
    elif cat == 'me':
        current_personality_id = current_user.test_results[-1].personality.id
        issues = db.session.query(Issue).outerjoin(IssuePersonality).filter(
            IssuePersonality.personality_id == current_personality_id
        ).order_by(Issue.name).all()
    else:
        issues = db.session.query(Issue).order_by(Issue.name).all()

    # Collect member issues for the current user
    member_issues = db.session.query(MemberIssue).filter(
        MemberIssue.member_id == current_user.id
    ).all()
    issues_name_list = [issue.issue.name for issue in member_issues]

    # Retrieve the latest issue
    latest_issue = (
        db.session.query(MemberIssue)
        .filter(MemberIssue.member_id == current_user.id)
        .order_by(MemberIssue.date_take.asc())
        .first()
    )

    # Format response data
    response_data = {
        'category': cat,
        'issues': [{'id': issue.id, 'name': issue.name} for issue in issues] if issues else [],
        'latest_issue_id': latest_issue.issue_id if latest_issue else None,
        'issues_name_list': issues_name_list,
    }

    return jsonify(response_data), 200


@ist_api.route('/issues/<string:issue_id>/symptoms', methods=['GET'])
@login_required
def get_symptoms_by_issue(current_user, issue_id):
    # Fetch the issue to ensure it exists
    issue = Issue.query.get(issue_id)
    if not issue:
        abort(404, description="Issue not found")

    # Fetch symptoms associated with the issue
    symptoms = IssueSymptom.query.filter_by(issue_id=issue_id).all()

    # Construct response
    response = []
    for entry in symptoms:
        symptom = Symptom.query.get(entry.symptom_id)
        if symptom:
            response.append({
                'symptom_id': symptom.id,
                'symptom_name': symptom.name
            })

    return jsonify({
        'issue_id': issue_id,
        'symptoms': response
    })


@ist_api.route('/issues/add', methods=['POST'])
@login_required
def add_issue(current_user):
    """
    Add a new issue for the current user.
    """
    data = request.json
    issue_id = data.get('issue_id')

    if not issue_id:
        return jsonify({"message": "Issue ID is required"}), 400

    if len(current_user.test_results) == 0:
        return jsonify({"message": "Please complete a personality test before adding issues"}), 400

    member_issue = MemberIssue(member_id=current_user.id, issue_id=issue_id)

    try:
        db.session.add(member_issue)
        db.session.commit()
    except sqlalchemy.exc.IntegrityError:
        db.session.rollback()
        return jsonify({"message": "This issue has already been added"}), 400

    current_personality_id = current_user.test_results[-1].personality_id
    issue_personality = db.session.query(IssuePersonality).filter(
        IssuePersonality.issue_id == issue_id,
        IssuePersonality.personality_id == current_personality_id
    ).first()

    if issue_personality is None:
        issue_personality = IssuePersonality(issue_id=issue_id, personality_id=current_personality_id, rate=1)
        db.session.add(issue_personality)
    else:
        issue_personality.rate += 1

    db.session.commit()
    return jsonify({"message": "Issue added successfully", "issue_id": issue_id})


@ist_api.route('/<issue_id>/symptoms', methods=['GET', 'POST'])
@login_required
def choose_symptoms(current_user, issue_id):
    """
    Add or get symptoms for an issue.
    """
    if request.method == 'GET':
        symptoms = db.session.query(Symptom).outerjoin(IssueSymptom).filter(
            IssueSymptom.issue_id == issue_id, Symptom.is_approved == True
        ).all()
        symptoms_data = [{"id": symptom.id, "name": symptom.name} for symptom in symptoms]
        return jsonify({"symptoms": symptoms_data})

    elif request.method == 'POST':
        data = request.json
        symptoms = data.get('symptoms', [])

        for symptom_id in symptoms:
            issue_symptom = db.session.query(IssueSymptom).filter(
                IssueSymptom.symptom_id == symptom_id, IssueSymptom.issue_id == issue_id
            ).first()
            if not issue_symptom:
                return jsonify({"error": f"Invalid symptom ID: {symptom_id}"}), 400
            issue_symptom.weight += 1

        db.session.commit()
        return jsonify({"message": "Symptoms updated successfully"})



@ist_api.route('/issues/<issue_id>', methods=['GET'])
@login_required
def display_issue_treatment_api(current_user, issue_id):
    # Fetch member issue treatment
    member_issue_treatment = db.session.query(MemberIssue).filter(
        MemberIssue.member_id == current_user.id, MemberIssue.issue_id == issue_id).first()

    if member_issue_treatment is None:
        return jsonify({'error': 'Issue not found'}), 404

    if len(current_user.test_results) == 0:
        return jsonify({'error': 'Please complete a personality test first'}), 400

    # Fetch personality ID and related treatments
    personality_id = current_user.test_results[-1].personality_id
    personality_issue_treatment = db.session.query(PersonalityIssueTreatment).filter(
        PersonalityIssueTreatment.personality_id == personality_id,
        PersonalityIssueTreatment.issue_id == issue_id
    ).all()

    # Process treatments
    dict1, dict2, verified_details, generic_details = {}, {}, [], []
    verified_ids, generic_ids = [], []

    for treatment in member_issue_treatment.issue.treatments:
        dict1[treatment.treatment.id] = {
            'name': treatment.treatment.name,
            'detail': treatment.treatment.detail
        }

    for treatment in personality_issue_treatment:
        dict2[treatment.treatment.id] = {
            'name': treatment.treatment.name,
            'detail': treatment.treatment.detail,
            'score': treatment.score
        }
    if not dict2:
        for treatment_id, data in dict1.items():
            generic_details.append({'id': treatment_id, **data})
            generic_ids.append(treatment_id)
    else:
        for treatment_id, data in dict1.items():
            if treatment_id in dict2:
                if dict2[treatment_id]['score'] > 0:
                    verified_details.append({'id': treatment_id, **dict2[treatment_id]})
                    verified_ids.append(treatment_id)
                else:
                    generic_details.append({'id': treatment_id, **dict2[treatment_id]})
                    generic_ids.append(treatment_id)
            else:
                generic_details.append({'id': treatment_id, **data})
                generic_ids.append(treatment_id)

    # Create response structure
    response_data = {
        'member_issue_treatment': {
            'issue_id': member_issue_treatment.issue.id,
            'issue_name': member_issue_treatment.issue.name,
            'is_solved': member_issue_treatment.is_solved
        },
        'verified_treatments': {
            'ids': verified_ids,
            'details': verified_details
        },
        'generic_treatments': {
            'ids': generic_ids,
            'details': generic_details
        }
    }

    return jsonify(response_data), 200


@ist_api.route('/issues/<issue_id>/solve', methods=['POST'])
@login_required
def solve_issue(current_user, issue_id):
    """
    Mark an issue as solved for the current user.
    """
    data = request.json
    treatment_ids = data.get('treatments', [])

    member_issue = db.session.query(MemberIssue).filter(
        MemberIssue.member_id == current_user.id, MemberIssue.issue_id == issue_id
    ).first()

    if not member_issue or member_issue.is_solved:
        return jsonify({"error": "Issue not found or already solved"}), 400

    if len(current_user.test_results) == 0:
        return jsonify({"error": "Please complete a personality test first"}), 400

    member_issue.is_solved = True
    personality_id = current_user.test_results[-1].personality_id

    for treatment_id in treatment_ids:
        personality_issue_treatment = db.session.query(PersonalityIssueTreatment).filter(
            PersonalityIssueTreatment.personality_id == personality_id,
            PersonalityIssueTreatment.issue_id == issue_id,
            PersonalityIssueTreatment.treatment_id == treatment_id
        ).first()
        if personality_issue_treatment:
            personality_issue_treatment.score += 1

    db.session.commit()
    return jsonify({"message": "Issue marked as solved"})


@ist_api.route('/issues/<issue_id>/unsolve', methods=['POST'])
@login_required
def unsolve_issue(current_user, issue_id):
    """
    Mark an issue as unsolved for the current user.
    """
    member_issue = db.session.query(MemberIssue).filter(
        MemberIssue.member_id == current_user.id, MemberIssue.issue_id == issue_id
    ).first()

    if not member_issue:
        return jsonify({"error": "Issue not found"}), 400

    member_issue.is_solved = False
    db.session.commit()
    return jsonify({"message": "Issue marked as unsolved"})


@ist_api.route('/issues/guess', methods=['GET'])
@login_required
def guess_issue(current_user):
    """
    Get all issues and their symptoms.
    """
    issues = db.session.query(Issue).all()
    issues_data = [
        {
            "id": issue.id,
            "name": issue.name,
            "symptoms": [{"id": sym.symptom.id, "name": sym.symptom.name} for sym in issue.symptoms]
        }
        for issue in issues
    ]
    return jsonify({"issues": issues_data})
