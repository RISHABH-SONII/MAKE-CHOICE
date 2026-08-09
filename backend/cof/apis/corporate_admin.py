from datetime import date , datetime
import json
from time import process_time_ns
from traceback import print_tb
from typing import final  
from dateutil import parser
import io
import csv
from operator import or_, truediv , and_
from pickle import NONE
from cof.mail_management import send_mail
from cof.utils.email_templates import team_join_approved_email

from flask.globals import current_app, request
from flask.helpers import flash, send_file, url_for
from cof.models.model import CompanyCustomer, ForumPost, Member, PersonalityCategory, PersonalityTestResult, \
    Personality, PersonalityCompatibility, company_test_results_highchart  , Company , company_join_approval
from cof.models.model import *
from flask import jsonify
from flask import Blueprint, render_template, abort, redirect
from cof.models import db
from .auth import login_required
from functools import wraps


corporate_api = Blueprint('corporate_api', __name__, url_prefix='/api/corporate/admin')


def corporate_admin_required_api(f):
    @wraps(f)
    def decorated(current_user, *args, **kwargs):
        company_user = db.session.query(CompanyCustomer).filter(
            CompanyCustomer.id == current_user.id
        ).first()
        if not company_user or company_user.position != CompanyPosition.admin:
            return jsonify({"error": "Corporate admin access required"}), 403
        return f(current_user, *args, **kwargs)
    return decorated

@corporate_api.route('/users', methods=['GET'])
@login_required
@corporate_admin_required_api
def get_users(current_user):
    """
    API to list all users of the same company as the logged-in corporate admin.
    Supports optional search by name or avatar_name.

    Query Parameters:
    - search (optional): Search term for name or avatar_name.

    Response:
    - JSON object with user details.
    """
    search = request.args.get('search', '').strip()
    
    # Get the logged-in user's company information
    company_user = db.session.query(CompanyCustomer).filter(CompanyCustomer.id == current_user.id).first()
    if not company_user:
        return jsonify({"error": "User not associated with any company."}), 404
    
    # Fetch users in the same company
    users_query = db.session.query(CompanyCustomer).filter(
        CompanyCustomer.company_id == company_user.company_id
    )
    if search:
        # Filter users by name or avatar_name if a search term is provided
        search_term = f"%{search}%"
        users_query = users_query.join(Member).filter(
            or_(
                Member.name.ilike(search_term),
                Member.avatar_name.ilike(search_term)
            )
        )
    
    users = users_query.all()
    company = db.session.query(Company).filter(Company.id == company_user.company_id).first()
    if not company:
        return jsonify({"error": "Company not found."}), 404

    # Fetch team admin's email settings
    team_admin = db.session.query(Member).filter(Member.id == current_user.id).first()
    receive_mails = team_admin.can_send_email if team_admin else False

    # Prepare the response
    users_list = []
    for user in users:
        users_list.append({
            "id": user.id,
            "name": user.member.name,
            "avatar_image": user.member.avatar_image,
            "position": "Member" if user.position.name == "employee" else user.position.name
        })

    return jsonify({
        "users": users_list,
        "company_name": company.name,
        "receive_mails": receive_mails,
        "current_user_id": current_user.id
    }), 200
    

@corporate_api.route('/pendingUsers', methods=['GET'])
@login_required
@corporate_admin_required_api
def get_pending_users(current_user):
    """
    API to list all pending user join requests for the logged-in corporate admin's company.

    Response:
    - JSON object with pending user details.
    """
    # Get the logged-in user's company information
    company_user = db.session.query(CompanyCustomer).filter(CompanyCustomer.id == current_user.id).first()
    if not company_user:
        return jsonify({"error": "User not associated with any company."}), 404
    
    # Fetch pending user requests for the same company
    pending_users = db.session.query(company_join_approval).filter(
        and_(
            company_join_approval.company_id == company_user.company_id,
            company_join_approval.approval_status == 0
        )
    ).all()

    # Prepare the list of pending users
    users_list = []
    for user in pending_users:
        member = db.session.query(Member).filter(Member.id == user.member_id).first()
        if member:
            users_list.append({
                "id": member.id,
                "name": member.name,
                "email": member.email,
                "applied_on": user.applied_on.strftime("%d-%b-%y")
            })

    # Get the company name
    company = db.session.query(Company).filter(Company.id == company_user.company_id).first()
    if not company:
        return jsonify({"error": "Company not found."}), 404

    return jsonify({
        "pending_users": users_list,
        "company_name": company.name
    }), 200
    
    
@corporate_api.route('/requestAction/<int:user_id>/<int:flag>', methods=['POST'])
@login_required
@corporate_admin_required_api
def request_action(current_user, user_id, flag):
    """
    API to approve or reject a user request to join a company.

    Parameters:
    - user_id (int): ID of the user whose request is being processed.
    - flag (int): 1 to approve, 0 to reject.

    Response:
    - JSON object indicating success or failure.
    """
    # Fetch the logged-in admin's company
    if flag not in [0, 1]:
        return jsonify({"error": "Invalid flag value. Flag should be either 0 or 1."}), 400
    company_user = db.session.query(CompanyCustomer).filter(CompanyCustomer.id == current_user.id).first()
    if not company_user:
        return jsonify({"error": "User not associated with any company."}), 404

    # Fetch the user's join request
    user_request = db.session.query(company_join_approval).filter(
        company_join_approval.member_id == user_id,
        company_join_approval.company_id == company_user.company_id,
        company_join_approval.approval_status == 0
    ).first()
    if not user_request:
        return jsonify({"error": "No pending request found for the specified user."}), 404

    # Process the request based on the flag
    if int(flag) == 1:  # Approve the request
        try:
            # Create Employee and CompanyCustomer entries
            new_employee = Employee(id=user_id, address="", phone="")
            db.session.add(new_employee)

            new_company_customer = CompanyCustomer(
                id=user_id,
                company_id=company_user.company_id,
                position=CompanyPosition.employee
            )
            db.session.add(new_company_customer)

            # Update the Member's role
            member = db.session.query(Member).filter_by(id=user_id).first()
            member.role = MemberRole.company

            # Update the approval status
            user_request.approval_status = 1
            user_request.approved_on = datetime.now()
            user_request.approved_by = current_user.id

            # Fetch company details
            company = db.session.query(Company).filter(Company.id == company_user.company_id).first()

            # Send notification email
            mail_body, mail_html = team_join_approved_email(member.name, company.name)
            send_mail(
                subject='Changing Our Futures - Account UPDATE',
                sender='admin@makechoice.org',
                recipients=[member.email],
                mail_body=mail_body,
                mail_html=mail_html
            )

        except Exception as e:
            db.session.rollback()
            return jsonify({"error": "Failed to approve request"}), 500

    else:  # Reject the request
        try:
            db.session.delete(user_request)
        except Exception as e:
            db.session.rollback()
            return jsonify({"error": "Failed to reject request"}), 500

    # Commit the changes
    db.session.commit()

    return jsonify({"message": "Request processed successfully."}), 200




@corporate_api.route('/tests', methods=['GET'])
@login_required
@corporate_admin_required_api
def get_tests(current_user):
    """
    API to fetch personality test results with search, date filters, and CSV download option.

    Query Parameters:
    - search (str): Search term for email or avatar name.
    - start_date (str): Filter start date (format: YYYY-MM-DD).
    - end_date (str): Filter end date (format: YYYY-MM-DD).
    - downcsv (bool): Flag to download results as CSV.

    Response:
    - JSON object with personality test data or a downloadable CSV file.
    """
    search = '%{}%'.format(request.args.get('search', ''))
    start_date = request.args.get('start_date')
    end_date = request.args.get('end_date')
    download = request.args.get('downcsv', False)

    # Validate date range
    if start_date and end_date and start_date > end_date:
        return jsonify({"error": "Start date must be before end date"}), 400

    # Initialize filters
    company_user = db.session.query(CompanyCustomer).filter(CompanyCustomer.id == current_user.id).first()
    if not company_user:
        return jsonify({"error": "Company user not found"}), 404

    company_customers = db.session.query(CompanyCustomer).filter(
        CompanyCustomer.company_id == company_user.company_id
    ).all()
    company_customer_ids = [customer.id for customer in company_customers]

    # Fetch tests
    if start_date and end_date:
        tests = db.session.query(PersonalityTestResult).outerjoin(CompanyCustomer).filter(
            CompanyCustomer.company_id == company_user.company_id,
            or_(CompanyCustomer.email.like(search), CompanyCustomer.avatar_name.like(search)),
            PersonalityTestResult.date_test_taken.between(start_date, end_date)
        ).order_by(PersonalityTestResult.date_test_taken.desc()).all()
    else:
        tests = db.session.query(PersonalityTestResult).all()

    # Process test data
    users_list = []
    for test in tests:
        if test.member.id in company_customer_ids:
            user_dict = {
                'test_id': test.id,
                'date': test.date_test_taken.strftime("%Y-%m-%d"),
                'email': test.member.email,
                'member_id': test.member.id,
                'avatar_name': test.member.avatar_name,
                'mood': test.mood,
                'personality_code': test.personality.code,
                'personality_name': test.personality.name,
                'personality_category': test.personality.category.name
            }
            users_list.append(user_dict)

    # Handle CSV download
    if download:
        proxy = io.StringIO()
        writer = csv.writer(proxy)
        writer.writerow([
            'Date Test Taken', 'User Email', 'User Avatar Name', 'Mood', 
            'Personality Category', 'Personality Code', 'Personality Name'
        ])
        for user in users_list:
            writer.writerow([
                user['date'], user['email'], user['avatar_name'], user['mood'], 
                user['personality_category'], user['personality_code'], user['personality_name']
            ])
        mem = io.BytesIO()
        mem.write(proxy.getvalue().encode())
        mem.seek(0)
        proxy.close()
        return send_file(
            mem, mimetype='text/csv', as_attachment=True, 
            attachment_filename='Personality_Insight.csv', cache_timeout=0
        )

    # Fetch categories for additional context
    categories = [
        {"id": category.id, "name": category.name}
        for category in db.session.query(PersonalityCategory).order_by(PersonalityCategory.id).all()
    ]

    return jsonify({
        "tests": users_list,
        "categories": categories,
        "filters": {
            "search": request.args.get('search', ''),
            "start_date": start_date,
            "end_date": end_date
        }
    })
    
    

@corporate_api.route('/compatibility/<int:user_id>', methods=['GET'])
@login_required
@corporate_admin_required_api
def get_compatibility(current_user, user_id):
    """
    API to fetch compatibility data for a user.

    Path Parameters:
    - user_id (int): The ID of the user to fetch compatibility data for.

    Response:
    - JSON object containing compatibility data, including users, dates, and scores.
    """
    # Fetch Personality Test Result
    try:
        ptr = db.session.query(PersonalityTestResult).filter(PersonalityTestResult.member_id == user_id).first()
        if not ptr:
            return jsonify({
                "users": [],
                "name": None,
                "dates": [],
                "scores": [],
                "testTaken": False
            })
        # Fetch related data
        company_user = db.session.query(CompanyCustomer).filter(CompanyCustomer.id == user_id).first()
        if not company_user:
            return jsonify({"error": "User not belogs to company"}), 404
        member = db.session.query(Member).filter(Member.id == user_id).first()

        # Compatibility data query
        compatibility_data = db.session.query(company_test_results_highchart).filter(
            or_(
                company_test_results_highchart.company_id == company_user.company_id,
                company_test_results_highchart.company_id == None
            )
        ).order_by(company_test_results_highchart.month_year.asc()).all()

        # Filter data for the specific user
        filtered_data = [
            entry for entry in compatibility_data
            if entry.person_1 == ptr.member.name or entry.person_1 is None
        ]

        # Extract unique dates
        unique_dates = list({entry.month_year for entry in filtered_data})

        # Gather users
        users = list({
            entry.person_2 for entry in filtered_data if entry.person_2 is not None
        })

        # Score calculation helper
        def find_score(date, user):
            for entry in filtered_data:
                if entry.month_year == date and entry.person_2 == user:
                    return entry.score
            return 50  # Default score if no data is found

        # Prepare scores for the heatmap
        scores = [
            [i, j, find_score(date, user)]
            for j, user in enumerate(users)
            for i, date in enumerate(unique_dates)
        ]

        # Format dates for the response
        formatted_dates = [
            parser.parse(date).strftime("%b-%y") for date in unique_dates
        ]

        return jsonify({
            "users": users,
            "name": ptr.member.name,
            "dates": formatted_dates,
            "scores": scores,
            "testTaken": True
        })
    
    except Exception as e:
        return jsonify({"error": "Failed to fetch compatibility data"}), 500   



@corporate_api.route('/posts', methods=['GET'])
@login_required
@corporate_admin_required_api
def get_posts(current_user):
    """
    API to fetch posts for the current company.

    Query Parameters:
    - search (str): A search term to filter posts by user email or avatar name.

    Response:
    - JSON object containing a list of posts.
    """
    # Fetch search query
    search = '%{}%'.format(request.args.get('search') if request.args.get('search') else '')

    # Query posts
    posts = db.session.query(ForumPost).outerjoin(CompanyCustomer).filter(
        CompanyCustomer.company_id == current_user.company_id,
        or_(
            CompanyCustomer.email.like(search),
            CompanyCustomer.avatar_name.like(search)
        )
    ).order_by(ForumPost.date_posted.desc()).all()

    # Prepare posts data
    posts_data = [
        {
            "id": post.id,
            "title": post.title,
            "content": post.content,
            "author_email": post.author.email,
            "author_name": post.author.avatar_name,
            "date_posted": post.date_posted.strftime("%Y-%m-%d %H:%M:%S")
        }
        for post in posts
    ]

    return jsonify({
        "posts": posts_data
    })
    


@corporate_api.route('/receiveMails/<int:user_id>/<int:flag>', methods=['GET'])
@login_required
@corporate_admin_required_api
def receiveMails(current_user, user_id , flag): 
    """
    API to update the email receiving preference for the current user.

    Path Parameters:
    - user_id (int): The ID of the user.
    - flag (int): 1 to enable email receiving, 0 to disable.

    Response:
    - JSON object indicating success or failure.
    """
    if current_user.id != int(user_id):
        return jsonify({"status": "Forbidden"}), 403
    
    if flag not in [0, 1]:
        return jsonify({"status": "Invalid flag value. Flag should be either 0 or 1."}), 400
    
    mem = db.session.query(Member).filter(Member.id == user_id).first()
    mem.can_send_email = flag
    db.session.commit()

    return jsonify({"status": "Done"}), 200