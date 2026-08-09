import json
from flask.helpers import flash
import sqlalchemy
from cof.models.model import Issue, IssueSymptom, MemberIssue, Symptom, IssuePersonality, PersonalityIssueTreatment
from flask import Blueprint, url_for, redirect, abort, render_template, request
from flask_login import current_user, login_required, make_next_param
from cof.decorators import activate_required
from cof.models import db

ist = Blueprint('ist', __name__, url_prefix='/ist')


@ist.route('/')
@login_required
@activate_required
def index():
    '''
    Display issues and treatments, which are stored in current_user object, of the user
    '''
    return render_template('ist/index.html')


@ist.route('/issues/add', methods=['GET', 'POST'])
@login_required
@activate_required
def add_issue():
    if request.method == 'GET':
        cat = request.args.get('cat')
        categories = ['me', 'all', 'me2', 'all2']
        if cat not in categories:
            return redirect(url_for('ist.add_issue', cat='all2'))
        if len(current_user.test_results) == 0:
            issues = None
        elif cat == 'me':
            current_personality_id = current_user.test_results[-1].personality.id
            issues = db.session.query(Issue).outerjoin(IssuePersonality).filter(
                IssuePersonality.personality_id == current_personality_id).order_by(Issue.name).all()
            issues_name_list = []
            member_issues = db.session.query(MemberIssue).filter(MemberIssue.member_id == current_user.id).all()
            for issue in member_issues:
                issues_name_list.append(issue.issue.name)
            print(issues_name_list)
        else:
            issues = db.session.query(Issue).order_by(Issue.name).all()
            issues_name_list = []
            member_issues = db.session.query(MemberIssue).filter(MemberIssue.member_id == current_user.id).all()
            for issue in member_issues:
                issues_name_list.append(issue.issue.name)
            print(issues_name_list)
        latest_issues = db.session.query(MemberIssue).filter(MemberIssue.member_id==current_user.id).order_by(MemberIssue.date_take.asc())
        # Fix: Check if latest_issues is not empty before accessing [-1]
        if latest_issues.count() > 0:
            issue_id = latest_issues[-1].issue_id
        else:
            issue_id = None  # or set a default value
        return render_template('ist/add_issue.html', issues=issues, issue_id=issue_id, cat=cat, issues_name_list=issues_name_list)
    elif request.method == 'POST':
        
        issue_id = request.form.get('issue')
        
        member_issue = MemberIssue(
            member_id=current_user.id, issue_id=issue_id)
        
        db.session.add(member_issue)
        try:
            db.session.commit()
        except sqlalchemy.exc.IntegrityError:
            db.session.rollback()
            same_member_issue = db.session.query(MemberIssue).filter(MemberIssue.member_id==current_user.id, MemberIssue.issue_id==issue_id).first()
            flash(f'You had mentioned {same_member_issue.issue.name} which was already diagnosed earlier')
            return redirect(url_for('ist.add_issue', cat='all2'))
        # Increase the rate of the issue in relationship with the personality
        if len(current_user.test_results) == 0:
            return redirect(url_for('test.index'))
        current_personality_id = current_user.test_results[-1].personality_id
        issue_personality = db.session.query(IssuePersonality).filter(IssuePersonality.issue_id == issue_id, IssuePersonality.personality_id == current_personality_id).first()
        if issue_personality is None:
            # Add new row as the personality has a new issue which the user has
            issue_personality = IssuePersonality(issue_id=issue_id, personality_id=current_personality_id, rate=1)
            db.session.add(issue_personality)
        else:
            # Increase the rate if the issue personality relationship has already existed
            issue_personality.rate += 1
        db.session.commit()
        return redirect(url_for('ist.choose_symptoms', issue_id=issue_id))

@ist.route('/<issue_id>/symptoms', methods=['GET', 'POST'])
@login_required
@activate_required
def choose_symptoms(issue_id):
    if request.method == 'GET':
        symptoms = db.session.query(Symptom).outerjoin(IssueSymptom).filter(IssueSymptom.issue_id == issue_id, Symptom.is_approved == True).all()
        return render_template('ist/symptoms.html', symptoms=symptoms, issue_id=issue_id)
    elif request.method == 'POST':
        # Get the list of symptoms' id, exclude unregistered symptoms
        symptoms = request.form.getlist('symptoms')
        for symptom in symptoms:
            symp = db.session.query(IssueSymptom).filter(IssueSymptom.symptom_id == symptom, IssueSymptom.issue_id == issue_id).first()
            if symp is None:
                abort(400)
            symp.weight += 1
        db.session.commit()
        return redirect(url_for('ist.display_symptoms_ask', issue_id=issue_id))
    
@ist.route('/<issue_id>/symptoms/ask', methods=['GET'])
@login_required
@activate_required
def display_symptoms_ask(issue_id):
    issue = db.session.query(Issue).filter(Issue.id == issue_id).first()
    return render_template('ist/ask-symptoms.html', issue_id=issue_id, issue_name = issue.name)

@ist.route('/<issue_id>/symptoms/add', methods=['GET', 'POST'])
@login_required
@activate_required
def add_symptoms(issue_id):
    if request.method == 'GET':
        symptoms = db.session.query(Symptom).order_by(Symptom.name).all()
        return render_template('ist/add-symptoms.html', symptoms=symptoms, issue_id=issue_id)
    elif request.method == 'POST':
        # Get all symptoms' name, include unregistered
        symptoms = request.form.getlist('symptoms')
        print(symptoms)
        all_symptoms = db.session.query(Symptom).all()
        for symptom_name in symptoms:
            print(symptom_name)
            symp = db.session.query(Symptom).filter(db.func.lower(Symptom.name) == symptom_name.lower()).first()
            if symp is None:
                # Add the current symptom if the current symptom does not exist
                new_symp = Symptom(id='SYM-' + str(len(all_symptoms) + 1), name=symptom_name)
                new_iss_symp = IssueSymptom(issue_id=issue_id, symptom_id=new_symp.id, weight=1)
                all_symptoms.append(new_symp)
                db.session.add(new_symp)
                db.session.add(new_iss_symp)
            else:
                # Add new relationship with the current issue
                iss_symp = db.session.query(IssueSymptom).filter(IssueSymptom.issue_id == issue_id, IssueSymptom.symptom_id == symp.id).first()
                # Only add the new symptom if the symptom does not have any relationship with the current issue yet
                if iss_symp is None:
                    new_iss_symp = IssueSymptom(issue_id=issue_id, symptom_id=symp.id, weight=1)
        db.session.commit()
        return redirect(url_for('ist.display_issue_treatment', issue_id=issue_id))

@ist.route('/issues/<issue_id>')
@login_required
@activate_required
def display_issue_treatment(issue_id):
    member_issue_treatment = db.session.query(MemberIssue).filter(
        MemberIssue.member_id == current_user.id, MemberIssue.issue_id == issue_id).first()
    personality_id = current_user.test_results[-1].personality_id
    personality_issue_treatment = db.session.query(PersonalityIssueTreatment).filter(PersonalityIssueTreatment.personality_id==personality_id, PersonalityIssueTreatment.issue_id==issue_id).all()
    dict1, dict2, verified, generic = {}, {}, {}, {}
    for treatment in member_issue_treatment.issue.treatments:
        dict1[treatment.treatment.name] = treatment.treatment.detail

    for treatment in personality_issue_treatment:
        dict2[treatment.treatment.name] = [treatment.treatment.detail, treatment.score]
    if not dict2:
        for k1, v1 in dict1.items():
            generic[k1] =  v1
    else:
        for (k1, v1), (k2, v2) in zip(dict1.items(), dict2.items()):
            if k2 in dict1:
                if v2[1] > 0:
                    verified[k2] = v2[0]
                else:
                    generic[k2] = v2[0]
            else:
                generic[k1] = v1
    open_dialog = request.args.get('open_dialog')
    if member_issue_treatment is None:
        abort(404)
    feedback = request.args.get('feedback') is not None
    return render_template('ist/issue_treatment.html', issue_treatment=member_issue_treatment, feedback=feedback, personality_issue_treatment=personality_issue_treatment, dict1=dict1, dict2=dict2, zip=zip, verified=verified, generic=generic, open_dialog=open_dialog)


@ist.route('/issues/<issue_id>/solve', methods=['POST'])
@login_required
@activate_required
def solve_issue(issue_id):	
    treatment_ids = request.form.getlist('alltreatments')
    print(treatment_ids)
    member_issue = db.session.query(MemberIssue).filter(
        MemberIssue.member_id == current_user.id, MemberIssue.issue_id == issue_id).first()
    if member_issue is None or member_issue.is_solved:
        abort(400)
    member_issue.is_solved = True
    personality_id = current_user.test_results[-1].personality_id
    for treatment_id in treatment_ids:
        personality_issue_treatment = db.session.query(PersonalityIssueTreatment).filter(
            PersonalityIssueTreatment.personality_id == personality_id, PersonalityIssueTreatment.issue_id == issue_id, PersonalityIssueTreatment.treatment_id == treatment_id).first()
        
        if personality_issue_treatment is not None:
            personality_issue_treatment.score += 1
    db.session.commit()
    return redirect(url_for('ist.index'))

@ist.route('/issues/<issue_id>/unsolve', methods=['POST'])
@login_required
@activate_required
def unsolve_issue(issue_id):
    member_issue = db.session.query(MemberIssue).filter(
        MemberIssue.member_id == current_user.id, MemberIssue.issue_id == issue_id).first()
    if member_issue is None:
        abort(400)
    member_issue.is_solved = False
    db.session.commit()
    return redirect(url_for('ist.index'))

@ist.route('/issues/guess')
@login_required
@activate_required
def guess_issue():
    if len(current_user.test_results) == 0:
        redirect(url_for('ist.add_issue'))
    issues = db.session.query(Issue).all()
    issues_json = []
    for issue in issues:
        iss = {
            'id': issue.id,
            'name': issue.name,
            'symptoms': []
        }

        for symptom in issue.symptoms:
            iss.get('symptoms').append({
                'id': symptom.symptom.id,
                'name': symptom.symptom.name
            })
        issues_json.append(iss)
    return render_template('ist/guess_issue.html', issues=json.dumps(issues_json))
