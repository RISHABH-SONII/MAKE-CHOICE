from cof.models.model import ActiveStatus, CompanyPosition, CompanyCustomer, db
from functools import wraps
from flask import flash, abort
from flask.helpers import url_for
from flask_login import current_user
from werkzeug.utils import redirect
from .models import MemberRole


def admin_required(func):
    '''
    Modified login_required decorator to restrict access to admin
    '''
    @wraps(func)
    def check_login(*args, **kwargs):
        if current_user.role != MemberRole.admin:
            return abort(403)
        return func(*args, **kwargs)
    return check_login


def advisor_required(func):
    '''
    Modified login_required decorator to restrict access to advisor
    '''
    @wraps(func)
    def check_login(*args, **kwargs):
        if current_user.role != MemberRole.advisor:
            flash("You don't have permisison to access this resource.", "warning")
            return redirect(url_for('home.index'))
        return func(*args, **kwargs)
    return check_login

def corporate_admin_required(func):
    '''
    Modified login_required decorator to restrict access to customer
    '''
    @wraps(func)
    def check_login(*args, **kwargs):
        user = db.session.query(CompanyCustomer).filter(CompanyCustomer.id==current_user.id).first()
        # print(user)
        if current_user.role != MemberRole.company or user.position != CompanyPosition.admin:
            abort(403)
        return func(*args, **kwargs)
    return check_login


def activate_required(func):
    '''
    Modified login_required decorator to restrict access to customer
    '''
    @wraps(func)
    def check_login(*args, **kwargs):
        if current_user.active_status != ActiveStatus.ACTIVATED:
            abort(403)
        return func(*args, **kwargs)
    return check_login
