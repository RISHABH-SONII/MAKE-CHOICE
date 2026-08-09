from calendar import day_name
from email.headerregistry import Address
from datetime import date , datetime
from operator import or_ , and_, truediv
import os
import json
from sre_constants import SUCCESS
from traceback import print_tb
from cof.avatar_util import (
    coalesce_avatar_name_for_storage,
    normalize_avatar_filename,
    public_member_display_name,
)
from cof.mail_management import send_mail
from cof.utils.email_templates import (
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
from sqlalchemy.orm import joinedload
from sqlalchemy.exc import IntegrityError, SQLAlchemyError
from werkzeug.exceptions import abort
from werkzeug.utils import secure_filename
from cof.models.model import *
from flask import Blueprint, request, redirect, render_template
from flask_login import login_required,current_user
from cof.decorators import admin_required
from cof.models import db
from cof.models.model import Advisor, Gender, MemberRole, Employee, CompanyPosition, CompanyCustomer , Member , company_join_approval , ScholarPoll , PersonalityTestResult , email_send_to
import geocoder

admin = Blueprint('admin', __name__, url_prefix='/admin')


@admin.after_request
def _admin_no_cache(response):
    """Keep admin HTML fresh when templates change (browser/proxy caching)."""
    response.headers['Cache-Control'] = 'private, no-store, no-cache, must-revalidate'
    response.headers['Pragma'] = 'no-cache'
    return response


root_dir = os.path.dirname(os.path.dirname(__file__))
static_dir = os.path.join(root_dir, 'static')
AVATAR_UPLOAD_FOLDER = os.path.join(static_dir, 'img_avatars')
GOOD_LINK_UPLOAD_FOLDER = os.path.join(static_dir, 'img_good_link')
POLL_UPLOAD_FOLDER = os.path.join(static_dir, 'poll_images')
# Avatar and other uploads (board photos, good links, etc.)
ALLOWED_EXTENSIONS = {'png', 'jpg', 'jpeg', 'gif', 'webp', 'jfif', 'bmp', 'heic', 'heif'}


def allowed_file(filename):
    if not filename or '.' not in filename:
        return False
    ext = filename.rsplit('.', 1)[-1].lower()
    return ext in ALLOWED_EXTENSIONS


def _avatar_upload_extension(filename):
    """Return lowercase extension for a stored avatar, or None if invalid."""
    if not filename or '.' not in filename:
        return None
    raw_base = (filename or '').replace('\\', '/').rsplit('/', 1)[-1]
    exts = []
    fn = secure_filename(filename) or ''
    if '.' in fn:
        exts.append(fn.rsplit('.', 1)[-1].lower())
    if '.' in raw_base:
        exts.append(raw_base.rsplit('.', 1)[-1].lower())
    for ext in exts:
        if ext in ALLOWED_EXTENSIONS:
            return ext
    return None


def _parse_optional_date(date_value):
    date_value = (date_value or '').strip()
    if not date_value:
        return None
    try:
        return datetime.strptime(date_value, '%Y-%m-%d')
    except ValueError:
        abort(400)


def _remove_uploaded_avatar(filename):
    filename = normalize_avatar_filename(filename)
    if not filename or filename.startswith('avatars-'):
        return
    path = os.path.join(AVATAR_UPLOAD_FOLDER, filename)
    if os.path.exists(path):
        os.remove(path)


@admin.route('/', methods=['GET'])
@login_required
@admin_required
def dashboard():
    """Main admin dashboard"""
    # Get basic statistics
    total_users = db.session.query(Member).count()
    total_issues = db.session.query(Issue).count()
    total_symptoms = db.session.query(Symptom).count()
    total_treatments = db.session.query(Treatment).count()
    total_polls = db.session.query(Poll).count()
    total_testimonials = db.session.query(Testimony).count()
    
    # Get recent activity
    recent_users = db.session.query(Member).order_by(Member.created_at.desc()).limit(5).all()
    recent_test_results = db.session.query(PersonalityTestResult).options(
        joinedload(PersonalityTestResult.member),
        joinedload(PersonalityTestResult.personality),
    ).order_by(PersonalityTestResult.date_test_taken.desc()).limit(5).all()
    
    return render_template('admin/dashboard.html', 
                         total_users=total_users,
                         total_issues=total_issues,
                         total_symptoms=total_symptoms,
                         total_treatments=total_treatments,
                         total_polls=total_polls,
                         total_testimonials=total_testimonials,
                         recent_users=recent_users,
                         recent_test_results=recent_test_results)

@admin.route('/reports', methods=['GET'])
@login_required
@admin_required
def reports():
    """Admin reports page"""
    # Get data for reports
    users_by_role = db.session.query(Member.role, db.func.count(Member.id)).group_by(Member.role).all()
    test_results_by_personality = db.session.query(PersonalityTestResult.personality_id, db.func.count(PersonalityTestResult.id)).group_by(PersonalityTestResult.personality_id).all()
    
    # Get personality names for display
    personality_names = {}
    personalities = db.session.query(Personality).all()
    for personality in personalities:
        personality_names[personality.id] = personality.name
    
    # Get monthly user registrations for the last 12 months
    from datetime import datetime, timedelta
    monthly_users = []
    for i in range(12):
        date = datetime.now() - timedelta(days=30*i)
        month_start = date.replace(day=1, hour=0, minute=0, second=0, microsecond=0)
        month_end = (month_start + timedelta(days=32)).replace(day=1) - timedelta(seconds=1)
        
        count = db.session.query(Member).filter(
            Member.created_at >= month_start,
            Member.created_at <= month_end
        ).count()
        
        monthly_users.append({
            'month': month_start.strftime('%B %Y'),
            'count': count
        })
    
    return render_template('admin/reports.html',
                         users_by_role=users_by_role,
                         test_results_by_personality=test_results_by_personality,
                         personality_names=personality_names,
                         monthly_users=monthly_users)

@admin.route('/users', methods=['GET', 'POST'])
@login_required
@admin_required
def users():
     
    if request.method == 'GET':
        if request.args.get('search') or request.args.get('role') or request.args.get('date'):
            name = request.args.get('search').lower()
            role = request.args.get('role').lower()
            date = request.args.get('date').lower()
            
            roleMap = { 
                "customer" : "customer" , 
                "teamadmin" : "company" , 
                "advisor":"advisor" 
            } 
             
            users = [] 
            allUsers = db.session.query(Member).all()
             
            if(name != "") :
                for usr in allUsers : 
                    if(name in usr.name.lower() or name in usr.avatar_name.lower() ) : users.append(usr)
                
            if(role != "any") :  
                if len(users) != 0 :  
                    allUsers = users
                    users = [] 
                for usr in allUsers : 
                    if(usr.role.name == roleMap[role] ) : 
                        users.append(usr)
                allUsers = users 
            
            if(date != "") :  
                if len(users) != 0 :  
                    allUsers = users
                    users = [] 
                for usr in allUsers :     
                    if(datetime.fromisoformat(date).date() <= usr.created_at.date() ) : 
                        print(usr.role.name)
                        users.append(usr)
                 
        else:
            company_user_ids, company_customer_email_ids = [], []
            users = []
            company_users = db.session.query(CompanyCustomer).all()
            for company_user in company_users:
                company_user_ids.append(company_user.id)
            for user in users:
                if user.id in company_user_ids:
                    company_customer_email_ids.append(user.email)
            companies = db.session.query(Company).order_by(Company.name).all()
            return render_template('admin/users.html', users=users, companies=companies, company_customer_email_ids=company_customer_email_ids)
        companies = db.session.query(Company).order_by(Company.name).all()
        return render_template('admin/users.html', users=users, companies=companies)
    elif request.method == 'POST':
        '''
        Add new advisor or new admin
        '''
        email = request.form['email']
        password = request.form['password']
        name = request.form['name']
        date_of_birth = request.form['date_of_birth']
        avatar_name = name
        avatar_image = normalize_avatar_filename(request.form['avatar_image'])
        address = request.form.get('address')
        phone = request.form.get('phone')
        
        # print("email" , email)
        # print("password" , password)
        # print("name" , name)
        # print("date_of_birth" , date_of_birth)
        # print("avatar_name" , avatar_name)
        # print("avatar_image" , avatar_image)
        # print("address" , address)
        # print("phone" , phone)
        g = geocoder.ip(request.environ['REMOTE_ADDR'])
        gender = Gender.get_gender_by_name(request.form.get('gender'))
        if gender is None:
            abort(400)
        role = MemberRole.get_role_by_name(request.form.get('role'))
        # print("role" , role)
        if role is None:
            abort(400)
        
        try :
            if role is MemberRole.advisor:
                if 'avatar_image' not in request.files:
                    abort(400)
                avatar_image = request.files.get('avatar_image')
                if avatar_image.filename == '':
                    abort(400)
                if avatar_image and not allowed_file(avatar_image.filename):
                    abort(400)
                filename = uuid.uuid4().hex + '.' + \
                    avatar_image.filename.rsplit('.')[-1].lower()
                avatar_image.save(os.path.join(AVATAR_UPLOAD_FOLDER, filename))
                avatar_image = filename
                advisor_position = request.form.get('advisor_position')
                description = request.form.get('description')
                tenure_till = request.form.get('tenure_till')
                linkedin_link = request.form.get('linkedin_link')
                facebook_link = request.form.get('facebook_link')
                twitter_link = request.form.get('twitter_link')
                show_contact = True if request.form.get('show_contact') else False

                memNew = Member(email=email, password=password, name=name, gender=gender, date_of_birth=date_of_birth, avatar_name=avatar_name, avatar_image=avatar_image, active_status=ActiveStatus.ACTIVATED, latitude=g.lat, longitude=g.lng,
                          country=g.country , role=MemberRole.advisor )  
                db.session.add(memNew)
                db.session.commit()
                # print(memNew.id)

                EmpNew = Employee(id = memNew.id , address=address , phone=phone)  
                db.session.add(EmpNew) 
                db.session.commit()
                advisorNew = Advisor(id=memNew.id ,  address=address, phone=phone, advisor_position=advisor_position, description=description, linkedin_link=linkedin_link, facebook_link=facebook_link, twitter_link=twitter_link, show_contact=show_contact, tenure_till=tenure_till  )
                db.session.add(advisorNew)
                db.session.commit()
            elif role is MemberRole.admin:
                memNew = Member(email=email, password=password, name=name, gender=gender, date_of_birth=date_of_birth, avatar_name=avatar_name, avatar_image=avatar_image, active_status=ActiveStatus.ACTIVATED, latitude=g.lat, longitude=g.lng,
                          country=g.country , role=MemberRole.admin )  
                db.session.add(memNew)
                db.session.commit()
                # print(memNew.id)
                
                    
                EmpNew = Employee(id = memNew.id , address=address , phone=phone)  
                db.session.add(EmpNew)
                db.session.commit()

                adminNew = Admin(id = memNew.id) 
                db.session.add(adminNew)
                db.session.commit()
            
            elif role is MemberRole.company:
                # print(memNew.id)
                
                new_user = Customer(email=email, password=password, name=name, date_of_birth=date_of_birth,
                                avatar_name=avatar_name, avatar_image=avatar_image, gender=gender,
                                role=MemberRole.company, latitude=g.lat, longitude=g.lng, country=g.country)
                db.session.add(new_user)
                db.session.commit()

                mem = db.session.query(Member).filter(Member.id == new_user.id).first()
                # print(mem)
                mem.active_status=ActiveStatus.ACTIVATED
                company = request.form.get('company')
                # print(company)
                corporate_admin = CompanyCustomer(id = new_user.id , position=CompanyPosition.admin, company_id=company) ## check for role
                 
                db.session.add(corporate_admin)
                db.session.commit()
            flash('User has been added successfully', 'success')
        except sqlalchemy.exc.IntegrityError as e:
            db.session.rollback()
            # print(str(e))
            flash('Email has already existed', 'danger')
        return redirect(url_for('admin.users'))


@admin.route('/board', strict_slashes=False)
@login_required
@admin_required
def board_advisors():
    advisor_rows = db.session.query(Advisor, Member).join(
        Member, Advisor.id == Member.id
    ).filter(
        Member.role == MemberRole.advisor
    ).order_by(Member.id.desc()).all()
    return render_template('admin/board.html', advisor_rows=advisor_rows)


@admin.route('/board/<int:advisor_id>/update', methods=['POST'], strict_slashes=False)
@login_required
@admin_required
def update_board_advisor(advisor_id):
    advisor_row = db.session.query(Advisor, Member).join(
        Member, Advisor.id == Member.id
    ).filter(
        Advisor.id == advisor_id,
        Member.role == MemberRole.advisor
    ).first()
    if advisor_row is None:
        abort(404)

    advisor, member = advisor_row
    name = (request.form.get('name') or '').strip()
    email = (request.form.get('email') or '').strip()
    advisor_position = (request.form.get('advisor_position') or '').strip()
    if not name or not email or not advisor_position:
        abort(400)

    avatar_image = request.files.get('avatar_image')
    avatar_ext = None
    if avatar_image and avatar_image.filename:
        avatar_ext = _avatar_upload_extension(avatar_image.filename)
        if avatar_ext is None:
            flash(
                'That image type is not supported for board photos. '
                'Use PNG, JPG, GIF, WebP, BMP, or HEIC, and keep the file extension in the name.',
                'danger',
            )
            return redirect(
                url_for(
                    'admin.board_advisors',
                    saved=advisor_id,
                    _anchor='advisor-%d' % advisor_id,
                )
            )

    member.name = name
    member.avatar_name = coalesce_avatar_name_for_storage(
        name, (request.form.get('avatar_name') or name).strip()
    )
    member.email = email

    if avatar_ext is not None:
        old_filename = member.avatar_image
        filename = uuid.uuid4().hex + '.' + avatar_ext
        dest_path = os.path.join(AVATAR_UPLOAD_FOLDER, filename)
        try:
            avatar_image.save(dest_path)
        except OSError as err:
            db.session.rollback()
            current_app.logger.exception(
                'Board avatar save failed for member %s to %s', advisor_id, dest_path
            )
            flash(
                'Could not save the image file on the server (permissions or disk). Error: %s'
                % err,
                'danger',
            )
            return redirect(url_for('admin.board_advisors'))
        if not os.path.isfile(dest_path):
            db.session.rollback()
            flash('Image upload did not produce a file on disk. Please try again.', 'danger')
            return redirect(url_for('admin.board_advisors'))
        try:
            if os.path.getsize(dest_path) < 256:
                os.remove(dest_path)
                db.session.rollback()
                flash(
                    'The uploaded image file is too small or corrupted. Please choose a different photo.',
                    'danger',
                )
                return redirect(url_for('admin.board_advisors'))
        except OSError:
            db.session.rollback()
            flash('Could not verify the uploaded image file. Please try again.', 'danger')
            return redirect(url_for('admin.board_advisors'))
        member.avatar_image = filename
        try:
            _remove_uploaded_avatar(old_filename)
        except OSError:
            current_app.logger.warning(
                'Could not remove old avatar file %r for member %s',
                old_filename,
                advisor_id,
                exc_info=True,
            )

    advisor.advisor_position = advisor_position
    advisor.description = request.form.get('description')
    advisor.address = request.form.get('address') or ''
    advisor.phone = request.form.get('phone') or ''
    advisor.tenure_till = _parse_optional_date(request.form.get('tenure_till'))
    advisor.linkedin_link = request.form.get('linkedin_link')
    advisor.facebook_link = request.form.get('facebook_link')
    advisor.twitter_link = request.form.get('twitter_link')
    advisor.show_contact = True if request.form.get('show_contact') else False

    employee = db.session.query(Employee).filter(Employee.id == advisor_id).first()
    if employee is None:
        employee = Employee(id=advisor_id)
        db.session.add(employee)
    employee.address = advisor.address
    employee.phone = advisor.phone

    display_for_msg = public_member_display_name(member.name, member.avatar_name)
    try:
        db.session.commit()
        flash(
            'Saved changes for %s (account id %s)%s. Check this card or the public board.'
            % (
                display_for_msg,
                advisor_id,
                ' including a new photo' if avatar_ext is not None else '',
            ),
            'success',
        )
    except IntegrityError:
        db.session.rollback()
        flash('That email is already used by another user', 'danger')
        return redirect(url_for('admin.board_advisors'))
    except SQLAlchemyError:
        db.session.rollback()
        current_app.logger.exception('update_board_advisor failed for member %s', advisor_id)
        flash('Could not save changes to the database. Please try again.', 'danger')
        return redirect(url_for('admin.board_advisors'))

    return redirect(
        url_for(
            'admin.board_advisors',
            saved=advisor_id,
            _anchor='advisor-%d' % advisor_id,
        )
    )




@admin.route('/votes/<int:poll_id>')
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


@admin.route('/adminpolls')
@login_required
@admin_required
def adminpolls():
    scholarpolls = db.session.query(ScholarPoll).filter(ScholarPoll.member_id == current_user.id).order_by(ScholarPoll.id).all()
    # print(scholarpolls)
    return render_template('admin/adminpoll.html',polls= scholarpolls)



@admin.route('/confirmwin/<email>/<int:member_id>/<int:scholarpoll_id>', methods=['GET', 'POST'])
@login_required
@admin_required
def confirm_win(email,member_id,scholarpoll_id):
    email = str(email)
    return render_template('admin/confirm-win.html',email=email,member_id = member_id,scholarpoll_id= scholarpoll_id)



@admin.route('/win_mail/<int:member_id>/<int:scholarpoll_id>', methods=['GET','POST'])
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

@admin.route('/winners', methods=['GET','POST'])
@login_required
@admin_required
def winners():
    l=[]
    winners = db.session.query(Winner).all()
    for i in winners:
        
        l.append({'date':str(i.date_take.date()),'name':str(i.member.name),'poll':str(i.scholarpoll.title)})
        


    return render_template('admin/winners.html',winners=winners,l=l)         


@admin.route('/users/<user_id>/delete')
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


@admin.route('/goodlinks', methods=['GET', 'POST'])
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


@admin.route('/goodlinks/<good_link_id>/edit', methods=['POST'])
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


@admin.route('/goodlinks/<good_link_id>/delete')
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


@admin.route('/otherwebsites', methods=['GET', 'POST'])
@login_required
@admin_required
def other_websites():
    if request.method == 'GET':
        websites = db.session.query(list_of_other_good_websites).order_by(list_of_other_good_websites.name_of_site).all()
        return render_template('admin/other-websites.html', websites=websites)
    elif request.method == 'POST':
        name_of_site = request.form.get('name_of_site')
        specality = request.form.get('specality')
        link = request.form.get('link')
        if not name_of_site or not specality or not link:
            abort(400)
        website = list_of_other_good_websites(
            name_of_site=name_of_site, 
            specality=specality, 
            link=link
        )
        db.session.add(website)
        db.session.commit()
        return redirect(url_for('admin.other_websites'))


@admin.route('/otherwebsites/edit', methods=['POST'])
@login_required
@admin_required
def edit_other_website():
    old_name = request.form.get('old_name_of_site')
    old_specality = request.form.get('old_specality')
    old_link = request.form.get('old_link')
    
    website = db.session.query(list_of_other_good_websites).filter(
        list_of_other_good_websites.name_of_site == old_name,
        list_of_other_good_websites.specality == old_specality,
        list_of_other_good_websites.link == old_link
    ).first()
    if website is None:
        abort(400)
    else:
        # Delete old entry and add new one (due to composite primary key)
        db.session.delete(website)
        new_website = list_of_other_good_websites(
            name_of_site=request.form.get('name_of_site'),
            specality=request.form.get('specality'),
            link=request.form.get('link')
        )
        db.session.add(new_website)
        db.session.commit()
        return redirect(url_for('admin.other_websites'))


@admin.route('/otherwebsites/delete', methods=['POST'])
@login_required
@admin_required
def delete_other_website():
    name_of_site = request.form.get('name_of_site')
    specality = request.form.get('specality')
    link = request.form.get('link')
    
    website = db.session.query(list_of_other_good_websites).filter(
        list_of_other_good_websites.name_of_site == name_of_site,
        list_of_other_good_websites.specality == specality,
        list_of_other_good_websites.link == link
    ).first()
    if website is None:
        abort(400)
    else:
        db.session.delete(website)
        db.session.commit()
        return redirect(url_for('admin.other_websites'))


@admin.route('/polls')
@login_required
@admin_required
def polls():
    polls = db.session.query(Poll).order_by(Poll.id).all()
    scholarpolls = db.session.query(ScholarPoll).order_by(ScholarPoll.id).all()
    return render_template('admin/polls.html', polls=polls,scholarpolls= scholarpolls)


@admin.route('/polls/<poll_id>/delete')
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


@admin.route('/scholarpolls/<scholarpoll_id>/delete')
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


@admin.route('/posts')
@login_required
@admin_required
def posts():
    posts = db.session.query(ForumPost).all()
    return render_template('admin/posts.html', posts=posts)


@admin.route('/posts/<post_id>/delete')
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


@admin.route('/answers/<answer_id>/delete')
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


@admin.route('/tests')
@login_required
@admin_required
def test_results():
    """Optimized test results page with aggregated data and pagination"""
    from sqlalchemy import func, text
    from datetime import datetime, timedelta
    
    # Pagination
    page = request.args.get('page', 1, type=int)
    per_page = request.args.get('per_page', 50, type=int)
    
    # Get aggregated statistics
    total_tests = db.session.query(PersonalityTestResult).count()
    
    # Tests by personality type
    tests_by_personality = db.session.query(
        Personality.name,
        func.count(PersonalityTestResult.id).label('count')
    ).join(Personality).group_by(Personality.name).all()
    
    # Tests by date range
    today = datetime.now().date()
    last_7_days = db.session.query(PersonalityTestResult).filter(
        PersonalityTestResult.date_test_taken >= datetime.now() - timedelta(days=7)
    ).count()
    
    last_30_days = db.session.query(PersonalityTestResult).filter(
        PersonalityTestResult.date_test_taken >= datetime.now() - timedelta(days=30)
    ).count()
    
    last_90_days = db.session.query(PersonalityTestResult).filter(
        PersonalityTestResult.date_test_taken >= datetime.now() - timedelta(days=90)
    ).count()
    
    # Unique users who took tests
    unique_users = db.session.query(func.count(func.distinct(PersonalityTestResult.member_id))).scalar()
    
    # Get recent tests for table (paginated)
    tests_query = db.session.query(PersonalityTestResult).order_by(
        PersonalityTestResult.id.desc()
    )
    
    # Pagination
    total_pages = (total_tests + per_page - 1) // per_page
    tests = tests_query.offset((page - 1) * per_page).limit(per_page).all()
    
    return render_template('admin/tests.html', 
                         tests=tests,
                         total_tests=total_tests,
                         tests_by_personality=tests_by_personality,
                         last_7_days=last_7_days,
                         last_30_days=last_30_days,
                         last_90_days=last_90_days,
                         unique_users=unique_users,
                         page=page,
                         per_page=per_page,
                         total_pages=total_pages)


@admin.route('/tests/<test_id>/delete')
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


@admin.route('/testimonials')
@login_required
@admin_required
def testimonials():
    testis = db.session.query(Testimony).order_by(
        Testimony.created_at.desc()).all()
    return render_template('admin/testimonials.html', testimonials=testis)


@admin.route('/testimonials/<testi_id>/update', methods=['POST'])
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


@admin.route('/testimonials/<testi_id>/delete')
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


@admin.route('/ist', methods=['GET', 'POST'])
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


@admin.route('/ist/<category>/<id>/edit', methods=['GET', 'POST'])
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


@admin.route('/ist/<category>/<id>/delete')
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

@admin.route('/symptoms/approve', methods=['POST'])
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

@admin.route('/users/<user_id>/editTeam', methods=['GET', 'POST'])
@login_required
def join_team(user_id):

    if(current_user.id != int(user_id) and current_user.role.name != 'admin') : abort(403)

    user = db.session.query(Member).filter_by(id=user_id).first()
    if request.method == 'GET':
        company = db.session.query(Company).all()
        return render_template('admin/joinTeam.html', user_id=user_id, user=user , companies = company )
    elif request.method == 'POST':
        # print(request.form.get('name'))
        comapany_id = request.form.get('team') 
        addr = "NA"
        phone = "NA"
        compName = db.session.query(Company).filter_by(id = int(request.form.get('team')) ).first()
        if current_user.role == MemberRole.admin : 

            companyCust = db.session.query(CompanyCustomer).filter_by(id = user_id).first()
            if(companyCust == None) : 
                newEmp = Employee(id = user_id , address = addr , phone = phone) 
                db.session.add(newEmp)
                newCC = CompanyCustomer(id = user_id , company_id = int(request.form.get('team')) , position = CompanyPosition.employee )
                db.session.add(newCC) 
                mem = db.session.query(Member).filter_by(id = user_id).first()
                mem.role = MemberRole.company

                user = db.session.query(company_join_approval).filter(company_join_approval.member_id == user_id , and_(company_join_approval.company_id == comapany_id, company_join_approval.approval_status == 0)).first() 
                
                #super admin adding user in team
                if(user == None) : 
                    newReq = company_join_approval(member_id = user_id , company_id=comapany_id , approval_status=0 , approved_by=-1  ) 
                    db.session.add(newReq)
                    db.session.flush()
                    db.session.commit()
                    user = db.session.query(company_join_approval).filter(company_join_approval.member_id == user_id , and_(company_join_approval.company_id == comapany_id, company_join_approval.approval_status == 0)).first() 


                user.approval_status = 1 
                user.approved_on = datetime.now() 
                user.approved_by = current_user.id 
                db.session.commit()
                flash(f"{mem.name} added in {compName.name}.You can now assign as Team Admin" , "success")
                return redirect(url_for('admin.role_select', user_id=user_id))

            # else : 
            #     print(companyCust)
            #     companyCust.company_id = int(request.form.get('team')) 
            #     db.session.commit()
            #     flash(f"{mem.name} assigned as {compName.name} team admin" , "success")
            #     return redirect(url_for('profile.display_profile', user_id=user_id))
        else : 
            newReq = company_join_approval(member_id = user_id , company_id=comapany_id , approval_status=0 , approved_by=-1  ) 
            db.session.add(newReq)
            db.session.flush()
            # db.session.commit()
            compName = db.session.query(Company).filter_by(id = comapany_id ).first()
            flash(f"Request to join {compName.name} send" , "success")
            
            mail_body, mail_html = team_join_submitted_email(user.name, compName.name)
            send_mail(subject='Changing Our Futures - Team UPDATE',
                      sender='admin@makechoice.org', recipients=[user.email], cc=[''], mail_body=mail_body,
                      mail_html=mail_html)

            teamAdmins = db.session.query(CompanyCustomer).filter(and_(CompanyCustomer.company_id == comapany_id, CompanyCustomer.position == CompanyPosition.admin)).all()
            for admin in teamAdmins : 
                memAdmin = db.session.query(Member).filter_by(id = admin.id).first() 

                if(memAdmin.can_send_email) : 
                    mail_body, mail_html = team_join_admin_review_email(
                        memAdmin.name, user.name, compName.name
                    )
                    send_mail(subject='Changing Our Futures - Team UPDATE',
                              sender='admin@makechoice.org', recipients=[memAdmin.email], cc=[''], mail_body=mail_body,
                              mail_html=mail_html)

            #this adds a new mail send entry 
            newEmail =  email_send_to(member_id = user.id , sent_for = "request_to_join_team" , send_on = datetime.now() )
            db.session.add(newEmail)
            db.session.commit()
            return redirect(url_for('profile.display_profile', user_id=user_id))
         
         
@admin.route('/users/<user_id>/leaveTeam', methods=['GET'])
@login_required
def leave_team(user_id):
    companyCust = db.session.query(CompanyCustomer).filter_by(id = user_id).first()
    if companyCust is not None :  compName = db.session.query(Company).filter_by(id = companyCust.company_id).first()
    mem = db.session.query(Member).filter_by(id = user_id).first()
    currComp = db.session.query(CompanyCustomer).filter_by(id = current_user.id).first()

    # Check if member exists
    if mem is None:
        abort(404)

    # print("currComp.position" , currComp.position)
    # print(currComp.company_id , companyCust.company_id)

    isAllowed = False  
    if(current_user.role.name == 'admin') :  isAllowed = True 
    if(currComp is not None and companyCust is not None) :  
        if(currComp.company_id == companyCust.company_id) :   
            if(currComp.position == CompanyPosition.admin) :  
                isAllowed = True
    if(current_user.id == int(user_id)) : isAllowed = True

    if(not isAllowed) : abort(403)
    

    pos = ""
    flag = 0 
    if(companyCust != None) : 
        db.session.delete(companyCust)
        db.session.commit()
        if compName is not None:
            pos = f"Team-{compName.name}"
        else:
            pos = "Team"
        flag = 1 
    
    if mem.role == MemberRole.advisor : 
        userA = db.session.query(Advisor).filter(Advisor.id == user_id).first()
        if userA is not None:
            db.session.delete(userA)
            db.session.commit()
        if os.path.exists(os.path.join(AVATAR_UPLOAD_FOLDER, mem.avatar_image)):
            os.remove(os.path.join(AVATAR_UPLOAD_FOLDER, mem.avatar_image))
        pos = "Advisor position"
        flag = 1 
        mem.avatar_image = 'avatars-1.png'
    
    userE = db.session.query(Employee).filter(Employee.id == user_id).first()
    if userE is not None:
        db.session.delete(userE)
        db.session.commit()
    
    mem.role = MemberRole.customer
    db.session.commit()

    if flag :
        mail_body, mail_html = team_member_removal_email(mem.name, pos)
        send_mail(subject='Changing Our Futures - Account UPDATE',
                  sender='admin@makechoice.org', recipients=[mem.email], cc=[''], mail_body=mail_body,
                  mail_html=mail_html)
    req =  db.session.query(company_join_approval).filter_by(member_id=user_id).first()  
    if(req is not None ) : 
        db.session.delete(req)
        db.session.flush()
        db.session.commit()          
    
    if(current_user.role.name == 'admin')  : return redirect(url_for('admin.users' ))
    return redirect(url_for('corporate.users' ))
    
        


############################################



@admin.route('/users/<user_id>/ ', methods=['GET'])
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

@admin.route('/users/<user_id>/rolechange', methods=['POST'])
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
         



@admin.route('/users/<user_id>/rolechange_company_admin', methods=['POST'])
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
    



@admin.route('/users/<user_id>/rolechange_advisor', methods=['POST'])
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


@admin.route('/toggle/<int:poll_type>/<int:poll_id>/ ', methods=['GET'])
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


@admin.route('/emails/', methods=['GET'])
@login_required
@admin_required
def email_management():
    """Email management dashboard showing all email scenarios"""
    from sqlalchemy import text
    
    # Get email statistics
    try:
        total_email_tracking = db.session.query(email_send_to).count()
    except:
        total_email_tracking = 0
    
    # Count AI forum answers (new email type)
    try:
        choice_rx_admin = db.session.query(Member).filter(
            Member.email == 'choicerx.admin@makechoice.org'
        ).first()
        forum_emails_sent = db.session.query(Answer).filter(
            Answer.member_id == choice_rx_admin.id
        ).count() if choice_rx_admin else 0
    except:
        forum_emails_sent = 0
    
    # Count unanswered forum questions
    try:
        unanswered_questions = db.session.query(ForumPost).outerjoin(Answer).filter(
            Answer.id == None
        ).count()
    except:
        unanswered_questions = 0
    
    # Count unsolved issues (for follow-up emails)
    try:
        unsolved_issues = db.session.query(MemberIssue).filter(
            MemberIssue.is_solved == False
        ).count()
    except:
        unsolved_issues = 0
    
    # Get bounce statistics
    try:
        bounce_query = text("SELECT COUNT(*) FROM email_bounce")
        total_bounces = db.session.execute(bounce_query).scalar() or 0
        
        hard_bounce_query = text("SELECT COUNT(*) FROM email_bounce WHERE bounce_type = 'hard' AND bounce_count >= 3")
        hard_bounces = db.session.execute(hard_bounce_query).scalar() or 0
    except:
        total_bounces = 0
        hard_bounces = 0
    
    # Count unsubscribed users
    try:
        unsubscribed_count = db.session.query(Member).filter(Member.can_send_email == 0).count()
    except:
        unsubscribed_count = 0
    
    return render_template('admin/emails.html',
                         total_email_tracking=total_email_tracking,
                         forum_emails_sent=forum_emails_sent,
                         unanswered_questions=unanswered_questions,
                         unsolved_issues=unsolved_issues,
                         total_bounces=total_bounces,
                         hard_bounces=hard_bounces,
                         unsubscribed_count=unsubscribed_count)


@admin.route('/emails/preview/<template_id>', methods=['GET'])
@login_required
@admin_required
def email_preview(template_id):
    """Render a sample email for admin preview."""
    from cof.utils.email_templates import build_email_preview, EMAIL_PREVIEW_REGISTRY
    from flask import abort, make_response

    if template_id not in EMAIL_PREVIEW_REGISTRY:
        abort(404)

    subject, mail_body, mail_html = build_email_preview(template_id)
    entry = EMAIL_PREVIEW_REGISTRY[template_id]

    if request.args.get('raw'):
        return make_response(mail_html)

    return render_template(
        'admin/email_preview.html',
        template_id=template_id,
        label=entry.get('label', template_id),
        subject=subject,
        mail_body=mail_body,
    )

@admin.route('/reminderEmails/', methods=['GET'])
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


@admin.route('/donations')
@login_required
@admin_required
def donations():
    """
    Display donations page with monthly social media content
    """
    import calendar
    from datetime import datetime
    
    current_month = datetime.now().month
    current_month_name = calendar.month_name[current_month]
    
    return render_template('admin/donations.html', 
                         current_month=current_month,
                         current_month_name=current_month_name)


@admin.route('/donations/generate-image', methods=['POST'])
@login_required
@admin_required
def generate_donation_image():
    """
    Generate image using Gemini API based on description
    """
    from flask import request, jsonify
    import os
    
    try:
        # Get JSON data from request
        data = request.get_json()
        if not data:
            return jsonify({
                'success': False,
                'message': 'No data received'
            }), 400
        
        description = data.get('description', '')
        month = data.get('month', '')
        
        if not description:
            return jsonify({
                'success': False,
                'message': 'No description provided'
            }), 400
        
        # Configure Gemini API (you'll need to set GEMINI_API_KEY environment variable)
        api_key = os.environ.get('GEMINI_API_KEY', '')
        
        if not api_key:
            return jsonify({
                'success': True,
                'message': 'Image prompt ready (Gemini API key not configured)',
                'image_prompt': description,
                'instructions': 'Copy this prompt and use it with Gemini Imagen, DALL-E, Midjourney, or other image generation tools'
            })
        
        # If API key is available, you can add Gemini API calls here
        try:
            import google.generativeai as genai
            genai.configure(api_key=api_key)
            
            # For now, return the prompt that can be used with image generation tools
            # Gemini API for images requires specific setup
            return jsonify({
                'success': True,
                'message': 'Image prompt generated successfully',
                'image_prompt': description,
                'instructions': 'Use this prompt with Gemini Imagen or other image generation tools'
            })
        except ImportError:
            return jsonify({
                'success': True,
                'message': 'Image prompt ready',
                'image_prompt': description,
                'instructions': 'Copy this prompt and use it with Gemini Imagen, DALL-E, Midjourney, or other image generation tools'
            })
        
    except Exception as e:
        return jsonify({
            'success': False,
            'message': f'Error: {str(e)}'
        }), 500