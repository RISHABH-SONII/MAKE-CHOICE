import os
import uuid
from flask.globals import request
from flask.helpers import flash
import sqlalchemy
from cof.models.model import Company, MemberRole
from flask import Blueprint, abort, redirect, url_for
from flask.templating import render_template
from flask_login import login_required, current_user
from cof.decorators import admin_required
from cof.models import db

company = Blueprint('company', __name__, url_prefix='/companies')

root_dir = os.path.dirname(os.path.dirname(__file__))
static_dir = os.path.join(root_dir, 'static')
LOGO_UPLOAD_FOLDER = os.path.join(static_dir, 'img_company_logos')
ALLOWED_EXTENSIONS = {'png', 'jpg', 'jpeg', 'gif'}

def allowed_file(filename):
    return '.' in filename and filename.rsplit('.', 1)[1].lower() in ALLOWED_EXTENSIONS

@company.route('/')
@login_required
@admin_required
def index():
    companies = db.session.query(Company).order_by(Company.name).all()
    return render_template('company/index.html', companies=companies)


@company.route('/new', methods=['GET', 'POST'])
@login_required
@admin_required
def new():
    if request.method == 'GET':
        return render_template('company/new.html')
    elif request.method == 'POST':
        name = request.form.get('name')
        description = request.form.get('description')

        # Save company logo on the server
        logo = None
        if 'logo' in request.files:
            logo = request.files.get('logo')
            if logo and logo.filename != '' and allowed_file(logo.filename):
                filename = uuid.uuid4().hex + '.' + logo.filename.rsplit('.')[-1].lower()
                logo.save(os.path.join(LOGO_UPLOAD_FOLDER, filename))
                logo = filename
        
        # Save company to the database
        company = Company(name=name, description=description, logo=logo)
        try:
            db.session.add(company)
            db.session.commit()
        except sqlalchemy.exc.IntegrityError:
            db.session.rollback()
            flash('The company name has existed')
            return redirect(url_for('company.new'))
        return redirect(url_for('company.index'))


@company.route('/<company_id>')
def display_company(company_id):
    company = db.session.query(Company).filter(
        Company.id == company_id).first()
    if company is None:
        abort(404)

    # Ony the admin can edit the company information
    can_edit = current_user.role == MemberRole.admin
    return render_template('company/company.html', company=company, can_edit=can_edit)


@company.route('/<company_id>/edit', methods=['GET', 'POST'])
@login_required
@admin_required
def edit(company_id):
    company = db.session.query(Company).filter(
        Company.id == company_id).first()
    if company is None:
        abort(404)
    if request.method == 'GET':
        return render_template('company/edit.html', company=company)
    elif request.method == 'POST':
        name = request.form.get('name')
        description = request.form.get('description')
        company.name = name
        company.description = description
        if 'logo' in request.files:
            logo = request.files.get('logo')
            if logo and logo.filename != '' and allowed_file(logo.filename):
                old_filename = company.logo
                filename = uuid.uuid4().hex + '.' + logo.filename.rsplit('.')[-1].lower()
                logo.save(os.path.join(LOGO_UPLOAD_FOLDER, filename))
                company.logo = filename
                if old_filename:
                    os.remove(os.path.join(LOGO_UPLOAD_FOLDER, old_filename))
        try:
            db.session.commit()
        except sqlalchemy.exc.IntegrityError:
            db.session.rollback()
            flash('The company name has existed')
            return redirect(url_for('company.edit'))
        return redirect(url_for('company.display_company', company_id=company_id))


@company.route('/<company_id>/delete')
@login_required
@admin_required
def delete(company_id):
    company = db.session.query(Company).filter(
        Company.id == company_id).first()
    if company is None:
        abort(404)
    db.session.delete(company)
    db.session.commit()
    return redirect(url_for('company.index'))
