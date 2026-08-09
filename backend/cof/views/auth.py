#from turtle import position
from cof.avatar_util import coalesce_avatar_name_for_storage, normalize_avatar_filename
from cof.mail_management import send_mail
from cof.utils.email_templates import account_confirmation_email, password_reset_email
from datetime import datetime
from flask.globals import current_app
import geocoder
from cof.models.model import ActiveStatus, Company, CompanyCustomer, MemberIssue, Gender, MemberIp, Customer, Member, \
    MemberRole, PersonalityTestResult, CompanyPosition, db
from flask import Blueprint, render_template, redirect, request, session, flash, abort
from flask.helpers import url_for
from urllib.parse import urlparse
from flask_login.utils import login_required, login_user, logout_user
import sqlalchemy
from sqlalchemy.exc import OperationalError
from itsdangerous import URLSafeSerializer as Serializer
from requests import post

auth = Blueprint('auth', __name__)


def is_human(captcha_response):
    captcha_secret_key = '6Le3Jm0aAAAAAB6eWvYQU4YNhX3RH1LubgdDZytx'
    payload = {'secret': captcha_secret_key, 'response': captcha_response}
    res = post('https://www.google.com/recaptcha/api/siteverify', payload)
    return res.json()['success']


_WEEKLY_TEST_CONF = '/var/www/logs/maintenance/verify_sites/login_credentials.conf'


def _weekly_test_config():
    out = {}
    try:
        with open(_WEEKLY_TEST_CONF, encoding='utf-8') as fh:
            for line in fh:
                line = line.strip()
                if not line or line.startswith('#'):
                    continue
                key, _, value = line.partition('|')
                if key:
                    out[key.strip()] = value.strip()
    except OSError:
        pass
    return out


def weekly_test_login_allowed(email):
    """Allow automated weekly tests to skip reCAPTCHA for the dedicated test account."""
    cfg = _weekly_test_config()
    test_email = cfg.get('makechoice_email', 'weekly-test@makechoice.test')
    test_key = cfg.get('weekly_test_key', '')
    if not test_key or (email or '').strip().lower() != test_email.lower():
        return False
    return request.headers.get('X-Weekly-Test-Key') == test_key


'''Handle login request from the user'''


@auth.route('/login', methods=['GET', 'POST'])
def login():
    if request.method in ('GET', 'HEAD'):
        return render_template('auth/login.html')
    elif request.method == 'POST':
        try:
            email = request.form['email']
            password = request.form['password']
            remember = True if request.form.get('remember') else False
            member = db.session.query(Member).filter(
                Member.email == email, Member.password == password).first()
            captcha_response = request.form.get('g-recaptcha-response')
            if not is_human(captcha_response) and not weekly_test_login_allowed(email):
                flash('Your captcha verification failed, Please try again!', 'danger')
                return redirect(url_for('auth.login'))
            if member is None:
                flash('Your login/password is not valid, please try again', 'danger')
                return redirect(url_for('auth.login'))
            elif member.active_status == ActiveStatus.NEW:
                flash('Please check your email to activate your account.', 'info')
                return redirect(url_for('auth.login'))
            
            elif member.active_status == ActiveStatus.BANNED:
                flash("We are sorry to inform you that you account has been temporarily banned due to unusual activity in past.", 'danger')
                flash("Contact admin@makechoice.org to reactivate your account.", 'danger')
                return redirect(url_for('auth.login'))

            # Check if the user has logged in with any ip addresses before
            ip = request.environ['REMOTE_ADDR']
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

            # Respect 'next' redirect from login_required (e.g. from email links)
            next_page = request.args.get('next')
            if next_page:
                parsed = urlparse(next_page)
                if parsed.path and (not parsed.netloc or parsed.netloc == 'www.makechoice.org'):
                    return redirect(next_page)

            company_admin = db.session.query(CompanyCustomer).filter(CompanyCustomer.id==member.id, CompanyCustomer.position==CompanyPosition.admin).first()
            print(company_admin)
            # Dispatch the user dashboard
            if member.role == MemberRole.admin:
                return redirect(url_for('admin.users'))
            elif company_admin:
                return redirect(url_for('corporate.users'))
            else:
                if len(member.test_results) == 0 or check_member_availability(member):
                    return redirect(url_for('test.index'))
                unsolve_issue = db.session.query(MemberIssue).filter(
                    MemberIssue.member_id == member.id, MemberIssue.is_solved == False).first()
                if unsolve_issue is not None:
                    return redirect(url_for('ist.index'))
                return redirect(url_for('forum.index'))
        except OperationalError:
            db.session.rollback()
            db.session.remove()
            flash('Login is temporarily unavailable due to a database connection issue. Please try again in a minute.', 'danger')
            return redirect(url_for('auth.login'))
        except Exception:
            db.session.rollback()
            flash('Unexpected login error. Please try again.', 'danger')
            return redirect(url_for('auth.login'))

    return redirect(url_for('auth.login'))


'''Handle the register request from the user'''


@auth.route('/register', methods=['GET', 'POST'])
def register():
    if request.method in ('GET', 'HEAD'):
        try:
            if request.args.get('employee'):
                companies = db.session.query(Company).order_by(Company.name).all()
                return render_template('auth/register.html', for_employee=True, companies=companies)
            return render_template('auth/register.html')
        except OperationalError:
            db.session.rollback()
            db.session.remove()
            flash('Sign-up is temporarily unavailable due to a database connection issue. Please try again in a minute.', 'danger')
            return redirect(url_for('auth.login'))
    elif request.method == 'POST':
        new_user = None
        try:
            captcha_response = request.form.get('g-recaptcha-response')
            if not is_human(captcha_response):
                flash('Your captcha verification failed , try again!', 'danger')
                return redirect(url_for('auth.register'))
            company_id = request.form.get('company')
            email = request.form['email']
            password = request.form['password']
            name = request.form['name']
            date_of_birth = request.form['date_of_birth']
            avatar_name = coalesce_avatar_name_for_storage(
                name, request.form.get('avatar_name')
            )
            avatar_image = normalize_avatar_filename(request.form['avatar_image'])
            gender = Gender.get_gender_by_name(request.form.get('gender'))

            if gender is None:
                gender = Gender.other
            g = geocoder.ip(request.environ['REMOTE_ADDR'])

            if request.form.get('company'):
                company_id = request.form.get('company')
                new_user = Customer(email=email, password=password, name=name, date_of_birth=date_of_birth,
                                           avatar_name=avatar_name, avatar_image=avatar_image, gender=gender,
                                           role=MemberRole.company, latitude=g.lat, longitude=g.lng,
                                           country=g.country)
                
                db.session.add(new_user)
                db.session.commit()
                new_user_id = db.session.query(Member).order_by(Member.id.desc()).first()
                new_company_customer = CompanyCustomer(id=new_user_id.id, company_id=company_id)
                db.session.add(new_company_customer)
                db.session.commit()
            else:
                new_user = Customer(email=email, password=password, name=name, date_of_birth=date_of_birth,
                                    avatar_name=avatar_name, avatar_image=avatar_image, gender=gender,
                                    role=MemberRole.customer, latitude=g.lat, longitude=g.lng, country=g.country)

            # Save new customer to the database if the account doesn't exist
                db.session.add(new_user)
                db.session.commit()

            #  Send the confirmation email to the new user
            s = Serializer(current_app.secret_key)
            token = s.dumps({"email": email})
            confirmation_url = url_for('auth.validate_email', token=str(token), _external=True)
            mail_body, mail_html = account_confirmation_email(name, confirmation_url)
            send_mail(subject='Changing Our Futures - Account Confirmation Link',
                      sender='admin@makechoice.org', recipients=[email], cc=[''], mail_body=mail_body,
                      mail_html=mail_html)
        except sqlalchemy.exc.IntegrityError:
            db.session.rollback()
            flash('Email is already existed', 'danger')
            if request.form.get('company'):
                return redirect(url_for('auth.register', employee=True))
            else:
                return redirect(url_for('auth.register'))
        except OperationalError:
            db.session.rollback()
            db.session.remove()
            flash('Sign-up is temporarily unavailable due to a database connection issue. Please try again in a minute.', 'danger')
            if request.form.get('company'):
                return redirect(url_for('auth.register', employee=True))
            return redirect(url_for('auth.register'))
        except Exception as e:
            db.session.rollback()
            if new_user is not None:
                try:
                    db.session.delete(new_user)
                    db.session.commit()
                except Exception:
                    db.session.rollback()
            print(e)
            flash('Our email sender has some errors. We are trying to fix it. Please try again later', 'danger')
            if request.form.get('company'):
                return redirect(url_for('auth.register', employee=True))
            else:
                return redirect(url_for('auth.register'))
        flash('Your activation link has been sent to your email. Please check your email to activate your account',
              'info')
        return redirect(url_for('auth.login'))

    return redirect(url_for('auth.register'))


@auth.route('/logout')
@login_required
def logout():
    '''Clear all the information in the session and return user to the home page'''
    logout_user()
    return redirect(url_for('home.index'))


@auth.route('/forgot-password', methods=['GET', 'POST'])
def forgot_password():
    if request.method in ('GET', 'HEAD'):
        return render_template('auth/forgot-password.html')
    elif request.method == 'POST':
        try:
            email = request.form.get('email')
            member = db.session.query(Member).filter(Member.email == email).first()
            if member is None:
                flash('Invalid or Unregistered Account', 'danger')
                return redirect(url_for('auth.forgot_password'))
            else:
                s = Serializer(current_app.secret_key)
                token = s.dumps({"email": email})
                reset_url = url_for('auth.reset_password', token=str(token), _external=True)
                mail_body, mail_html = password_reset_email(reset_url)
                send_mail(subject='Changing Our Futures - Account Password Change Link',
                          mail_body=mail_body, mail_html=mail_html, sender='admin@makechoice.org',
                          recipients=[email])
                return render_template('auth/forgot-password.html', success=True)
        except OperationalError:
            db.session.rollback()
            db.session.remove()
            flash('Password reset is temporarily unavailable due to a database connection issue. Please try again shortly.', 'danger')
            return redirect(url_for('auth.forgot_password'))
        except Exception:
            db.session.rollback()
            flash('Unable to process password reset right now. Please try again later.', 'danger')
            return redirect(url_for('auth.forgot_password'))

    return redirect(url_for('auth.forgot_password'))


@auth.route("/forgot-password/<token>", methods=['GET', 'POST'])
def reset_password(token):
    s = Serializer(current_app.secret_key)
    try:
        email = s.loads(token).get('email')
        member = db.session.query(Member).filter(Member.email == email).first()
        if request.method == 'GET':
            if member is None:
                abort(404)
            return render_template('auth/reset-password.html', token=token)
        elif request.method == 'POST':
            if member is None:
                abort(400)
            new_password = request.form.get('password')
            member.password = new_password
            db.session.commit()
            flash('Your password has been reset. Please log in to continue', 'info')
            return redirect(url_for('auth.login'))
    except OperationalError:
        db.session.rollback()
        db.session.remove()
        flash('Password reset is temporarily unavailable due to a database connection issue. Please try again shortly.', 'danger')
        return redirect(url_for('auth.forgot_password'))
    except Exception:
        abort(404)


@auth.route('/validate/<token>')
def validate_email(token):
    s = Serializer(current_app.secret_key)
    try:
        email = s.loads(token).get('email')

        # Update the member status in the database if the member exists and is not banned
        member = db.session.query(Member).filter(Member.email == email).first()
        if member is None:
            abort(404)
        elif member.active_status == ActiveStatus.BANNED: 
            abort(400)
        elif member.active_status == ActiveStatus.ACTIVATED:
            flash('Your account was already activated. Please log in to continue', 'info')
            return redirect(url_for('auth.login'))
        else:
            member.active_status = ActiveStatus.ACTIVATED
            db.session.commit()
        flash('Your account has been activated successfully. Please log in to continue', 'info')
        return redirect(url_for('auth.login'))
    except OperationalError:
        db.session.rollback()
        db.session.remove()
        flash('Account activation is temporarily unavailable due to a database connection issue. Please try again shortly.', 'danger')
        return redirect(url_for('auth.login'))
    except Exception:
        abort(404)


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
