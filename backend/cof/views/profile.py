#from msilib.schema import AdvtUISequence
from curses.ascii import isdigit
import os
from pickle import TRUE
from pydoc import isdata
from traceback import print_tb
import uuid
from cof.avatar_util import coalesce_avatar_name_for_storage, normalize_avatar_filename
from cof.models.model import Advisor, Gender, MemberRole, Employee, CompanyCustomer, Company, CompanyPosition, company_join_approval ,  Testimony
from flask_login import current_user
from flask_login.utils import login_required
from cof.models import Member, db
from cof.decorators import corporate_admin_required
from operator import or_, truediv, and_


from flask import Blueprint, render_template, flash, redirect, request, url_for, abort

profile = Blueprint('profile', __name__, url_prefix='/profile')

root_dir = os.path.dirname(os.path.dirname(__file__))
static_dir = os.path.join(root_dir, 'static')
AVATAR_UPLOAD_FOLDER = os.path.join(static_dir, 'img_avatars')
ALLOWED_EXTENSIONS = {'png', 'jpg', 'jpeg', 'gif', 'webp', 'jfif', 'bmp', 'heic', 'heif'}


def allowed_file(filename):
    if not filename or '.' not in filename:
        return False
    return filename.rsplit('.', 1)[-1].lower() in ALLOWED_EXTENSIONS


@profile.route('/<int:user_id>')
@login_required
def display_profile(user_id):
    '''
    Display the user's profile who has the user_id. The user can only edit if this is his/her profile.
    '''

    curr = db.session.query(CompanyCustomer).filter_by(id=user_id).first()
    teamAdmin = db.session.query(CompanyCustomer).filter_by(
        id=current_user.id).first()

    isAllowed = False
    if(current_user.role.name == 'admin'):
        isAllowed = True
    if(current_user.id == user_id):
        isAllowed = True
    if (current_user.role.name == 'company' and teamAdmin.position == CompanyPosition.admin and curr and curr.company_id == teamAdmin.company_id):
        isAllowed = True
    if(not isAllowed):
        abort(403)


    isTeamAdmin = False 
    if(teamAdmin is not None and teamAdmin.position == CompanyPosition.admin) : isTeamAdmin = True


    comapnyName = "NA"
    if(curr):
        Cname = db.session.query(Company).filter_by(id=curr.company_id).first()
        comapnyName = Cname.name

    user = get_member_by(user_id)

    if user is None:
        abort(404)
    imgDetails = [user.avatar_image]

    can_edit = False
    if current_user.is_authenticated:
        can_edit = current_user.id == user_id

    companyReq = ""
    prevRequest = False
    reqsend = db.session.query(company_join_approval).filter_by(
        member_id=user_id).first()
    if reqsend is not None:
        prevRequest = True
        company = db.session.query(Company).filter_by(
            id=reqsend.company_id).first()
        companyReq = company.name

    customer_role = MemberRole.customer
    userisEmployee = False
    currentComp = db.session.query(
        CompanyCustomer).filter_by(id=user_id).first()
    if(currentComp):
        userisEmployee = True if currentComp.position == CompanyPosition.employee else False
    admin_role = MemberRole.admin
    prevRequest = False
    reqsend = db.session.query(company_join_approval).filter_by(
        member_id=user_id).first()
    companyName = ""
    if reqsend is not None:
        company = db.session.query(Company).filter_by(
            id=reqsend.company_id).first()
        companyName = company.name
        prevRequest = True
    company_role = MemberRole.company

    isAdmin = True if current_user.role == admin_role else False
    canReview = True if current_user.id == user.id else False
    return render_template('profile/index.html', user=user, can_edit=can_edit,   imgDetails=imgDetails, prevRequest=prevRequest, companyReq=companyReq, customer_role=customer_role,
                           userisEmployee=userisEmployee, admin_role=admin_role, companyName=companyName, company_role=company_role , comapnyName =comapnyName , isAdmin = isAdmin , isTeamAdmin = isTeamAdmin , canReview=canReview) 


@profile.route('/<int:user_id>/edit', methods=['GET', 'POST'])
@login_required
def edit_profile(user_id):
    '''
    Let the user update their profile
    '''
    if current_user.id == user_id or current_user.role == MemberRole.admin:
        if request.method == 'GET':
            #user = get_member_by(user_id)
            user = db.session.query(Member).filter_by(id=user_id).first()

            advisor_details = db.session.query(
                Advisor).filter_by(id=user_id).first()
            comp = db.session.query(Company).all()
            admin_role = MemberRole.admin
            return render_template('profile/edit.html', user=user, advisor_details=advisor_details, current_user=current_user, company=comp , admin_role=admin_role)
        elif request.method == 'POST':
            user = db.session.query(Member).filter_by(id=user_id).first()

            # if request.form['password']:
            #     user.password = request.form['password']
            user.name = request.form['name']
            user.date_of_birth = request.form['date_of_birth']
            user.avatar_name = coalesce_avatar_name_for_storage(
                request.form['name'], request.form.get('avatar_name')
            )
            gender = Gender.get_gender_by_name(request.form['gender'])

            if gender is None:
                abort(400)
            user.gender = gender
            # if current_user.role == MemberRole.admin:
            #     role = MemberRole.get_role_by_name(request.form['role'])
            #     if role is None:
            #         abort(400)
            #     user.role = role
            if user.role == MemberRole.advisor or current_user.role == MemberRole.admin:
                advisor = db.session.query(
                    Advisor).filter_by(id=user_id).first()
                employee = db.session.query(
                    Employee).filter_by(id=user_id).first()
                if 'avatar_image' in request.files:
                    avatar_image = request.files.get('avatar_image')
                    if avatar_image.filename != '' and avatar_image and allowed_file(avatar_image.filename):
                        old_filename = user.avatar_image
                        filename = uuid.uuid4().hex + '.' + \
                            avatar_image.filename.rsplit('.')[-1].lower()
                        avatar_image.save(os.path.join(
                            AVATAR_UPLOAD_FOLDER, filename))
                        user.avatar_image = filename
                        old_path = os.path.join(AVATAR_UPLOAD_FOLDER, old_filename)
                        if os.path.isfile(old_path):
                            os.remove(old_path)
                employee.address = request.form.get('address')
                employee.phone = request.form.get('phone')
                db.session.flush()

                advisor.address = request.form.get('address')
                advisor.phone = request.form.get('phone')
                advisor.advisor_position = request.form.get('advisor_position')

                advisor.description = request.form.get('description')

                advisor.tenure_till = request.form.get('tenure_till') if request.form.get('tenure_till') != '' else None

                advisor.linkedin_link = request.form.get('linkedin_link')

                advisor.facebook_link = request.form.get('facebook_link')

                advisor.twitter_link = request.form.get('twitter_link')

                advisor.show_contact = True if request.form.get(
                    'show_contact') else False
                db.session.commit()
            else:
                user.avatar_image = normalize_avatar_filename(request.form['avatar_image'])
            # if current_user.role == MemberRole.admin:
            #     db.session.add(Advisor(id=user_id, advisor_position=user.advisor_position, description=user.description, tenure_till=user.tenure_till, linkedin_link=user.linkedin_link, facebook_link=user.facebook_link, twitter_link=user.twitter_link, show_contact=user.show_contact))
            # db.session.flush()
            db.session.commit()

            return redirect(url_for('profile.display_profile', user_id=user_id))
    abort(403)


@profile.route('/changePassword/<int:user_id>', methods=['GET', 'POST'])
@login_required
def changePassword(user_id):
    if(current_user.id != int(user_id)):
        abort(403)

    user = db.session.query(Member).filter_by(id=user_id).first()
    if request.method == 'POST':
        user.password = request.form['password']
        db.session.flush()
        db.session.commit()
        flash("Password successfully updated", "success")
        return redirect(url_for('profile.display_profile', user_id=user_id))

    return render_template('profile/changePassword.html', user=user)


@profile.route('/withdraw/<int:user_id>')
@login_required
def withdraw(user_id):

    req = db.session.query(company_join_approval).filter_by(
        member_id=user_id).first()
    allowed = False
    if(current_user.id == int(user_id)):
        allowed = TRUE
    teamadmin = db.session.query(CompanyCustomer).filter(and_(
        CompanyCustomer.company_id == req.company_id, CompanyCustomer.position == 'admin')).first()
    if(teamadmin is not None):
        allowed = True

    if(not allowed):
        abort(403)

    db.session.delete(req)
    db.session.flush()
    db.session.commit()
    flash("Request is withdrawn. You can send new request to join any team", "success")
    return redirect(url_for('profile.display_profile', user_id=user_id))


def get_member_by(user_id):
    user_entity = db.with_polymorphic(Member, '*')
    return db.session.query(user_entity).filter(Member.id == user_id).first()


@profile.route('/review', methods=['GET', 'POST'])
@login_required
def review():
    if request.method == 'GET': 
        return render_template('profile/review.html' )
    else :
        show = False if request.form.get('isShown') == "0" else True 
        review = request.form.get('review')
        newR = Testimony(member_id = current_user.id , content=review , is_shown = show)
        db.session.add(newR)
        db.session.commit()
        flash("Review submitted successfully!" , "success")
        return redirect(url_for('profile.display_profile', user_id=current_user.id))
