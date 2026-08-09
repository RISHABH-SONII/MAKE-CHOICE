from cmath import inf
#from distutils.log import info
from sre_constants import SUCCESS
from unicodedata import name
from cof.mail_management import send_mail
from cof.utils.email_templates import compatibility_invite_email
from flask.helpers import flash, make_response, url_for
from flask.json import jsonify 
from cof.views.admin import testimonials
from flask.globals import current_app, request
from flask_login.utils import login_required
from werkzeug.utils import redirect
from cof.models.model import *
from cof.models import db, GoodLink
from flask import Blueprint, json, render_template, abort
from operator import le, or_, and_, truediv
from dateutil import parser
from .auth import login_required

home_api = Blueprint('home_api', __name__, url_prefix='/api/home')


def get_member_by(user_id):
    user_entity = db.with_polymorphic(Member, '*')
    return db.session.query(user_entity).filter(Member.id == user_id).first()


'''Display the home page'''


@home_api.route('/', strict_slashes=False, methods=['GET'])
@home_api.route('/index', strict_slashes=False, methods=['GET'])
# @login_required
def get_home_data():
    # Retrieve all good links
    good_links = db.session.query(GoodLink).all()

    # Retrieve all testimonials that should be shown (limit to 50)
    testimonials = db.session.query(Testimony).filter(
        Testimony.is_shown == True
    ).limit(50).all()

    # Serialize good links
    good_links_data = [
        {
            'id': link.id,
            'url': link.url,
            'description': link.caption,
            'thumbnail': link.thumbnail
        }
        for link in good_links
    ]

    # Serialize testimonials
    testimonials_data = [
        {
            'id': testimony.id,
            'member': testimony.member_id,
            'content': testimony.content,
            'date': testimony.created_at.strftime('%Y-%m-%d'),
            'is_shown': testimony.is_shown
        }
        for testimony in testimonials
    ]
    
    issue_card = [
        {"title": "Depression", "description": "The leading cause of disability & suicidal deaths"},
        {"title": "Loneliness", "description":"Lowers learning rate, causes depression & diseases"},
       { "title": "Financial Issues", "description":"Lead to unhealthy habits, sleep problems & diseases"},
        {"title": "Bad Habits", "description":"They drain away both mental & physical energy"},
        {"title": "Unhealthy Relationship","description": "They lead to insecurity, pain & emotional breakdown"},
        {"title": "Health Issues","description": "People with mental disorders die 10 to 20 years earlier"},]
    
    # Return the serialized data as a JSON response
    return jsonify({
        'good_links': good_links_data,
        'testimonials': testimonials_data,
        'issue_cards': issue_card
    }), 200


@home_api.route('/winners_display/<int:scholarpoll_id>')
def winners_display(scholarpoll_id):
    scholarpoll_id = scholarpoll_id
    winners = db.session.query(Winner).all()
    l = []
    for i in winners:

        url = url_for('scholarpoll.display_poll',
                      scholarpoll_underscore_title=i.scholarpoll.underscore_title)
        l.append({'date': str(i.date_take.date()), 'name': str(i.member.name), 'poll': str(i.scholarpoll.title),
                 'reward': str(i.scholarpoll.reward), 'sponsored_by': str(i.scholarpoll.sponsored_by), 'url': url})

    return render_template('home/winners-display.html', winners=winners, scholarpoll_id=scholarpoll_id, l=l)


@home_api.route('/events', methods=['GET'])
def api_events():
    # Fetch all event details from the database
    details = db.session.query(events_organizations).all()

    return jsonify({
        "allEvents": [
            {
                "mission": doc.mission,
                "link": doc.contact,
                "name": doc.name,
            }
            for index, doc in enumerate(details)
        ]
    }), 200


@home_api.route('/contact', methods=['GET', 'POST'])
def contact():
    if request.method == 'GET':
        return render_template('home/contact.html')
    elif request.method == 'POST':
        # print(request.form)
        subject = request.form.get('subject')
        name = request.form.get('name')
        email = request.form.get('mail')
        message = request.form.get('message')
        if not subject or not name or not email or not message:
            flash('Please fill in all fields', 'danger')
            return redirect(url_for('home_api.contact'))
        # captcha_response = request.form.get('g-recaptcha-response')
        # if not is_human(captcha_response):
        #     flash('Wrong verification', 'danger')
        #     return redirect(url_for('home.contact'))
        mail_html = ""
        mail_body = ('Sent from: ' + email + '\r\n\r\n' + 'Sender: ' + name +
                     '\r\n\r\n' + 'Subject: ' + subject + '\r\n\r\n' + 'Message: ' + message)
        send_mail(subject=subject, sender='admin@makechoice.org',
                  recipients=['admin@makechoice.org'], cc=['prmail2100@gmail.com'],
                  mail_body=mail_body, mail_html=mail_html)
        return render_template('home/thanks.html')


@home_api.route('/about_team')
def corporate_about():
    return render_template('home/corporate.html')


@home_api.route('/about_family')
def family_about():
    return render_template('home/family.html')



@home_api.route('/about_career')
def career_about():
    return render_template('home/career.html')


@home_api.route('/aboutUS')
def aboutus():
    testimonials = db.session.query(Testimony).filter(
        Testimony.is_shown == True).limit(50).all()
    return render_template('home/aboutus.html', testimonials=testimonials)


@home_api.route('/board')
def board():
    advisors = db.session.query(Advisor).order_by(Advisor.id.desc()).all()
    members = db.session.query(Member).filter(
        Member.role == MemberRole.advisor).order_by(Member.id.desc()).all()

    advisor_details, member_details = [], []
    for member in members:
        member_details.append([member.name, member.avatar_image])
    for advisor, member in zip(advisors, member_details):
        advisor_details.append(
            [member[0], member[1], advisor.advisor_position, advisor.description])
    return render_template('home/board.html', advisors=advisors, advisor_details=advisor_details)


@home_api.route('/board/<advisor_name>')
def advisor(advisor_name):
    member = db.session.query(Member).filter(Member.name == advisor_name.replace(
        '_', ' '), Member.role == MemberRole.advisor).first()
    # print(member)
    if member is None: abort(404)
    advisor = db.session.query(Advisor).filter(Advisor.id == member.id).first()
    if advisor is None: abort(404)
    advisor_details = [member.avatar_name, member.avatar_image, advisor.advisor_position, advisor.description,
                       advisor.show_contact, member.email, advisor.phone, advisor.twitter_link, advisor.linkedin_link, advisor.facebook_link]
    
    
    return render_template('home/advisor.html', advisor_details=advisor_details)


@home_api.route('/testimonials', methods=['POST'])
@login_required
def add_testimony(current_user):
    content = request.form.get('content')
    if content is None:
        abort(400)
    testi = Testimony(member_id=current_user.id,
                      content=content, is_shown=False)
    db.session.add(testi)
    db.session.commit()
    return redirect(request.referrer + '?feedbackcof=true')


@home_api.route('/sitemap')
@home_api.route('/sitemap.xml')
def sitemap():
    from urllib.parse import urlparse
    host_components = urlparse(request.host_url)
    host_base = host_components.scheme + "://" + host_components.netloc

    # Static routes with static content
    static_urls = list()
    for rule in current_app.url_map.iter_rules():
        if not str(rule).startswith("/admin") and not str(rule).startswith("/user"):
            if "GET" in rule.methods and len(rule.arguments) == 0:
                url = {
                    "loc": f"{host_base}{str(rule)}"
                }
                static_urls.append(url)

    # Dynamic routes with dynamic content
    dynamic_urls = list()
    advisors = db.session.query(Advisor).all()
    for advisor in advisors:
        memberDetail = db.session.query(Member).filter_by(id = advisor.id).first() 
        url = {
            "loc": f"{host_base}/board/{memberDetail.name.replace(' ', '_')}",
            "lastmod": memberDetail.created_at.strftime("%Y-%m-%dT%H:%M:%S%Z")
        }
        dynamic_urls.append(url)
    posts = db.session.query(ForumPost).all()
    for post in posts:
        url = {
            "loc": f"{host_base}/forum/posts/{post.id}",
        }
        dynamic_urls.append(url)
    polls = db.session.query(Poll).all()
    for poll in polls:
        url = {
            "loc": f"{host_base}/polls/{poll.id}/{poll.title.strip().replace(' ', '_').lower()}",
            "lastmod": poll.created_at.strftime("%Y-%m-%dT%H:%M:%S%Z")
        }
        dynamic_urls.append(url)

    xml_sitemap = render_template(
        "public/sitemap.xml", static_urls=static_urls, dynamic_urls=dynamic_urls, host_base=host_base)
    response = make_response(xml_sitemap)
    response.headers["Content-Type"] = "application/xml"

    return response


####################################################
# INTER USER CODE STARTING
####################################################

def reqNames(reqs):
    sender = []
    to = []
    email = []
    img = [[] , []]
    hmap = {}
    for req in reqs:
        # print(req)
        if(req.member_1_id not in hmap):
            first = db.session.query(Member).filter(
                Member.id == req.member_1_id).first()
            hmap[req.member_1_id] = first
        if(req.member_2_id not in hmap):
            second = db.session.query(Member).filter(
                Member.id == req.member_2_id).first()
            hmap[req.member_2_id] = second
        print(hmap)
        to.append(hmap[req.member_2_id].name)
        sender.append(hmap[req.member_1_id].name)
        email.append(hmap[req.member_2_id].email)
        img[0].append(hmap[req.member_1_id].avatar_image)
        img[1].append(hmap[req.member_2_id].avatar_image)
    return [sender, to, email , img]

@home_api.route('/interUserCompatibility/<int:user_id>', methods=['GET', 'POST'])
@login_required
def api_interUserCompatibility(current_user, user_id):
    
    if current_user.id != int(user_id):
        return jsonify({"error": "Forbidden"}), 403

    if request.method == 'POST':
        data = request.get_json()
        user2IDemail = data.get('userID')

        # Check if the user is trying to send an invite to themselves
        if user2IDemail == current_user.email:
            return jsonify({"message": "You cannot send an invite to yourself."}), 400

        # Check if the user with the provided email exists
        mem2 = db.session.query(Member).filter_by(email=user2IDemail).first()

        if mem2 is None:
            return jsonify({"message": f"No user found with email '{user2IDemail}'."}), 404

        user2ID = mem2.id

        # Check if an invite already exists (either direction)
        prevReq1 = db.session.query(personality_share_results_with).filter(
            and_(personality_share_results_with.member_2_id == user2ID, 
                 personality_share_results_with.member_1_id == current_user.id)
        ).first()

        prevReq2 = db.session.query(personality_share_results_with).filter(
            and_(personality_share_results_with.member_2_id == current_user.id, 
                 personality_share_results_with.member_1_id == user2ID)
        ).first()

        if prevReq1 is not None:
            if prevReq1.approved_by_2:
                return jsonify({"message": "Invite already accepted."}), 200
            return jsonify({"message": "Invite already sent. Awaiting approval."}), 409

        if prevReq2 is not None:
            if prevReq2.approved_by_2:
                return jsonify({"message": "Invite already accepted."}), 200
            return jsonify({"message": "Invite is in your pending box. Please approve it."}), 409

        # Send new invite
        newReq = personality_share_results_with(
            approved_by_2=0, member_2_id=user2ID, member_1_id=current_user.id
        )
        db.session.add(newReq)

        # Send email notification
        mail_body, mail_html = compatibility_invite_email(mem2.name, current_user.name)
        send_mail(subject='Changing Our Futures - Account UPDATE',
                  sender='admin@makechoice.org', recipients=[mem2.email], 
                  mail_body=mail_body, mail_html=mail_html)

        # Record the email send event
        newE = email_send_to(member_id=current_user.id, 
                             sent_for="sending_to_family_friends", 
                             send_on=datetime.now())
        db.session.add(newE)
        db.session.commit()

        return jsonify({"message": f"Invite successfully sent to {user2IDemail}!"}), 200

    approvedReqs0 = db.session.query(personality_share_results_with).filter(
        and_(personality_share_results_with.member_1_id == current_user.id, 
             personality_share_results_with.approved_by_2 == 1)
    ).all()

    approvedReqs1 = db.session.query(personality_share_results_with).filter(
        and_(personality_share_results_with.member_2_id == current_user.id, 
             personality_share_results_with.approved_by_2 == 1)
    ).all()

    approvedReqs = approvedReqs0 + approvedReqs1

    result = []
    for j, i in enumerate(approvedReqs):
        sent_by = get_member_by(i.member_1_id) # who sent the request
        sent_to = get_member_by(i.member_2_id) # who received the request
        random_id = j+1
        data = {}
        data["id"] = random_id
        data["sendBy"] = sent_by.name
        data["member_1_id"] = i.member_1_id
        data["sendTo"] = sent_to.name
        data["member_2_id"] = i.member_2_id
        data["sendOn"] = i.request_send_on.strftime('%Y-%m-%d')
        result.append(data)
    return jsonify(result), 200

@home_api.route('/pendingRequests/<int:user_id>', methods=['GET'])
@login_required
def api_pendingRequests(current_user, user_id):
    # Ensure the current user is authorized to view this data
    if current_user.id != int(user_id):
        return jsonify({"error": "Forbidden"}), 403

    # Query pending requests where the current user is member_2
    pendingReqs = db.session.query(personality_share_results_with).filter(
        and_(personality_share_results_with.member_2_id == current_user.id, 
             personality_share_results_with.approved_by_2 == 0)
    ).all()
  

    result = []
    for i in pendingReqs:
        send_by = get_member_by(i.member_1_id)
        data = {}
        data["id"] = send_by.id
        data["sendByName"] = send_by.name
        data["sendByEmail"] = send_by.email
        data["sendOn"] = i.request_send_on.strftime('%Y-%m-%d')
        result.append(data)
    
    return jsonify(result), 200


@home_api.route('/approveRequests/<member1_id>/<int:user_id>', methods=['GET'])
@login_required
def approveRequests(current_user, member1_id, user_id):
    try:
        if(current_user.id != int(user_id)):
            return jsonify({"error": "Forbidden"}), 403
        pendingReqs = db.session.query(personality_share_results_with).filter(and_(personality_share_results_with.member_1_id == int(
            member1_id), personality_share_results_with.member_2_id == current_user.id)).first()

        if(pendingReqs is None):
            return jsonify({"error": "No request found"}), 404

        mem1 = db.session.query(Member).filter_by(id=member1_id).first()
        pendingReqs.approved_by_2 = 1
        db.session.flush()
        db.session.commit()

        mail_html = "Hello " + mem1.name + \
            f",<br>Update from MakeChoice <br><br>{current_user.name} accepted your compatibility invite<br>" + \
            '<a href="https://www.makechoice.org/login" >Sign in</a> to see the chart'
        # mail_body = ("Hello " + mem1.name + f",<br>Update from MakeChoice.org<br><br>{current_user.name} accepted your compatibility request<br>" + '<a href="https://www.makechoice.org/login">Sign in</a> to see the chart')
        send_mail(subject='Changing Our Futures - Account UPDATE',
                sender='admin@makechoice.org', recipients=[mem1.email], cc=[''], mail_body="",
                mail_html=mail_html)
        return jsonify({"message": "Request accepted"}), 200
    except Exception as e:
        print(e)
        return jsonify({"error": "while accepting request"}), 500


@home_api.route('/seeCompatibility/<member1_id>/<member2_id>/<int:user_id>', methods=['GET', 'POST'])
@login_required
def seeCompatibility(current_user, member1_id, member2_id, user_id):
    # print(member1_id)
    # print(member2_id)
    if(current_user.id != int(user_id)):
        abort(403)
    other_person = int(member1_id)
    if(other_person == current_user.id):
        other_person = member2_id
    mem2 = db.session.query(Member).filter(Member.id == other_person).first()

    compact_final = db.session.query(compatibility_test_results_highchart).filter(and_(compatibility_test_results_highchart.person_1 == current_user.name,
                                                                                       compatibility_test_results_highchart.person_2 == mem2.name)).order_by(compatibility_test_results_highchart.month_year.asc()).all()
    # print("len(compact)" , len(compact_final))

    ptrN = current_user.name + " and " + mem2.name
    dates = []
    for entry in compact_final:
        if entry.month_year not in dates:
            dates.append(entry.month_year)

    users = [mem2.name]

    def find(date, user):
        for entry in compact_final:
            if(entry.month_year == date and entry.person_2 == user):
                return entry.score
        return 50

    ans = []
    for j in range(len(users)):
        for i in range(len(dates)):
            ans.append([i, j, find(dates[i], users[j])])

    size = len(dates)
    for i in range(size):
        dates.append(parser.parse(dates[0]).strftime("%b-%y"))
        dates.pop(0)

    # print("dates" , dates)
    # print("ans: " , ans)
    # print("users", users)

    return render_template('corporate-admin/compatibility.html', users=users, ptrN=ptrN, dates=dates, color_array=ans, testTaken=True)


@home_api.route('/deleteRequest/<member1_id>/<member2_id>/<int:user_id>', methods=['GET', 'POST'])
@login_required
def deleteRequest(current_user, member1_id, member2_id, user_id):
    if(current_user.id != int(user_id)):
        abort(403)
    otherUser = int(member1_id)
    if(current_user.id == int(member1_id)):
        otherUser = member2_id

    deleteReqs = db.session.query(personality_share_results_with).filter(and_(
        personality_share_results_with.member_1_id == otherUser, personality_share_results_with.member_2_id == current_user.id)).first()
    if(deleteReqs is None):
        deleteReqs = db.session.query(personality_share_results_with).filter(and_(
            personality_share_results_with.member_2_id == otherUser, personality_share_results_with.member_1_id == current_user.id)).first()

    # print(deleteReqs)

    if deleteReqs is None:
        abort(404)

    db.session.delete(deleteReqs)
    db.session.commit()
    return redirect(url_for('home.interUserCompatibility', user_id=user_id))

@home_api.route('/careerCompatibility', methods=['GET'])
@login_required
def get_career_compatibility(current_user):
    # Fetch available careers for the current user and order by rank
    availableCareers = db.session.query(compatibility_career).filter_by(
        member_id=current_user.id
    ).order_by(compatibility_career.career_rank.asc()).all()

    showChart = True
    careers = []
    plotData = []
    ranks = []
    i = 0

    # Process each career and create the plotData
    for career in availableCareers:
        myDict = {
            "x": i - 0.3,
            "x2": i + 0.3,
            "y": career.career_rank - 1,
            "name": career.career
        }
        i += 1
        rnk = f"Rank {career.career_rank}"
        if not len(ranks) or ranks[-1] != rnk:
            ranks.append(rnk)
        careers.append(career.career)
        plotData.append(myDict)

    # If no available careers, hide the chart
    if len(availableCareers) == 0:
        showChart = False

    # Return the data as a JSON response
    return jsonify({
        'careers': careers,
        # 'plotData': plotData,
        'ranks': ranks,
        'name': current_user.name,
        # 'showChart': showChart
    }), 200

@home_api.route('/sendByMe/<int:user_id>', methods=['GET'])
@login_required
def api_sendByMe(current_user, user_id):
    # Ensure the current user is authorized to view this data
    if current_user.id != int(user_id):
        return jsonify({"error": "Forbidden"}), 403

    # Query pending requests where the current user has sent invites
    pendingReqs = db.session.query(personality_share_results_with).filter(
        and_(personality_share_results_with.member_1_id == user_id, 
             personality_share_results_with.approved_by_2 == 0)
    ).all()
    result = []
    for i in pendingReqs:
        user = get_member_by(i.member_2_id)
        data = {}
        data["id"] = user.id
        data["sendTo"] = user.email
        data["sendOn"] = i.request_send_on.strftime('%Y-%m-%d')
        result.append(data)

    return jsonify(result), 200

@home_api.route('/otherGoodWeb')
def otherGoodWeb():

    websites = db.session.query(list_of_other_good_websites).all() 
     
    return render_template('home/otherGoodWebsites.html' , websites = websites)


@home_api.route('/donors_hall_of_fame')
def donors():

    donors = db.session.query(donors_hall_of_fame).order_by(donors_hall_of_fame.donated_on.desc()).all() 
     
    return render_template('home/donors.html' , donors = donors  )
