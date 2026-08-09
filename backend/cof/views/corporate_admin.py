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
from flask_login import current_user, login_required
from cof.decorators import corporate_admin_required

corporate = Blueprint('corporate', __name__, url_prefix='/corporate-admin')


@corporate.route('/users')
@login_required
@corporate_admin_required
def users():
    search = request.args.get('search')
    
    company_user = db.session.query(CompanyCustomer).filter(CompanyCustomer.id == current_user.id).first()
    users_list = []
    # users = db.session.query(CompanyCustomer).filter(CompanyCustomer.company_id == company_user.company_id, or_(CompanyCustomer.member.email.like(search), CompanyCustomer.member.avatar_name.like(search))).order_by(CompanyCustomer.id).all()
    users = db.session.query(CompanyCustomer).filter(CompanyCustomer.company_id == company_user.company_id).all()
    companyName = db.session.query(Company).filter(Company.id == company_user.company_id).first()
    
    
    teamAdmin = db.session.query(Member).filter(Member.id == current_user.id).first() 
    receiveMails = teamAdmin.can_send_email 
   
    for user in users:
        user_dict = {}
        user_dict['id'] = user.id
        user_dict['name'] = user.member.name
        user_dict['avatar_image'] = user.member.avatar_image
        user_dict['position'] = "Member" if user.position.name == "employee" else user.position.name   
        users_list.append(user_dict)
    if search:
        final_list = []
        search = search.capitalize() 
        for i, dic in enumerate(users_list):
            if dic["avatar_name"] == search or dic["name"] == search:
                final_list.append(users_list[i])
                 
        return render_template('corporate-admin/users.html', users_list=final_list , companyName = companyName.name , receiveMails=receiveMails , user_id=current_user.id)

     
    return render_template('corporate-admin/users.html', users_list=users_list , companyName = companyName.name , receiveMails=receiveMails , user_id=current_user.id)


@corporate.route('/pendingUsers')
@login_required
@corporate_admin_required
def pendingUsers():
    company_user = db.session.query(CompanyCustomer).filter(CompanyCustomer.id == current_user.id).first()
    users_list = []
    users = db.session.query(company_join_approval).filter(and_(company_join_approval.company_id == company_user.company_id, company_join_approval.approval_status == 0)).all() 
    for user in users:
        mem = db.session.query(Member).filter(Member.id == user.member_id).first() 
        user_dict = {}
        user_dict['id'] = mem.id
        user_dict['name'] = mem.name
        user_dict['email'] = mem.email
        user_dict['applied_on'] = user.applied_on.strftime("%d-%b-%y")
        users_list.append(user_dict) 
    companyName = db.session.query(Company).filter(Company.id == company_user.company_id).first()
    return render_template('corporate-admin/pendingReqs.html', users_list=users_list , company_name = companyName.name)

@corporate.route('/requestAction/<int:user_id>/<int:flag>')
@login_required
@corporate_admin_required
def requestAction(user_id , flag):
    company_user = db.session.query(CompanyCustomer).filter(CompanyCustomer.id == current_user.id).first()
    # users_list = []
    user = db.session.query(company_join_approval).filter(company_join_approval.member_id == user_id , and_(company_join_approval.company_id == company_user.company_id, company_join_approval.approval_status == 0)).first() 
    # print(user.approved_on) 
    # print(user.approved_by) 
    
    if int(flag): 
        newEmp = Employee(id = user_id , address = "" , phone = "") 
        db.session.add(newEmp)
        newCC = CompanyCustomer(id = user_id , company_id = company_user.company_id , position = CompanyPosition.employee )
        db.session.add(newCC) 
        mem = db.session.query(Member).filter_by(id = user_id).first()
        mem.role = MemberRole.company
        
        user.approval_status = 1 
        user.approved_on = datetime.now() 
        user.approved_by = current_user.id 
        
        company = db.session.query(Company).filter(Company.id == company_user.company_id).first()


        mail_body, mail_html = team_join_approved_email(mem.name, company.name)
        send_mail(subject='Changing Our Futures - Account UPDATE',
                  sender='admin@makechoice.org', recipients=[mem.email], cc=[''], mail_body=mail_body,
                  mail_html=mail_html)
    else : 
        db.session.delete(user)
    db.session.commit()

     
    return redirect(url_for('corporate.users'))




@corporate.route('/tests')
@login_required
@corporate_admin_required
def tests():
     
    search = '%{}%'.format(request.args.get('search') if request.args.get('search') else '%')
    start_date = request.args.get('start_date')
    end_date = request.args.get('end_date')
    download = request.args.get('downcsv')
    if start_date and end_date and start_date > end_date:
        flash('Start date must be before end date', 'danger')
        return redirect(request.path)
    if start_date and end_date:
        tests = db.session.query(PersonalityTestResult).outerjoin(CompanyCustomer).filter(
            CompanyCustomer.company_id == current_user.company_id,
            or_(CompanyCustomer.email.like(search), CompanyCustomer.avatar_name.like(search)),
            PersonalityTestResult.date_test_taken.between(start_date, end_date)).order_by(
            PersonalityTestResult.date_test_taken.desc()).all()
    else:
        # tests = db.session.query(PersonalityTestResult).outerjoin(CompanyCustomer).filter(CompanyCustomer.company_id == current_user.company_id, or_(CompanyCustomer.email.like(search), CompanyCustomer.avatar_name.like(search))).order_by(PersonalityTestResult.date_test_taken.desc()).all()
        company_user = db.session.query(CompanyCustomer).filter(CompanyCustomer.id == current_user.id).first()
        company_customers = db.session.query(CompanyCustomer).filter(
            CompanyCustomer.company_id == company_user.company_id).all()
        company_customer_ids = []
        for company_customer in company_customers:
            company_customer_ids.append(company_customer.id)
        # print(company_customer_ids)
        tests = db.session.query(PersonalityTestResult).all()
        # print(tests)
        users_list = []

        for test in tests:
            user_dict = {}
            # print(test.member.id)
            if test.member.id in company_customer_ids :
                # print("test.member.id" , type(test.member.id))
                user_dict['test_id'] = test.id
                user_dict['date'] = test.date_test_taken
                user_dict['email'] = test.member.email
                user_dict['member_id'] = test.member.id
                user_dict['avatar_name'] = test.member.avatar_name
                user_dict['mood'] = test.mood
                user_dict['personality_code'] = test.personality.code
                user_dict['personality_name'] = test.personality.name
                user_dict['personality_cat_name'] = test.personality.category.name
                # if(user_dict["member_id"] == int(request.args.get("user_id"))) : 
                #     users_list.append(user_dict)
        # print(len(users_list))

        

    categories = db.session.query(PersonalityCategory).order_by(PersonalityCategory.id).all()
    if download:
        proxy = io.StringIO()
        writer = csv.writer(proxy)
        writer.writerow(
            ['Date Test Taken', 'User Email', 'User Name', 'User Avatar Name', 'Mood', 'Personality Category',
             'Personality Code', 'Personality Name'])
        for test in tests:
            writer.writerow([test.date_test_taken.strftime("%m-%d-%Y"), test.member.email, test.member.name,
                             test.member.avatar_name, test.mood, test.personality.category.name, test.personality.code,
                             test.personality.name])
        mem = io.BytesIO()
        mem.write(proxy.getvalue().encode())
        mem.seek(0)
        proxy.close()
        return send_file(mem, mimetype='text/csv', as_attachment=True, attachment_filename='Personality Insight.csv',
                         cache_timeout=0)
    return render_template('corporate-admin/tests.html', 
                            tests=tests, categories=categories, users_list=users_list , 
                            user_name = request.args.get("user_name")
                        )


@corporate.route('/compatibilty/<int:user_id>')
@login_required
@corporate_admin_required
def compatibility(user_id):

    ptr = db.session.query(PersonalityTestResult).filter(PersonalityTestResult.member_id == user_id).first()
    company_user = db.session.query(CompanyCustomer).filter(CompanyCustomer.id == user_id).first()
    name = db.session.query(Member).filter(Member.id == user_id).first()
    # print("ptr.member.name" , ptr.member.name)
    if(ptr == None) : 
         
        return render_template('corporate-admin/compatibility.html', users=[], ptrN=name.name, dates=[], color_array=[] , testTaken = False)

    # print("company_user.company_id" , company_user.company_id)

    compact = db.session.query(company_test_results_highchart).filter(or_(company_test_results_highchart.company_id == company_user.company_id , company_test_results_highchart.company_id == None) ).order_by(company_test_results_highchart.month_year.asc()).all()   
    #compact = db.session.query(company_test_results_highchart).order_by(company_test_results_highchart.month_year.asc()).all()   
    # print("len(compact)" , len(compact))

    compact_final = []
    
    for all in compact : 
        if(all.person_1 == ptr.member.name or all.person_1 == None ) : 
            compact_final.append(all)
    # print("len(compact_final)" , len(compact_final))
    
    dates = [] 
    for entry in compact_final:
            if entry.month_year not in dates:
                dates.append(entry.month_year)

    arr = []
    for i in compact : 
        temp = [] 
        temp.append(i.person_1)
        temp.append(i.person_2)
        temp.append(i.score)
        temp.append(i.company_id)
        temp.append(i.month_year)
        arr.append(temp)
    # print( "arr", arr)

    # arr1 = []
    # for i in compact_final : 
    #     temp = [] 
    #     temp.append(i.person_1)
    #     temp.append(i.person_2)
    #     temp.append(i.score)
    #     temp.append(i.company_id)
    #     temp.append(i.month_year)
    #     arr1.append(temp)
    # print( "arr", arr1)

    users = [] 
    for entry in compact_final:
            if entry.person_2 not in users and entry.person_2 != None  :
                users.append(entry.person_2)
    
    def find(date , user):
        for entry in compact_final : 
            if(entry.month_year == date and entry.person_2 == user) : 
                return entry.score
        return 50

    ans = []
    for j in range(len(users)):
        for i in range(len(dates)): 
            ans.append([i , j , find(dates[i] , users[j])])

    size = len(dates)
    for i in range(size) : 
        dates.append(parser.parse(dates[0]).strftime("%b-%y"))
        dates.pop(0)

    # print("dates" , dates)
    # print("ans: " , ans)
    # print("users", users)

    return render_template('corporate-admin/compatibility.html', users=users, ptrN=ptr.member.name, dates=dates, color_array=ans , testTaken = True)


@corporate.route('/posts')
@login_required
@corporate_admin_required
def posts():
    search = '%{}%'.format(request.args.get('search') if request.args.get('search') else '%')
    posts = db.session.query(ForumPost).outerjoin(CompanyCustomer).filter(
        CompanyCustomer.company_id == current_user.company_id,
        or_(CompanyCustomer.email.like(search), CompanyCustomer.avatar_name.like(search))).order_by(
        ForumPost.date_posted.desc()).all()
    return render_template('corporate-admin/posts.html', posts=posts)


@corporate.route('/receiveMails/<int:user_id>/<int:flag>')
@login_required
@corporate_admin_required
def receiveMails(user_id , flag): 
    
    if(current_user.id != int(user_id)) : return  jsonify({"code" : 403 , "status":"Forbidden" }) 
    
    mem = db.session.query(Member).filter(Member.id == user_id).first()
    mem.can_send_email = flag
    db.session.commit()

    return  jsonify({"code" : 200 ,   "status":"Done"})