import os
import uuid
from flask import Blueprint, render_template, flash, redirect, request, url_for, abort, jsonify
from werkzeug.utils import secure_filename
from cof.models.model import Advisor, Gender, MemberRole, Employee, CompanyCustomer, Company, CompanyPosition, company_join_approval, Testimony, PersonalityTestResult
from cof.models import Member, db
from sqlalchemy import desc
from cof.decorators import corporate_admin_required
from operator import and_
from .auth import login_required, verify_password
from datetime import datetime, timedelta, timezone
from werkzeug.security import generate_password_hash

# profile = Blueprint('profile', __name__, url_prefix='/profile')
profile_api = Blueprint('profile_api', __name__, url_prefix='/api/profile')

root_dir = os.path.dirname(os.path.dirname(__file__))
static_dir = os.path.join(root_dir, 'static')
AVATAR_UPLOAD_FOLDER = os.path.join(static_dir, 'img_avatars')
ALLOWED_EXTENSIONS = {'png', 'jpg', 'jpeg', 'gif'}

def allowed_file(filename):
    return '.' in filename and filename.rsplit('.', 1)[1].lower() in ALLOWED_EXTENSIONS

# -------- Original Routes --------

# @profile.route('/<int:user_id>')
# @login_required
# def display_profile(current_user, user_id):
#     curr = db.session.query(CompanyCustomer).filter_by(id=user_id).first()
#     teamAdmin = db.session.query(CompanyCustomer).filter_by(id=current_user.id).first()

#     isAllowed = False
#     if current_user.role.name == 'admin' or current_user.id == user_id:
#         isAllowed = True
#     elif (current_user.role.name == 'company' and teamAdmin.position == CompanyPosition.admin and curr and curr.company_id == teamAdmin.company_id):
#         isAllowed = True

#     if not isAllowed:
#         abort(403)

#     user = get_member_by(user_id)
#     if not user:
#         abort(404)

#     company_name = db.session.query(Company).filter_by(id=curr.company_id).first().name if curr else "NA"
#     prev_request = db.session.query(company_join_approval).filter_by(member_id=user_id).first() is not None

#     return render_template('profile/index.html', user=user, company_name=company_name, prev_request=prev_request)

# @profile.route('/<int:user_id>/edit', methods=['GET', 'POST'])
# @login_required
# def edit_profile(current_user, user_id):
#     if current_user.id == user_id or current_user.role == MemberRole.admin:
#         if request.method == 'GET':
#             user = db.session.query(Member).filter_by(id=user_id).first()
#             advisor_details = db.session.query(Advisor).filter_by(id=user_id).first()
#             comp = db.session.query(Company).all()
#             return render_template('profile/edit.html', user=user, advisor_details=advisor_details, company=comp)
#         elif request.method == 'POST':
#             user = db.session.query(Member).filter_by(id=user_id).first()
#             user.name = request.form['name']
#             user.date_of_birth = request.form['date_of_birth']
#             user.avatar_name = request.form['avatar_name']
#             gender = Gender.get_gender_by_name(request.form['gender'])
#             if not gender:
#                 abort(400)
#             user.gender = gender

#             if 'avatar_image' in request.files:
#                 avatar_image = request.files.get('avatar_image')
#                 if avatar_image and allowed_file(avatar_image.filename):
#                     old_filename = user.avatar_image
#                     filename = uuid.uuid4().hex + '.' + avatar_image.filename.rsplit('.')[-1].lower()
#                     avatar_image.save(os.path.join(AVATAR_UPLOAD_FOLDER, filename))
#                     user.avatar_image = filename
#                     if old_filename:
#                         os.remove(os.path.join(AVATAR_UPLOAD_FOLDER, old_filename))
#             db.session.commit()
#             return redirect(url_for('profile.display_profile', user_id=user_id))
#     abort(403)

# @profile.route('/changePassword/<int:user_id>', methods=['GET', 'POST'])
# @login_required
# def change_password(current_user, user_id):
#     if current_user.id != user_id:
#         abort(403)
#     user = db.session.query(Member).filter_by(id=user_id).first()
#     if request.method == 'POST':
#         user.password = request.form['password']
#         db.session.commit()
#         flash("Password successfully updated", "success")
#         return redirect(url_for('profile.display_profile', user_id=user_id))
#     return render_template('profile/changePassword.html', user=user)

# @profile.route('/withdraw/<int:user_id>')
# @login_required
# def withdraw(current_user, user_id):
#     req = db.session.query(company_join_approval).filter_by(member_id=user_id).first()
#     if not req or (current_user.id != user_id and not db.session.query(CompanyCustomer).filter(and_(
#             CompanyCustomer.company_id == req.company_id, CompanyCustomer.position == 'admin')).first()):
#         abort(403)
#     db.session.delete(req)
#     db.session.commit()
#     flash("Request withdrawn successfully", "success")
#     return redirect(url_for('profile.display_profile', user_id=user_id))

# @profile.route('/review', methods=['GET', 'POST'])
# @login_required
# def review(current_user):
#     if request.method == 'GET':
#         return render_template('profile/review.html')
#     else:
#         review_content = request.form['review']
#         is_shown = request.form.get('isShown', "1") == "1"
#         new_review = Testimony(member_id=current_user.id, content=review_content, is_shown=is_shown)
#         db.session.add(new_review)
#         db.session.commit()
#         flash("Review submitted successfully!", "success")
#         return redirect(url_for('profile.display_profile', user_id=current_user.id))

def get_member_by(user_id):
    user_entity = db.with_polymorphic(Member, '*')
    return db.session.query(user_entity).filter(Member.id == user_id).first()

# -------- REST API Routes --------

@profile_api.route('/<int:user_id>', methods=['GET'])
@login_required
def get_profile(current_user, user_id):
    user = get_member_by(user_id)
    from .import base_url
    if not user:
        return jsonify({"error": "User not found"}), 404
    curr = db.session.query(CompanyCustomer).filter_by(id=user_id).first()
    teamAdmin = db.session.query(CompanyCustomer).filter_by(id=current_user.id).first()
    isAllowed = (
        current_user.role.name == 'admin' or
        current_user.id == user_id or
        (current_user.role.name == 'company' and
         teamAdmin and teamAdmin.position == CompanyPosition.admin and
         curr and curr.company_id == teamAdmin.company_id)
    )
    if not isAllowed:
        return jsonify({"error": "Unauthorized access"}), 403
    last_test_date = None
    test_taken = False

    test_result = (db.session.query(PersonalityTestResult)
                .filter_by(member_id=user_id)
                .order_by(desc(PersonalityTestResult.date_test_taken))
                .first())

    if test_result:
        last_test_date = test_result.date_test_taken
        # Ensure last_test_date is a timezone-aware datetime
        if last_test_date.tzinfo is None:
            last_test_date = last_test_date.replace(tzinfo=timezone.utc)

        # Calculate the date difference
        current_time = datetime.now(timezone.utc)  # Get the current UTC time
        days_since_test = (current_time - last_test_date).days
        if days_since_test <= 30:
            test_taken = True  # Test is valid if taken within the last 30 days

    # Fetch company name or set it to "NA"
    company_name = db.session.query(Company).filter_by(id=curr.company_id).first().name if curr else "NA"
    # Check if a previous join request exists
    prev_request = db.session.query(company_join_approval).filter_by(member_id=user_id).first() is not None
    return jsonify({
        "user_id": user_id,
        "role" : current_user.role.name,
        "name": user.name,
        "image_name": user.avatar_image,
        "avatar_image": base_url + "/static/img_avatars/" + user.avatar_image if user.avatar_image else None,
        "company_name": company_name,
        "prev_request": prev_request,
        "test_taken": test_taken,
        "last_test_date": last_test_date,
        "personality_name": test_result.personality.name if test_result and  test_result.personality else None
    }), 200



def allowed_file(filename):
    return '.' in filename and filename.rsplit('.', 1)[1].lower() in ALLOWED_EXTENSIONS

@profile_api.route('/upload', methods=['POST'])
@login_required
def upload_file(current_user):
    from .import base_url
    if 'avatar' not in request.files:
        return jsonify({'error': 'No file part'}), 400

    file = request.files['avatar']
    
    if file.filename == '':
        return jsonify({'error': 'No selected file'}), 400

    if file and allowed_file(file.filename):
        # filename = secure_filename(file.filename)
        filename = secure_filename(file.filename)
        unique_filename = f"{uuid.uuid4().hex}_{filename}"
        file_path = os.path.join(AVATAR_UPLOAD_FOLDER, unique_filename)
        
        try:
            file.save(file_path)
            return jsonify({'filename': unique_filename, 'file_path': base_url + "static/img_avatars/" + unique_filename }), 200
        except Exception as e:
            return jsonify({'error': 'Failed to upload avatar'}), 500
    
    return jsonify({'error': 'File type not allowed'}), 400


@profile_api.route('/<int:user_id>/edit', methods=['POST'])
@login_required
def edit_profile_api(current_user, user_id):
    if current_user.id != user_id and current_user.role != MemberRole.admin:
        return jsonify({"error": "Unauthorized access"}), 403
    user = db.session.query(Member).filter_by(id=user_id).first()
    if not user:
        return jsonify({"error": "User not found"}), 404

    data = request.json
    user.name = data.get('name', user.name)
    user.date_of_birth = data.get('date_of_birth', user.date_of_birth)
    user.avatar_image = data.get('avatar_image', user.avatar_image)
    gender = Gender.get_gender_by_name(data.get('gender'))
    if gender:
        user.gender = gender
    db.session.commit()
    return jsonify({"message": "Profile updated successfully"}), 200

@profile_api.route('/changePassword/<int:user_id>', methods=['POST'])
@login_required
def change_password_api(current_user, user_id):
    if current_user.id != user_id:
        return jsonify({"error": "Unauthorized access"}), 403

    data = request.get_json(silent=True) or {}
    user = db.session.query(Member).filter_by(id=user_id).first()
    if not user:
        return jsonify({"error": "User not found"}), 404
    old_password = data.get('old_password')
    new_password = data.get('password')
    if not old_password or not new_password:
        return jsonify({"error": "Old and new passwords are required"}), 400
    if not verify_password(user.password, old_password):
        return jsonify({"error": "Old password is incorrect"}), 403
    user.password = generate_password_hash(str(new_password))
    db.session.commit()
    return jsonify({"message": "Password updated successfully"}), 200

@profile_api.route('/withdraw/<int:user_id>', methods=['DELETE'])
@login_required
def withdraw_request_api(current_user, user_id):
    if current_user.id != user_id:
        return jsonify({"error": "Unauthorized access"}), 403
    req = db.session.query(company_join_approval).filter_by(member_id=user_id).first()
    if not req:
        return jsonify({"error": "Request not found"}), 404
    db.session.delete(req)
    db.session.commit()
    return jsonify({"message": "Request withdrawn successfully"}), 200

@profile_api.route('/<int:user_id>/delete', methods=['DELETE'])
@login_required
def delete_account_api(current_user, user_id):
    if current_user.id != user_id:
        return jsonify({"error": "Unauthorized access"}), 403
    user = db.session.query(Member).filter_by(id=user_id).first()
    if not user:
        return jsonify({"error": "User not found"}), 404
    db.session.delete(user)
    db.session.commit()
    return jsonify({"message": "Account deleted successfully"}), 200
