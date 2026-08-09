from calendar import day_name
from email.headerregistry import Address
from datetime import date , datetime
from operator import or_ , and_, truediv
import os
import json
from sre_constants import SUCCESS
from traceback import print_tb
from cof.mail_management import send_mail
from cof.utils.email_templates import (
    compatibility_invite_email,
    compatibility_accepted_email,
    team_admin_assigned_email,
    quiz_reminder_email,
    team_join_submitted_email,
    team_join_admin_review_email,
    team_member_removal_email,
    poll_winner_email,
)
from itsdangerous import URLSafeSerializer as Serializer
from flask.globals import current_app
import uuid
from flask.helpers import flash, url_for
from flask.json import jsonify
import sqlalchemy
from werkzeug.exceptions import abort
from cof.models.model import *
from flask import Blueprint, request, redirect, render_template
# from flask_login import login_required,current_user
from .auth import login_required
from sqlalchemy.exc import IntegrityError
from cof.decorators import admin_required
from cof.models import db
from cof.models.model import Advisor, Gender, MemberRole, Employee, CompanyPosition, CompanyCustomer , Member , company_join_approval , ScholarPoll , PersonalityTestResult , email_send_to
import geocoder
from werkzeug.security import generate_password_hash

admin_api = Blueprint('api/admin', __name__, url_prefix='/api/admin')

root_dir = os.path.dirname(os.path.dirname(__file__))
static_dir = os.path.join(root_dir, 'static')
AVATAR_UPLOAD_FOLDER = os.path.join(static_dir, 'img_avatars')
GOOD_LINK_UPLOAD_FOLDER = os.path.join(static_dir, 'img_good_link')
POLL_UPLOAD_FOLDER = os.path.join(static_dir, 'poll_images')
ALLOWED_EXTENSIONS = {'png', 'jpg', 'jpeg', 'gif'}


def allowed_file(filename):
    return '.' in filename and filename.rsplit('.', 1)[1].lower() in ALLOWED_EXTENSIONS


@admin_api.route('/users', methods=['GET', 'POST'])
@login_required
@admin_required
def users():
    if request.method == 'GET':
        search = request.args.get('search', '').lower()
        role = request.args.get('role', 'any').lower()
        date = request.args.get('date', '')

        role_map = {
            "customer": "customer",
            "teamadmin": "company",
            "advisor": "advisor"
        }

        users_query = db.session.query(Member)

        if search:
            users_query = users_query.filter(
                (Member.name.ilike(f"%{search}%")) | (Member.avatar_name.ilike(f"%{search}%"))
            )

        if role != "any":
            users_query = users_query.filter(Member.role.name == role_map.get(role, ""))

        if date:
            try:
                filter_date = datetime.fromisoformat(date).date()
                users_query = users_query.filter(Member.created_at >= filter_date)
            except ValueError:
                return jsonify({"error": "Invalid date format. Use YYYY-MM-DD."}), 400

        users = users_query.all()
        user_list = [{
            "id": user.id,
            "name": user.name,
            "role": user.role.name,
            "created_at": user.created_at
        } for user in users]

        return jsonify(user_list), 200

    elif request.method == 'POST':
        data = request.json

        required_fields = ["email", "password", "name", "date_of_birth", "role"]
        if not all(field in data for field in required_fields):
            return jsonify({"error": "Missing required fields."}), 400

        try:
            email = data['email']
            password = data['password']
            hashed_password = generate_password_hash(str(password))
            name = data['name']
            date_of_birth = data['date_of_birth']
            role_name = data['role']

            gender = Gender.get_gender_by_name(data.get('gender'))
            if gender is None:
                return jsonify({"error": "Invalid gender."}), 400

            role = MemberRole.get_role_by_name(role_name)
            if role is None:
                return jsonify({"error": "Invalid role."}), 400

            address = data.get('address', "")
            phone = data.get('phone', "")
            avatar_image = None

            if role is MemberRole.advisor:
                avatar_image = data.get('avatar_image')
                if not avatar_image:
                    return jsonify({"error": "Avatar image is required for advisors."}), 400

                advisor_position = data.get('advisor_position', "")
                description = data.get('description', "")
                tenure_till = data.get('tenure_till', None)
                linkedin_link = data.get('linkedin_link', "")
                facebook_link = data.get('facebook_link', "")
                twitter_link = data.get('twitter_link', "")
                show_contact = data.get('show_contact', False)

                mem_new = Member(email=email, password=hashed_password, name=name, gender=gender, date_of_birth=date_of_birth,
                                 avatar_name=name, avatar_image=avatar_image, active_status=ActiveStatus.ACTIVATED,
                                 role=MemberRole.advisor)
                db.session.add(mem_new)
                db.session.commit()

                emp_new = Employee(id=mem_new.id, address=address, phone=phone)
                db.session.add(emp_new)

                advisor_new = Advisor(id=mem_new.id, address=address, phone=phone, advisor_position=advisor_position,
                                      description=description, linkedin_link=linkedin_link, facebook_link=facebook_link,
                                      twitter_link=twitter_link, show_contact=show_contact, tenure_till=tenure_till)
                db.session.add(advisor_new)

            elif role is MemberRole.admin:
                mem_new = Member(email=email, password=hashed_password, name=name, gender=gender, date_of_birth=date_of_birth,
                                 avatar_name=name, avatar_image=avatar_image, active_status=ActiveStatus.ACTIVATED,
                                 role=MemberRole.admin)
                db.session.add(mem_new)
                db.session.commit()

                emp_new = Employee(id=mem_new.id, address=address, phone=phone)
                db.session.add(emp_new)

                admin_new = Admin(id=mem_new.id)
                db.session.add(admin_new)

            elif role is MemberRole.company:
                new_user = Customer(email=email, password=hashed_password, name=name, date_of_birth=date_of_birth,
                                    avatar_name=name, avatar_image=avatar_image, gender=gender,
                                    role=MemberRole.company)
                db.session.add(new_user)
                db.session.commit()

                company_id = data.get('company')
                if not company_id:
                    return jsonify({"error": "Company ID is required for company users."}), 400

                corporate_admin = CompanyCustomer(id=new_user.id, position=CompanyPosition.admin, company_id=company_id)
                db.session.add(corporate_admin)

            db.session.commit()
            return jsonify({"message": "User created successfully."}), 201

        except IntegrityError:
            db.session.rollback()
            return jsonify({"error": "Email already exists."}), 400

        except Exception as e:
            db.session.rollback()
            return jsonify({"error": "Failed to create user."}), 500



@admin_api.route('/votes/<int:poll_id>')
@login_required
@admin_required
def votes(poll_id):
    winner = db.session.query(Winner).filter(Winner.scholarpoll_id == poll_id).all()
    
    if winner:
        flash("Winner has been declared already")
        return redirect(url_for('admin.winners'))

    votes = db.session.query(ScholarVote).filter(ScholarVote.scholarpoll_id == poll_id).all()
    member = db.session.query(Member).all()

    return render_template('admin/votes.html',votes=votes,member=member,scholarpoll_id = poll_id)


@admin_api.route('/adminpolls')
@login_required
@admin_required
def adminpolls():
    scholarpolls = db.session.query(ScholarPoll).filter(ScholarPoll.member_id == current_user.id).order_by(ScholarPoll.id).all()
    # print(scholarpolls)
    return render_template('admin/adminpoll.html',polls= scholarpolls)



@admin_api.route('/confirmwin/<email>/<int:member_id>/<int:scholarpoll_id>', methods=['GET', 'POST'])
@login_required
@admin_required
def confirm_win(email,member_id,scholarpoll_id):
    email = str(email)
    return render_template('admin/confirm-win.html',email=email,member_id = member_id,scholarpoll_id= scholarpoll_id)



@admin_api.route('/win_mail/<int:member_id>/<int:scholarpoll_id>', methods=['GET','POST'])
@login_required
@admin_required
def win_mail(member_id,scholarpoll_id):
    
    if request.method == 'POST':
        user = db.session.query(Member).filter(Member.id == member_id).first()
        winner = Winner(member_id = member_id, scholarpoll_id = scholarpoll_id )
        poll = db.session.query(ScholarPoll).filter(ScholarPoll.id == scholarpoll_id).first()

        email = request.form.get('email')
        s = Serializer(current_app.secret_key)
        token = s.dumps({"email": email})
        winners_url = url_for('home.winners_display', scholarpoll_id=scholarpoll_id, _external=True)
        mail_body, mail_html = poll_winner_email(user.name, poll.title, poll.reward, winners_url)
        send_mail(subject='Changing Our Futures - MakeChoice.org', mail_body=mail_body, mail_html=mail_html, sender='admin@makechoice.org', recipients=[email], cc=['prmail2100@gmail.com'])
        db.session.add(winner)
        db.session.commit()
        try:
            db.session.add(winner)
            db.session.commit()
            flash('Mail has been sent successfully', 'success')
            flash('Winner has been added succesfully', 'success')

        except:
            flash('Mail has not been sent successfully', 'success')

        return redirect(url_for('admin.winners'))

@admin_api.route('/winners', methods=['GET','POST'])
@login_required
@admin_required
def winners():
    l=[]
    winners = db.session.query(Winner).all()
    for i in winners:
        
        l.append({'date':str(i.date_take.date()),'name':str(i.member.name),'poll':str(i.scholarpoll.title)})
        


    return render_template('admin/winners.html',winners=winners,l=l)         


@admin_api.route('/users/<user_id>/delete')
@login_required
@admin_required
def delete_user(user_id):
    # print(user_id)
    user = db.session.query(Member).filter(Member.id == user_id).first()
    # print(user)

    if user is None:
        abort(400)
    if user.role == MemberRole.advisor : 
        userA = db.session.query(Advisor).filter(Advisor.id == user_id).first()
        db.session.delete(userA)
        db.session.commit()
        if os.path.exists(os.path.join(AVATAR_UPLOAD_FOLDER, user.avatar_image)):
            os.remove(os.path.join(AVATAR_UPLOAD_FOLDER, user.avatar_image))
        userE = db.session.query(Employee).filter(Employee.id == user_id).first()
        db.session.delete(userE)
        db.session.commit()
    elif user.role == MemberRole.admin: 
        userA = db.session.query(Admin).filter(Admin.id == user_id).first()
        db.session.delete(userA)
        db.session.commit()
        userE = db.session.query(Employee).filter(Employee.id == user_id).first()
        db.session.delete(userE)
        db.session.commit()
    elif user.role == MemberRole.company: 
        userC = db.session.query(CompanyCustomer).filter(CompanyCustomer.id == user_id).first()
        db.session.delete(userC)
        db.session.commit()
        
    db.session.delete(user)
    db.session.commit()
    return redirect(url_for('admin.users'))


@admin_api.route('/goodlinks', methods=['GET', 'POST'])
@login_required
@admin_required
def good_links():
    if request.method == 'GET':
        links = db.session.query(GoodLink).order_by(GoodLink.id).all()
        return render_template('admin/good-links.html', links=links)
    elif request.method == 'POST':
        url = request.form.get('url')
        caption = request.form.get('caption')
        if not url or not caption:
            abort(400)
        if 'thumbnail' not in request.files:
            abort(400)
        thumbnail = request.files.get('thumbnail')
        if thumbnail.filename == '':
            abort(400)
        if thumbnail and not allowed_file(thumbnail.filename):
            abort(400)
        filename = uuid.uuid4().hex + '.' + \
            thumbnail.filename.rsplit('.')[-1].lower()
        thumbnail.save(os.path.join(GOOD_LINK_UPLOAD_FOLDER, filename))
        good_link = GoodLink(url=url, caption=caption, thumbnail=filename)
        db.session.add(good_link)
        db.session.commit()
        return redirect(url_for('admin.good_links'))


@admin_api.route('/goodlinks/<good_link_id>/edit', methods=['POST'])
@login_required
@admin_required
def edit_good_link(good_link_id):
    link = db.session.query(GoodLink).filter(
        GoodLink.id == good_link_id).first()
    if link is None:
        abort(400)
    else:
        link.url = request.form.get('url')
        link.caption = request.form.get('caption')
        if 'thumbnail' in request.files:
            thumbnail = request.files.get('thumbnail')
            if thumbnail.filename != '' and thumbnail and allowed_file(thumbnail.filename):
                old_filename = link.thumbnail
                filename = uuid.uuid4().hex + '.' + \
                    thumbnail.filename.rsplit('.')[-1].lower()
                thumbnail.save(os.path.join(GOOD_LINK_UPLOAD_FOLDER, filename))
                link.thumbnail = filename
                os.remove(os.path.join(GOOD_LINK_UPLOAD_FOLDER, old_filename))
        db.session.commit()
        return redirect(url_for('admin.good_links'))


@admin_api.route('/goodlinks/<good_link_id>/delete')
@login_required
@admin_required
def delete_good_link(good_link_id):
    link = db.session.query(GoodLink).filter(
        GoodLink.id == good_link_id).first()
    if link is None:
        abort(400)
    else:
        if (os.path.exists(os.path.join(GOOD_LINK_UPLOAD_FOLDER, link.thumbnail))):
            os.remove(os.path.join(GOOD_LINK_UPLOAD_FOLDER, link.thumbnail))
        db.session.delete(link)
        db.session.commit()
        return redirect(url_for('admin.good_links'))


@admin_api.route('/polls')
@login_required
@admin_required
def polls():
    polls = db.session.query(Poll).order_by(Poll.id).all()
    scholarpolls = db.session.query(ScholarPoll).order_by(ScholarPoll.id).all()
    return render_template('admin/polls.html', polls=polls,scholarpolls= scholarpolls)


@admin_api.route('/polls/<poll_id>/delete')
@login_required
@admin_required
def delete_poll(poll_id):
    poll = db.session.query(Poll).filter(Poll.id == poll_id).first()
    if poll is None:
        abort(400)
    else:
        if os.path.exists(os.path.join(POLL_UPLOAD_FOLDER, poll.image)):
            os.remove(os.path.join(POLL_UPLOAD_FOLDER, poll.image))
        db.session.delete(poll)
        db.session.commit()
        return redirect(url_for('admin.polls'))


@admin_api.route('/scholarpolls/<scholarpoll_id>/delete')
@login_required
@admin_required
def delete_scholarpoll(scholarpoll_id):
    poll = db.session.query(ScholarPoll).filter(ScholarPoll.id == scholarpoll_id).first()
    if poll is None:
        abort(400)
    else:
        if os.path.exists(os.path.join(POLL_UPLOAD_FOLDER, poll.image)):
            os.remove(os.path.join(POLL_UPLOAD_FOLDER, poll.image))
        db.session.delete(poll)
        db.session.commit()
        return redirect(url_for('admin.adminpolls'))


@admin_api.route('/posts')
@login_required
@admin_required
def posts():
    posts = db.session.query(ForumPost).all()
    return render_template('admin/posts.html', posts=posts)


@admin_api.route('/posts/<post_id>/delete')
@login_required
@admin_required
def delete_post(post_id):
    post = db.session.query(ForumPost).filter(ForumPost.id == post_id).first()
    if post is None:
        abort(400)
    else:
        db.session.delete(post)
        db.session.commit()
        return redirect(url_for('admin.posts'))


@admin_api.route('/answers/<answer_id>/delete')
@login_required
@admin_required
def delete_answer(answer_id):
    answer = db.session.query(Answer).filter(Answer.id == answer_id).first()
    if answer is None:
        abort(400)
    else:
        db.session.delete(answer)
        db.session.commit()
        return redirect(url_for('admin.posts'))


@admin_api.route('/tests')
@login_required
@admin_required
def test_results():
    tests = db.session.query(PersonalityTestResult).order_by(
        PersonalityTestResult.id.desc()).all()
    return render_template('admin/tests.html', tests=tests)


@admin_api.route('/tests/<test_id>/delete')
@login_required
@admin_required
def delete_test_result(test_id):
    test = db.session.query(PersonalityTestResult).filter(
        PersonalityTestResult.id == test_id).first()
    if test is None:
        abort(400)
    else:
        db.session.delete(test)
        db.session.commit()
        return redirect(url_for('admin.test_results'))


@admin_api.route('/testimonials')
@login_required
@admin_required
def testimonials():
    testis = db.session.query(Testimony).order_by(
        Testimony.created_at.desc()).all()
    return render_template('admin/testimonials.html', testimonials=testis)


@admin_api.route('/testimonials/<testi_id>/update', methods=['POST'])
@login_required
@admin_required
def update_testimonials(testi_id):
    testi = db.session.query(Testimony).filter(
        Testimony.id == testi_id).first()
    if not testi:
        abort(400)
    testi.is_shown = not testi.is_shown
    db.session.commit()
    return redirect(url_for('admin.testimonials'))


@admin_api.route('/testimonials/<testi_id>/delete')
@login_required
@admin_required
def delete_testimony(testi_id):
    testi = db.session.query(Testimony).filter(
        Testimony.id == testi_id).first()
    if testi is None:
        abort(400)
    else:
        db.session.delete(testi)
        db.session.commit()
        return redirect(url_for('admin.testimonials'))


@admin_api.route('/ist', methods=['GET', 'POST'])
@login_required
@admin_required
def ist():
    if request.method == 'GET':
        issues = db.session.query(Issue).order_by(Issue.id).all()
        symptoms = db.session.query(Symptom).order_by(Symptom.id).all()
        treatments = db.session.query(Treatment).order_by(Treatment.id).all()
        return render_template('admin/ist.html', issues=issues, symptoms=symptoms, treatments=treatments)
    elif request.method == 'POST':
        category = request.form.get('category')
        id = request.form.get('id')
        name = request.form.get('name')
        if category == 'issue':
            issue = Issue(id=id, name=name)
            db.session.add(issue)
        elif category == 'symptom':
            symptom = Symptom(id=id, name=name)
            db.session.add(symptom)
        elif category == 'treatment':
            detail = request.form.get('detail')
            treatment = Treatment(id=id, name=name, detail=detail)
            db.session.add(treatment)
        try:
            db.session.commit()
        except Exception as e:
            db.session.rollback()
            # print(str(e))
            flash(category + ' has already existed', 'danger')
        return redirect(url_for('admin.ist'))


@admin_api.route('/ist/<category>/<id>/edit', methods=['GET', 'POST'])
@login_required
@admin_required
def edit_ist(category, id):
    if request.method == 'GET':
        data = None
        if category == 'issue':
            data = db.session.query(Issue).filter(Issue.id == id).first()
        elif category == 'symptom':
            data = db.session.query(Symptom).filter(Symptom.id == id).first()
        elif category == 'treatment':
            data = db.session.query(Treatment).filter(
                Treatment.id == id).first()
        if data is None:
            abort(404)
        personalities = db.session.query(
            Personality).order_by(Personality.id).all()
        issues = db.session.query(Issue).order_by(Issue.id).all()
        symptoms = db.session.query(Symptom).order_by(Symptom.id).all()
        treatments = db.session.query(Treatment).order_by(Treatment.id).all()
        return render_template('admin/ist-edit.html', personalities=personalities, issues=issues, symptoms=symptoms, treatments=treatments, data=data, category=category)
    elif request.method == 'POST':
        if category == 'issue':
            issue = db.session.query(Issue).filter(Issue.id == id).first()
            if issue is None:
                abort(400)
            issue.name = request.form.get('name')
            issue.personalities = []
            issue.symptoms = []
            issue.treatments = []
            db.session.commit()
            personalities = request.form.getlist('personalities')
            symptoms = request.form.getlist('symptoms')
            treatments = request.form.getlist('treatments')
            for personality in personalities:
                pers = db.session.query(Personality).filter(
                    Personality.id == personality).first()
                if pers is not None:
                    pers_iss = IssuePersonality(
                        issue_id=issue.id, personality_id=pers.id)
                    issue.personalities.append(pers_iss)
            for symptom in symptoms:
                symp = db.session.query(Symptom).filter(
                    Symptom.id == symptom).first()
                if symp is not None:
                    symp_iss = IssueSymptom(
                        issue_id=issue.id, symptom_id=symp.id)
                    issue.symptoms.append(symp_iss)
            for treatment in treatments:
                treat = db.session.query(Treatment).filter(
                    Treatment.id == treatment).first()
                if treat is not None:
                    treat_iss = IssueTreatment(
                        issue_id=issue.id, treatment_id=treat.id)
                    issue.treatments.append(treat_iss)
        elif category == 'symptom':
            symptom = db.session.query(Symptom).filter(
                Symptom.id == id).first()
            if symptom is None:
                abort(400)
            symptom.issues = []
            issues = request.form.getlist('issues')
            db.session.commit()
            for issue in issues:
                iss = db.session.query(Issue).filter(Issue.id == issue).first()
                if iss is not None:
                    iss_symp = IssueSymptom(
                        issue_id=iss.id, symptom_id=symptom.id)
                    symptom.issues.append(iss_symp)
            symptom.name = request.form.get('name')
        elif category == 'treatment':
            treatment = db.session.query(Treatment).filter(
                Treatment.id == id).first()
            if treatment is None:
                abort(400)
            treatment.name = request.form.get('name')
            treatment.detail = request.form.get('detail')
            treatment.issues = []
            issues = request.form.getlist('issues')
            db.session.commit()
            for issue in issues:
                iss = db.session.query(Issue).filter(Issue.id == issue).first()
                if iss is not None:
                    iss_treat = IssueTreatment(
                        issue_id=iss.id, treatment_id=treatment.id)
                    treatment.issues.append(iss_treat)
        db.session.commit()
        return redirect(url_for('admin.ist'))


@admin_api.route('/ist/<category>/<id>/delete')
@login_required
@admin_required
def delete_ist(category, id):
    data = None
    if category == 'issue':
        data = db.session.query(Issue).filter(Issue.id == id).first()
    elif category == 'symptom':
        data = db.session.query(Symptom).filter(Symptom.id == id).first()
    elif category == 'treatment':
        data = db.session.query(Treatment).filter(Treatment.id == id).first()
    if data is None:
        abort(400)
    else:
        db.session.delete(data)
        db.session.commit()
        return redirect(url_for('admin.ist'))

@admin_api.route('/symptoms/approve', methods=['POST'])
@login_required
@admin_required
def approve_symptom():
    data = request.get_json()
    symptom_id = data.get('symptom')
    symptom = db.session.query(Symptom).filter(Symptom.id == symptom_id).first()
    if symptom is None:
        abort(400)
    # Approve the symptom
    symptom.is_approved = not symptom.is_approved
    db.session.commit()
    return jsonify(symptom.is_approved)



############################################
# FOR USER EDIT

from flask import jsonify, abort

@admin_api.route('/users/<int:user_id>/editTeam', methods=['GET', 'POST'])
@login_required
def join_team(current_user, user_id):
    # Ensure only the user themselves or an admin can access this endpoint
    if current_user.id != user_id and current_user.role.name != 'admin':
        return jsonify({'error': 'Forbidden'}), 403

    user = db.session.query(Member).filter_by(id=user_id).first()
    if not user:
        return jsonify({'error': 'User not found'}), 404

    if request.method == 'GET':
        companies = db.session.query(Company).all()
        companies_data = [{'id': company.id, 'name': company.name} for company in companies]
        return jsonify({
            'user_id': user_id,
            'user_name': user.name,
            'companies': companies_data
        }), 200

    elif request.method == 'POST':
        company_id = request.json.get('team_id')
        if not company_id:
            return jsonify({'error': 'Company ID is required'}), 400

        company = db.session.query(Company).filter_by(id=company_id).first()
        if not company:
            return jsonify({'error': 'Company not found'}), 404

        # Default data
        address = "NA"
        phone = "NA"

        if current_user.role == MemberRole.admin:
            # Check if the user is already part of the company
            company_customer = db.session.query(CompanyCustomer).filter_by(id=user_id).first()
            if not company_customer:
                # Create new employee and link to the company
                new_employee = Employee(id=user_id, address=address, phone=phone)
                new_company_customer = CompanyCustomer(
                    id=user_id, company_id=company_id, position=CompanyPosition.employee
                )
                user.role = MemberRole.company
                db.session.add(new_employee)
                db.session.add(new_company_customer)
                # Add approval for joining
                approval = db.session.query(company_join_approval).filter(
                    company_join_approval.member_id == user_id,
                    company_join_approval.company_id == company_id,
                    company_join_approval.approval_status == 0
                ).first()

                if not approval:
                    approval = company_join_approval(
                        member_id=user_id,
                        company_id=company_id,
                        approval_status=0,
                        approved_by=-1
                    )
                    db.session.add(approval)

                approval.approval_status = 1
                approval.approved_on = datetime.now()
                approval.approved_by = current_user.id
                db.session.commit()

                return jsonify({
                    'message': f"{user.name} has been added to {company.name}.",
                    'status': 'success'
                }), 200

        # Handle non-admin user requests
        approval_request = company_join_approval(
            member_id=user_id,
            company_id=company_id,
            approval_status=0,
            approved_by=-1
        )
        db.session.add(approval_request)
        db.session.flush()

        # Notify the user
        mail_body, mail_html = team_join_submitted_email(user.name, company.name)
        send_mail(
            mail_body=mail_body,
            subject='Team Join Request',
            sender='admin@makechoice.org',
            recipients=[user.email],
            mail_html=mail_html
        )

        # Notify team admins
        team_admins = db.session.query(CompanyCustomer).filter(
            CompanyCustomer.company_id == company_id,
            CompanyCustomer.position == CompanyPosition.admin
        ).all()

        for admin in team_admins:
            admin_user = db.session.query(Member).filter_by(id=admin.id).first()
            if admin_user and admin_user.can_send_email:
                admin_mail_body, admin_mail_html = team_join_admin_review_email(
                    admin_user.name, user.name, company.name
                )
                send_mail(
                    mail_body=admin_mail_body,
                    subject='Team Join Request - Admin Notification',
                    sender='admin@makechoice.org',
                    recipients=[admin_user.email],
                    mail_html=admin_mail_html
                )

        # Log email sent
        email_log = email_send_to(
            member_id=user_id,
            sent_for="request_to_join_team",
            send_on=datetime.now()
        )
        db.session.add(email_log)
        db.session.commit()

        return jsonify({
            'message': f"Request to join {company.name} has been sent.",
            'status': 'success'
        }), 200
         
     
@admin_api.route('/users/<int:user_id>/leaveTeam', methods=['GET'])
@login_required
def leave_team(current_user, user_id):
    company_customer = db.session.query(CompanyCustomer).filter_by(id=user_id).first()
    member = db.session.query(Member).filter_by(id=user_id).first()
    current_company = db.session.query(CompanyCustomer).filter_by(id=current_user.id).first()

    if not member:
        return jsonify({'error': 'User not found'}), 404

    # Determine permissions
    is_allowed = False
    if current_user.role.name == 'admin':
        is_allowed = True
    if current_company and current_company.company_id == (company_customer.company_id if company_customer else None):
        if current_company.position == CompanyPosition.admin:
            is_allowed = True
    if current_user.id == user_id:
        is_allowed = True

    if not is_allowed:
        return jsonify({'error': 'Forbidden'}), 403

    response_message = []
    if company_customer:
        # Remove from team
        company_name = db.session.query(Company).filter_by(id=company_customer.company_id).first()
        db.session.delete(company_customer)
        db.session.commit()
        if company_name:
            response_message.append(f"Removed from team: {company_name.name}")

    if member.role == MemberRole.advisor:
        # Remove advisor role
        advisor = db.session.query(Advisor).filter(Advisor.id == user_id).first()
        if advisor:
            db.session.delete(advisor)
            db.session.commit()
        if os.path.exists(os.path.join(AVATAR_UPLOAD_FOLDER, member.avatar_image)):
            os.remove(os.path.join(AVATAR_UPLOAD_FOLDER, member.avatar_image))
        member.avatar_image = 'avatars (0).png'
        response_message.append("Removed from advisor position")

    # Remove employee role
    employee = db.session.query(Employee).filter(Employee.id == user_id).first()
    if employee:
        db.session.delete(employee)
        db.session.commit()

    # Update role to customer
    member.role = MemberRole.customer
    db.session.commit()
    response_message.append("Role updated to customer")

    # Send notification email
    if response_message:
        team_label = ", ".join(response_message)
        mail_body, mail_html = team_member_removal_email(member.name, team_label)
        send_mail(
            subject='Changing Our Futures - Account UPDATE',
            sender='admin@makechoice.org',
            recipients=[member.email],
            cc=[],
            mail_body=mail_body,
            mail_html=mail_html
        )

    # Remove any pending join requests
    join_request = db.session.query(company_join_approval).filter_by(member_id=user_id).first()
    if join_request:
        db.session.delete(join_request)
        db.session.commit()

    return jsonify({
        'message': 'User successfully removed from team and roles updated.',
        'details': response_message
    }), 200


############################################



@admin_api.route('/users/<user_id>/ ', methods=['GET'])
@login_required
@admin_required
def role_select(user_id):
    user = db.session.query(Member).filter_by(id=user_id).first()
    company_customer = db.session.query(CompanyCustomer).filter_by(id=user_id).first()
    customer_role = MemberRole.customer
    # if company_customer:
    #     company = db.session.query(Company).filter_by(id=company_customer.company_id).first()
    #     return render_template('admin/roleselect.html', user_id=user_id, user=user, company_name=company.name, current_user=current_user, admin_role=admin_role)
    return render_template('admin/roleselect.html', user_id=user_id, user=user, current_user=current_user, customer_role=customer_role)

@admin_api.route('/users/<user_id>/rolechange', methods=['POST'])
@login_required
@admin_required
def role_change(user_id):
    user = db.session.query(Member).filter_by(id=user_id).first()
    if request.form.get('role') == 'advisor':
        
        admin_role = MemberRole.admin
        mem = db.session.query(Member).filter_by(id=user_id).first()
        if(mem.role == MemberRole.company) :
            flash(f"{user.name} currently assigned to a team. Leave the team first" , "danger") 
             
            return redirect(url_for('profile.edit_profile', user_id=user_id))
        
        return render_template('admin/rolechange_advisor.html', user_id=user_id, user=user, current_user=current_user, admin_role=admin_role)
    else:
        company_customer = db.session.query(CompanyCustomer).filter_by(id=user_id).first()
        if(company_customer == None) :
            flash(f"{user.name} not in any team. Select team first" , "danger")
            return redirect(url_for('admin.join_team', user_id=user_id))
        admin_role = MemberRole.admin
        company = db.session.query(Company).all()   #company_name=company.name,
        return render_template('admin/rolechange_company_admin.html', user_id=user_id, user=user, companies=company ,  current_user=current_user, admin_role=admin_role)
         



@admin_api.route('/users/<user_id>/rolechange_company_admin', methods=['POST'])
@login_required
@admin_required
def role_change_company_admin(user_id):
    
    company_customer = db.session.query(CompanyCustomer).filter_by(id=user_id).first()
    company_customer.position = CompanyPosition.admin
    company_customer.company_id = int(request.form.get('team'))
    db.session.commit()
    mem = db.session.query(Member).filter_by(id=user_id).first()
    company = db.session.query(Company).filter_by(id=company_customer.company_id).first()
    
    flash(f"{mem.name} assigned as team admin for {company.name}" , "success")
    mail_body, mail_html = team_admin_assigned_email(mem.name, company.name)
    send_mail(subject='Changing Our Futures - Account UPDATE',
              sender='admin@makechoice.org', recipients=[mem.email], cc=[''], mail_body=mail_body,
              mail_html=mail_html)

    return redirect(url_for('profile.display_profile', user_id=user_id))
    



@admin_api.route('/users/<user_id>/rolechange_advisor', methods=['POST'])
@login_required
@admin_required
def role_change_advisor(user_id):
    advisor_position = request.form.get('advisor_position')
    # print(advisor_position)
    description = request.form.get('description')
    
    tenure_till = request.form.get('tenure_till') if request.form.get('tenure_till') != '' else None
    
    linkedin_link = request.form.get('linkedin_link')
    
    facebook_link = request.form.get('facebook_link')
    
    twitter_link = request.form.get('twitter_link')
    
    show_contact = True if request.form.get('show_contact') else False
    address = request.form.get('address')
    phone = request.form.get('phone')
    
    new_employee = Employee(id=user_id, address=address, phone=phone)
    db.session.add(new_employee)
    db.session.flush()
    new_advisor = Advisor(id=user_id, advisor_position=advisor_position, description=description, tenure_till=tenure_till, linkedin_link=linkedin_link, facebook_link=facebook_link, twitter_link=twitter_link, show_contact=show_contact, address=address, phone=phone)
    db.session.add(new_advisor)
    db.session.flush()
    member = db.session.query(Member).filter_by(id=user_id).first()
    member.role = MemberRole.advisor
    # print(member.role)
    # try:
    db.session.commit()
    return redirect(url_for('admin.users'))
    # except sqlalchemy.exc.IntegrityError:
    #     db.session.rollback()
    #     flash('This advisor already exists', 'danger')
    #     return redirect(url_for('admin.users'))


@admin_api.route('/toggle/<int:poll_type>/<int:poll_id>/ ', methods=['GET'])
@login_required
@admin_required
def toggle(poll_type , poll_id  ): 
    
    # poll_type == 1 ? polls : scholarship_polls
    poll_type = int(poll_type) ; 
    if(poll_type) :  poll = db.session.query(Poll).filter_by(id=poll_id).first()
    else :  poll = db.session.query(ScholarPoll).filter_by(id=poll_id).first()

    if(poll == None) : return jsonify({"code" : 404 ,   "status":"No such poll"})



    poll.is_live =  not poll.is_live
    db.session.commit()

    return jsonify({"code" : 200 ,   "status":"Success"})


@admin_api.route('/reminderEmails/', methods=['GET'])
@login_required
@admin_required
def reminderEmails( ): 
    
    polls = db.session.query(PersonalityTestResult).order_by(PersonalityTestResult.member_id.asc()).all()
    for i in range(len(polls)): 
        if((i== 0 or polls[i].member_id != polls[i-1].member_id)  and  check_member_availability(polls[i].member_id)) :  
            user = db.session.query(Member).filter_by(id=polls[i].member_id).first()
            mail_body, mail_html = quiz_reminder_email(user.name)
            send_mail(subject='Changing Our Futures - Quiz UPDATE',
                      sender='admin@makechoice.org', recipients=[user.email], cc=[''], mail_body=mail_body,
                      mail_html=mail_html) 
  
         
    return  redirect(url_for('admin.users'))



def check_member_availability(id):
    
    test_results = db.session.query(PersonalityTestResult).filter(PersonalityTestResult.member_id == id).order_by(PersonalityTestResult.date_test_taken.asc()).all()
    
    if len(test_results) > 0:
        latest_test = test_results[-1]
        delta_time = datetime.now().date() - latest_test.date_test_taken.date()
        
        lastSend = db.session.query(email_send_to).filter_by(member_id = id , sent_for="remider_for_quiz").first()
        if lastSend is not None : delta_time2 = datetime.now().date() - lastSend.send_on.date()
        

        if int(delta_time.days) >= 30 : 
            if(lastSend is None) : 
                newE = email_send_to(member_id = latest_test.member_id , sent_for = "remider_for_quiz" )
                db.session.add(newE)
                db.session.commit()
                return True
            
            if int(delta_time2.days) >= 30 : 
                lastSend.send_on = datetime.now()
                db.session.commit()
                return True
            return False
        else : return False
    return True 
   
   