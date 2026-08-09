from flask import Blueprint, request, jsonify , current_app# type: ignore
from flask_login import login_user # type: ignore
from cof.mail_management import send_mail
from datetime import datetime
from sqlalchemy.exc import IntegrityError # type: ignore
from cof.models.model import ActiveStatus, Company, CompanyCustomer, MemberIssue, Gender, MemberIp, Customer, Member, \
MemberRole, PersonalityTestResult, CompanyPosition, db
from itsdangerous import URLSafeSerializer as Serializer
from flask.helpers import url_for
from functools import wraps
from datetime import datetime, timedelta, timezone
import jwt
import geocoder # type: ignore
from werkzeug.security import check_password_hash, generate_password_hash

auth_api = Blueprint('auth_api', __name__, url_prefix='/api/auth')


def _is_hashed_password(password_value):
    if not password_value:
        return False
    return password_value.startswith("pbkdf2:") or password_value.startswith("scrypt:")


def verify_password(stored_password, candidate_password):
    if stored_password is None:
        return False
    if _is_hashed_password(stored_password):
        return check_password_hash(stored_password, str(candidate_password))
    # Legacy unmigrated accounts: still stored in plaintext. Use a constant-time
    # comparison to avoid a timing side-channel; login_api rehashes on next
    # successful login (see auth.py login_api), so this path shrinks over time.
    import hmac
    return hmac.compare_digest(str(stored_password), str(candidate_password))


def login_required(f):
    @wraps(f)
    def decorated_function(*args, **kwargs):
        token = (
            request.headers.get('Authorization') or
            request.headers.get('authorization') or
            request.headers.get('X-Access-Token') or
            request.headers.get('x-access-token') or
            request.headers.get('X-Authorization') or
            request.environ.get('HTTP_AUTHORIZATION') or
            request.environ.get('HTTP_X_ACCESS_TOKEN') or
            request.environ.get('REDIRECT_HTTP_AUTHORIZATION') or
            request.environ.get('REDIRECT_REDIRECT_HTTP_AUTHORIZATION') or
            request.args.get('token')
        )
        if not token:
            return jsonify({"msg": "Token is missing!"}), 401

        token = token.strip()
        if " " in token:
            token_parts = token.split(" ")
            if len(token_parts) != 2:
                return jsonify({"msg": "Invalid token!"}), 401
            token = token_parts[1]  # Remove "Bearer "

        try:
            # Decode the token using the secret key
            secret_key = current_app.config.get('SECRET_KEY') or current_app.secret_key
            data = jwt.decode(token, secret_key, algorithms=['HS256'])
            current_user = db.session.query(Member).filter(Member.email == data['email']).first()
        except jwt.ExpiredSignatureError:
            return jsonify({"msg": "Token has expired!"}), 401
        except jwt.InvalidTokenError:
            return jsonify({"msg": "Invalid token!"}), 401

        if current_user is None:
            return jsonify({"msg": "User not found!"}), 401

        return f(current_user, *args, **kwargs)

    return decorated_function


def check_member_availability(user):
    # Get the latest test (the last item in the array)
    test_results = db.session.query(PersonalityTestResult).filter(PersonalityTestResult.member_id == user.id).order_by(
        PersonalityTestResult.date_test_taken).all()
    if len(test_results) > 0:
        latest_test = test_results[-1]
        delta_time = datetime.now().date() - latest_test.date_test_taken.date()
        if delta_time.days < 30:
            return False
    return True





@auth_api.route('/login', methods=['POST'])
def login():
    try:
        # Parse JSON body
        data = request.get_json(silent=True)
        if data is None:
            return jsonify({'message': 'Invalid or missing JSON body'}), 400

        email = data.get('email')
        password = data.get('password')
        remember = data.get('remember', False)

        # Validate required fields
        if not email or not password:
            return jsonify({'message': 'Email and password are required'}), 400

        member = db.session.query(Member).filter(Member.email == email).first()
        if member is None or not verify_password(member.password, password):
            return jsonify({'message': 'Invalid login credentials'}), 401

        if not _is_hashed_password(member.password):
            member.password = generate_password_hash(str(password))
        
        if member.active_status == ActiveStatus.NEW:
            return jsonify({'message': 'Please check your email to activate your account.'}), 403

        if member.active_status == ActiveStatus.BANNED:
            return jsonify({
                'message': "Your account has been temporarily banned due to unusual activity.",
                'contact': "Contact admin@makechoice.org to reactivate your account."
            }), 403

        # Check if the user has logged in with any IP addresses before
        ip = request.environ.get('REMOTE_ADDR')
        member_ip = db.session.query(MemberIp).filter(
            MemberIp.member_id == member.id, MemberIp.ip == ip).first()

        if member_ip is None:
            new_ip = MemberIp(member_id=member.id, ip=ip)
            db.session.add(new_ip)
        else:
            member_ip.lastLogin = datetime.now()
            db.session.add(member_ip)

        db.session.commit()

        # Log the user in
        login_user(member, remember=remember)

        # Check if the member is a company admin
        company_admin = db.session.query(CompanyCustomer).filter(
            CompanyCustomer.id == member.id, 
            CompanyCustomer.position == CompanyPosition.admin
        ).first()
        
        expiration_time = int((datetime.now(timezone.utc) + timedelta(days=365)).timestamp())
        secret_key = current_app.config.get('SECRET_KEY') or current_app.secret_key

        access_token = jwt.encode({
            'email': email,
            'exp': expiration_time
        }, secret_key, algorithm='HS256')

        if member.role == MemberRole.admin:
            return jsonify({'message': 'Logged in as admin', "access_token": access_token, "id": member.id, "name": member.name, "email": member.email}), 200
        elif company_admin:
            return jsonify({'message': 'Logged in as company admin', "access_token": access_token, "id": member.id, "name": member.name, "email": member.email}), 200
        else:
            return jsonify({'message': 'Logged in successfully', "access_token": access_token, "id": member.id, "name": member.name, "email": member.email}), 200

    except IntegrityError as e:
        db.session.rollback()
        print(f"[LOGIN] Database integrity error: {e}")
        return jsonify({'message': 'A database error occurred. Please try again.'}), 500

    except Exception as e:
        db.session.rollback()
        print(f"[LOGIN] Unexpected error: {e}")
        return jsonify({'message': 'Internal server error. Please try again later.'}), 500

@auth_api.route('/resend-activation-link', methods=['POST'])
def resend_activation_link():
    data = request.get_json(silent=True) or {}
    try:
        
        email = data.get('email')
        if not email:
            return jsonify({'message': 'Email is required'}), 400
        member = db.session.query(Member).filter(Member.email == email).first()
        if member is None:
            return jsonify({'message': 'Member not found'}), 404
        s = Serializer(current_app.secret_key)
        token = s.dumps({"email": email})
        mail_html = ""
        mail_body = ("\r\n Welcome to MakeChoice.org\r\n\r\nPlease use this link to activate your account\r\n" +
                        url_for('auth.validate_email', token=str(token), _external=True))
        send_mail(subject='Changing Our Futures - Account Confirmation Link',
                    sender='admin@makechoice.org', recipients=[email], cc=[''], mail_body=mail_body,
                    mail_html=mail_html)
        return jsonify({'message': 'Activation link sent successfully'}), 200
    except Exception as e:
        print(e)
        return jsonify({'message': 'Unable to send activation link right now.', 'status': 'error'}), 500

@auth_api.route('/register', methods=['POST'])
def register():
    data = request.get_json(silent=True) or {}
    company_id = data.get('company')
    email = data.get('email')
    if email:
        existing_member = db.session.query(Member).filter(Member.email == email).first()
        if existing_member:
            return jsonify({
                "message": "Email address already exists.",
                "status": "error"
            }), 409

    password = data.get('password')
    name = data.get('name')
    date_of_birth = data.get('date_of_birth','2000-01-01')
    avatar_name = data.get('avatar_name', 'default_avatar_name')
    avatar_image = data.get('avatar_image', 'avatars (0).png')
    gender = Gender.get_gender_by_name(data.get('gender'))
    if gender is None:
        gender = Gender.other

    hashed_password = generate_password_hash(str(password)) if password else None
    remote_addr = request.environ.get('REMOTE_ADDR', '')
    g = geocoder.ip(remote_addr) if remote_addr else None

    try:
        if company_id:
            # Creating a new user with company role
            new_user = Customer(
                email=email, password=hashed_password, name=name, date_of_birth=date_of_birth,
                avatar_name=avatar_name, avatar_image=avatar_image, gender=gender,
                role=MemberRole.company, latitude=(g.lat if g else 0) or 0, longitude=(g.lng if g else 0) or 0, country=(g.country if g else "") or ""
            )
            db.session.add(new_user)
            db.session.commit()

            # Associate new user with company
            new_user_id = db.session.query(Customer).order_by(Customer.id.desc()).first().id
            new_company_customer = CompanyCustomer(id=new_user_id, company_id=company_id)
            db.session.add(new_company_customer)
            db.session.commit()
        else:
            # Creating a new user without company role
            new_user = Customer(
                email=email, password=hashed_password, name=name, date_of_birth=date_of_birth,
                avatar_name=avatar_name, avatar_image=avatar_image, gender=gender,
                role=MemberRole.customer, latitude=(g.lat if g else 0) or 0, longitude=(g.lng if g else 0) or 0, country=(g.country if g else "") or ""
            )
            db.session.add(new_user)
            db.session.commit()

        # Generating email confirmation token
        s = Serializer(current_app.secret_key)
        token = s.dumps({"email": email})
        mail_html = ""
        mail_body = (
                        "Hello " + name + " ,\r\n Welcome to MakeChoice.org\r\n\r\nPlease use this link to activate your account\r\n" +
                        url_for('auth.validate_email', token=str(token), _external=True))
        send_mail(subject='Changing Our Futures - Account Confirmation Link',
                      sender='admin@makechoice.org', recipients=[email], cc=[''], mail_body=mail_body,
                      mail_html=mail_html)

    except IntegrityError as e:
        print(e)
        db.session.rollback()
        return jsonify({
            "message": "Database error while creating account.",
            "status": "error"
        }), 409
    
    except Exception as e:
        db.session.rollback()
        print(e)
        return jsonify({"message": "Internal server error. Please try again later.", "status": "error"}), 200

    return jsonify({"message": "Activation link sent to your email. Please check your email.", "status": "success"}), 200



@auth_api.route('/forgot-password', methods=['POST'])
def forgot_password():
    data = request.get_json(silent=True) or {}
    email = data.get('email')
    member = db.session.query(Member).filter(Member.email == email).first()

    if member is not None:
        s = Serializer(current_app.secret_key)
        token = s.dumps({"email": email})
        mail_html = ""
        reset_url = url_for('auth.reset_password', token=str(token), _external=True)
        mail_body = f"Reset your password: {reset_url}"
        send_mail(subject='Changing Our Futures - Account Password Change Link',
                    mail_body=mail_body, mail_html=mail_html, sender='admin@makechoice.org',
                    recipients=[email])

    # Always return the same response whether or not the account exists, so this
    # endpoint can't be used to enumerate registered emails. The Flutter client
    # matches this exact message string to detect success, so keep it unchanged.
    return jsonify({'message': 'Password reset link sent to your email'}), 200