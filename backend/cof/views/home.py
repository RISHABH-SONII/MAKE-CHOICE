from cmath import inf
from distutils.log import info
import email
from os import link
from queue import Empty
from sre_constants import SUCCESS
from unicodedata import name
from cof.mail_management import send_mail
from cof.utils.email_templates import compatibility_invite_email, compatibility_accepted_email, contact_form_email
from flask.helpers import flash, make_response, url_for
from cof.views.admin import testimonials
from flask.globals import current_app, request
from flask_login.utils import login_required
from werkzeug.utils import redirect
from cof.models.model import *
from cof.models import db, GoodLink
from flask import Blueprint, json, render_template, abort, send_from_directory
from flask_login import current_user
from requests import post
from operator import le, or_, and_, truediv
from cof.mail_management import send_mail
from dateutil import parser
from cof.avatar_util import public_member_display_name

home = Blueprint('home', __name__)


def is_human(captcha_response):
    captcha_secret_key = '6Le3Jm0aAAAAAB6eWvYQU4YNhX3RH1LubgdDZytx'
    payload = {'secret': captcha_secret_key, 'response': captcha_response}
    res = post('https://www.google.com/recaptcha/api/siteverify', payload)
    return res.json()['success']


def _board_preview(limit=4):
    """Public leadership cards for the nonprofit homepage."""
    rows = (
        db.session.query(Advisor, Member)
        .join(Member, Advisor.id == Member.id)
        .filter(Member.role == MemberRole.advisor)
        .order_by(Member.id.desc())
        .limit(limit)
        .all()
    )
    preview = []
    for advisor, member in rows:
        preview.append(
            {
                'name': public_member_display_name(member.name, member.avatar_name),
                'slug': member.name.replace(' ', '_'),
                'avatar': member.avatar_image,
                'title': advisor.advisor_position or 'Advisor',
            }
        )
    return preview


def _filtered_testimonials(limit=50):
    all_testimonials = db.session.query(Testimony).filter(
        Testimony.is_shown == True,
        Testimony.content != None,
        Testimony.content != ''
    ).limit(100).all()
    testimonials = [t for t in all_testimonials if t.content and t.content.strip()]
    return testimonials[:limit]


'''Site homepage — 501(c)(3) nonprofit landing (home/index.html)'''


@home.route('/', strict_slashes=False)
@home.route('/index', strict_slashes=False)
def index():
    good_links = db.session.query(GoodLink).all()
    testimonials = _filtered_testimonials()
    board_preview = _board_preview()
    return render_template(
        'home/nonprofit-home.html',
        good_links=good_links,
        testimonials=testimonials,
        board_preview=board_preview,
    )


@home.route('/about', strict_slashes=False)
def about():
    """MakeChoice product homepage (pre–June 2026 full landing)."""
    good_links = db.session.query(GoodLink).all()
    testimonials = _filtered_testimonials()
    return render_template('home/index-legacy.html', good_links=good_links, testimonials=testimonials)


@home.route('/about-us', strict_slashes=False)
def about_us():
    """Organization About page (mission, values, story)."""
    return render_template('home/about-us.html')


@home.route('/winners_display/<int:scholarpoll_id>')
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


@home.route('/events')
def events():
    details = db.session.query(events_organizations).all()
    links = []
    txts = []
    for doc in details:
        line = doc.mission
        urls = urls = line.split(" ")
        links.append(urls.pop())
        txts.append(" ".join(urls))

    # print(links)
    # print(txts)

    return render_template('events/index.html', allEvents=details, links=links, txts=txts)


@home.route('/contact', methods=['GET', 'POST'])
def contact():
    if request.method == 'GET':
        return render_template('home/contact.html')
    elif request.method == 'POST':
        # print(request.form)
        subject = request.form.get('subject')
        name = request.form.get('name')
        email = request.form.get('mail')
        message = request.form.get('message')
        captcha_response = request.form.get('g-recaptcha-response')
        if not is_human(captcha_response):
            flash('Wrong verification', 'danger')
            return redirect(url_for('home.contact'))
        mail_body, mail_html = contact_form_email(name, email, subject, message)
        send_mail(subject=subject, sender='admin@makechoice.org',
                  recipients=['admin@makechoice.org'], cc=['prmail2100@gmail.com'],
                  mail_body=mail_body, mail_html=mail_html)
        return render_template('home/thanks.html')


@home.route('/about_team')
def corporate_about():
    return render_template('home/corporate.html')


@home.route('/about_family')
def family_about():
    return render_template('home/family.html')



@home.route('/about_career')
def career_about():
    return render_template('home/career.html')


@home.route('/compatibility')
def compatibility_landing():
    testimonials = _filtered_testimonials()
    return render_template('home/compatibility.html', testimonials=testimonials)


@home.route('/personality_types', defaults={'path': ''}, strict_slashes=False)
@home.route('/personality_types/<path:path>')
def redirect_personality_types(path):
    """Legacy URLs from the old SPA-style personality browser."""
    if not path:
        return redirect('/personalities/', code=301)
    return redirect(f'/personalities/category/{path}', code=301)


# Public legal pages
@home.route('/terms', strict_slashes=False)
def terms_of_service():
    return render_template('public/terms.html')


@home.route('/privacy', strict_slashes=False)
def privacy_policy():
    return render_template('public/privacy.html')


@home.route('/board')
def board():
    advisor_rows = db.session.query(Advisor, Member).join(
        Member, Advisor.id == Member.id
    ).filter(
        Member.role == MemberRole.advisor
    ).order_by(Member.id.desc()).all()
    advisors = [advisor for advisor, member in advisor_rows]
    # Each row: [display_name, slug_name, avatar_image, position, description]
    # slug_name is always member.name so /board/<name> links match home.advisor lookup.
    advisor_details = []
    for advisor, member in advisor_rows:
        display = public_member_display_name(member.name, member.avatar_name)
        advisor_details.append(
            [
                display,
                member.name,
                member.avatar_image,
                advisor.advisor_position,
                advisor.description,
            ]
        )
    resp = make_response(
        render_template('home/board.html', advisors=advisors, advisor_details=advisor_details)
    )
    resp.headers['Cache-Control'] = 'private, no-store, no-cache, must-revalidate'
    resp.headers['Pragma'] = 'no-cache'
    return resp


@home.route('/board/<advisor_name>')
def advisor(advisor_name):
    member = db.session.query(Member).filter(Member.name == advisor_name.replace(
        '_', ' '), Member.role == MemberRole.advisor).first()
    # print(member)
    if member is None: abort(404)
    advisor = db.session.query(Advisor).filter(Advisor.id == member.id).first()
    if advisor is None: abort(404)
    advisor_details = [
        public_member_display_name(member.name, member.avatar_name),
        member.avatar_image,
        advisor.advisor_position,
        advisor.description,
        advisor.show_contact,
        member.email,
        advisor.phone,
        advisor.twitter_link,
        advisor.linkedin_link,
        advisor.facebook_link,
    ]
    
    
    return render_template('home/advisor.html', advisor_details=advisor_details)


@home.route('/testimonials', methods=['POST'])
@login_required
def add_testimony():
    content = request.form.get('content')
    if content is None:
        abort(400)
    testi = Testimony(member_id=current_user.id,
                      content=content, is_shown=False)
    db.session.add(testi)
    db.session.commit()
    return redirect(request.referrer + '?feedbackcof=true')


@home.route('/robots.txt')
def robots():
    """Serve robots.txt file for SEO"""
    response = make_response(render_template('public/robots.txt'))
    response.headers["Content-Type"] = "text/plain"
    return response


@home.route('/sitemap.html')
def sitemap_html():
    """HTML sitemap page with competitor references for SEO"""
    response = make_response(render_template('public/sitemap-html.html'))
    response.headers["Content-Type"] = "text/html; charset=utf-8"
    return response


def _sitemap_public_base():
    """Canonical origin for <loc> URLs (HTTPS, production host)."""
    from flask import request as _rq
    host = (current_app.config.get('SERVER_NAME') or 'www.makechoice.org').split('|')[0].strip()
    host = host.split(':')[0]
    if host in ('localhost', '127.0.0.1'):
        return _rq.url_root.rstrip('/')
    return 'https://' + host


@home.route('/sitemap')
@home.route('/sitemap.xml')
def sitemap():
    from urllib.parse import quote
    from datetime import datetime

    host_base = _sitemap_public_base()
    today = datetime.now().strftime("%Y-%m-%d")

    # Auto-include only safe, argument-free GET routes (no admin, APIs, auth flows, IST dashboard).
    static_urls = []
    excluded_prefixes = (
        '/admin', '/user', '/corporate-admin', '/api', '/test/take', '/test/finish',
        '/ist', '/profile',
    )
    skip_endpoints = frozenset({
        'static', 'static_img_avatars', 'serve_avatar',
        'home.sitemap', 'home.robots', 'home.sitemap_html',
    })

    high_intent_rules = {
        '/': ('weekly', '1.0'),
        '/personality-test': ('weekly', '0.95'),
        '/test': ('weekly', '0.95'),
        '/about': ('weekly', '0.85'),
        '/compatibility': ('weekly', '0.9'),
        '/about_family': ('monthly', '0.8'),
        '/about_team': ('monthly', '0.8'),
        '/about_career': ('monthly', '0.8'),
        '/careerCompatibility': ('weekly', '0.85'),
        '/donate': ('weekly', '0.75'),
        '/contact': ('monthly', '0.7'),
        '/llm/index': ('weekly', '0.95'),
        '/llm/about': ('monthly', '0.9'),
        '/llm/platform-info.json': ('weekly', '0.85'),
    }
    hardcoded_sitemap_paths = {
        '/',
        '/llm/index',
        '/llm/about',
        '/llm/platform-info.json',
        '/personality-test',
        '/compatibility',
        '/about',
        '/careerCompatibility',
        '/personalities/',
        '/sitemap.html',
        '/ramayan',
        '/forum/',
        '/village.html',
        '/polls',
        '/events',
        '/about_team',
        '/about_family',
        '/about_career',
        '/board',
        '/donate',
        '/donate-teen-suicide',
        '/donors_hall_of_fame',
        '/otherGoodWeb',
        '/contact',
        '/terms',
        '/privacy',
    }

    for rule in current_app.url_map.iter_rules():
        if rule.endpoint in skip_endpoints:
            continue
        path = getattr(rule, 'rule', None) or str(rule)
        if not path.startswith('/'):
            path = '/' + path
        if any(path.startswith(prefix) for prefix in excluded_prefixes):
            continue
        if 'GET' not in rule.methods or len(rule.arguments) > 0:
            continue
        if path in hardcoded_sitemap_paths:
            continue
        changefreq, priority = high_intent_rules.get(path, ('monthly', '0.6'))
        static_urls.append({
            'loc': f"{host_base}{path}",
            'lastmod': today,
            'changefreq': changefreq,
            'priority': priority,
        })

    dynamic_urls = []

    try:
        advisors = db.session.query(Advisor).all()
        for advisor in advisors:
            member_detail = db.session.query(Member).filter_by(id=advisor.id).first()
            if not member_detail:
                continue
            slug = quote(member_detail.name.replace(' ', '_'), safe='_.-~')
            created = getattr(member_detail, 'created_at', None)
            dynamic_urls.append({
                'loc': f"{host_base}/board/{slug}",
                'lastmod': created.strftime('%Y-%m-%d') if created else today,
                'changefreq': 'monthly',
                'priority': '0.5',
            })
    except Exception:
        pass

    try:
        posts = db.session.query(ForumPost).order_by(ForumPost.date_posted.desc()).limit(1000).all()
        for post in posts:
            dp = getattr(post, 'date_posted', None)
            dynamic_urls.append({
                'loc': f"{host_base}/forum/posts/{post.id}",
                'lastmod': dp.strftime('%Y-%m-%d') if dp else today,
                'changefreq': 'weekly',
                'priority': '0.6',
            })
    except Exception:
        pass

    try:
        polls = db.session.query(Poll).order_by(Poll.created_at.desc()).limit(500).all()
        for poll in polls:
            slug = quote(poll.underscore_title, safe='_.-~')
            ca = getattr(poll, 'created_at', None)
            dynamic_urls.append({
                'loc': f"{host_base}/polls/{slug}",
                'lastmod': ca.strftime('%Y-%m-%d') if ca else today,
                'changefreq': 'weekly',
                'priority': '0.6',
            })
    except Exception:
        pass

    try:
        scholarpolls = db.session.query(ScholarPoll).order_by(ScholarPoll.created_at.desc()).limit(200).all()
        for sp in scholarpolls:
            slug = quote(sp.underscore_title, safe='_.-~')
            ca = getattr(sp, 'created_at', None)
            dynamic_urls.append({
                'loc': f"{host_base}/scholarpolls/{slug}",
                'lastmod': ca.strftime('%Y-%m-%d') if ca else today,
                'changefreq': 'weekly',
                'priority': '0.6',
            })
    except Exception:
        pass

    personality_urls = []
    try:
        personalities = db.session.query(Personality).all()
        for personality in personalities:
            category = personality.category.name.lower() if personality.category else 'analyst'
            personality_name = personality.name.lower()
            personality_urls.append({
                'loc': f"{host_base}/personalities/category/{quote(category, safe='')}/{quote(personality_name, safe='')}",
                'lastmod': today,
                'changefreq': 'monthly',
                'priority': '0.75',
            })
    except Exception:
        pass

    category_urls = []
    try:
        categories = db.session.query(PersonalityCategory).all()
        for category in categories:
            cname = category.name.lower()
            category_urls.append({
                'loc': f"{host_base}/personalities/category/{quote(cname, safe='')}",
                'lastmod': today,
                'changefreq': 'monthly',
                'priority': '0.8',
            })
    except Exception:
        pass

    xml_sitemap = render_template(
        'public/sitemap.xml',
        static_urls=static_urls,
        dynamic_urls=dynamic_urls,
        personality_urls=personality_urls,
        category_urls=category_urls,
        host_base=host_base,
        today=today,
    )
    response = make_response(xml_sitemap)
    response.headers['Content-Type'] = 'application/xml; charset=utf-8'
    response.headers['Cache-Control'] = 'public, max-age=3600'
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


@home.route('/interUserCompatibility/<int:user_id>', methods=['GET', 'POST'])
@login_required
def interUserCompatibility(user_id):
    if(current_user.id != int(user_id)):
        abort(403)
    if request.method == 'POST':
        # print(request.form.get('userID'))
        user2IDemail = request.form.get('userID')
        if(user2IDemail == current_user.email):
            flash("Can not send invite to self", "danger")
            return redirect(url_for('home.interUserCompatibility', user_id=user_id))

        mem2 = db.session.query(Member).filter_by(email=user2IDemail).first()

        if(mem2 is None):
            flash(f"No user with email id {user2IDemail} found", "danger")
            return redirect(url_for('home.interUserCompatibility', user_id=user_id))
        user2ID = mem2.id
        prevReq1 = db.session.query(personality_share_results_with).filter(and_(
            personality_share_results_with.member_2_id == user2ID, personality_share_results_with.member_1_id == current_user.id)).first()
        prevReq2 = db.session.query(personality_share_results_with).filter(and_(
            personality_share_results_with.member_2_id == current_user.id, personality_share_results_with.member_1_id == user2ID)).first()

        if(prevReq1 is not None):
            if(prevReq1.approved_by_2):
                flash(f"Invite already accepted", "success")
                return redirect(url_for('home.interUserCompatibility', user_id=user_id))
            else:
                flash(f"Invite already send. Wait for their approval", "danger")
            return redirect(url_for('home.sendByMe', user_id=user_id))

        if(prevReq2 is not None):
            if(prevReq2.approved_by_2):
                flash(f"Invite already accepted", "success")
                return redirect(url_for('home.interUserCompatibility', user_id=user_id))
            else:
                flash(f"Invite in your pending box. Approve it", "danger")
                return redirect(url_for('home.pendingRequests', user_id=user_id))

        newReq = personality_share_results_with(
            approved_by_2=0, member_2_id=user2ID, member_1_id=current_user.id)
        db.session.add(newReq)
         
        flash(
            f"Invite send to user with email id {user2IDemail}. Hold back for their approval", "success")
        mail_body, mail_html = compatibility_invite_email(mem2.name, current_user.name)
        send_mail(subject='Changing Our Futures - Account UPDATE',
                  sender='admin@makechoice.org', recipients=[mem2.email], cc=[''], mail_body=mail_body,
                  mail_html=mail_html) 

        newE = email_send_to(member_id = current_user.id , sent_for = "sending_to_family_friends" , send_on = datetime.now() )
        db.session.add(newE)
        db.session.commit()

        return redirect(url_for('home.interUserCompatibility', user_id=user_id))

    approvedReqs0 = db.session.query(personality_share_results_with).filter(and_(
        personality_share_results_with.member_1_id == current_user.id, personality_share_results_with.approved_by_2 == 1)).all()
    approvedReqs1 = db.session.query(personality_share_results_with).filter(and_(
        personality_share_results_with.member_2_id == current_user.id, personality_share_results_with.approved_by_2 == 1)).all()
    approvedReqs = approvedReqs0 + approvedReqs1
    
    showTable = True
    if(len(approvedReqs) == 0):
        showTable = False
    names = reqNames(approvedReqs)
    # print(names)

    return render_template('home/interUserCompatibility.html', approvedReqs=approvedReqs, names=names, showTable=showTable, curr_user=current_user.name, user_id=user_id)


@home.route('/pendingRequests<int:user_id>')
@login_required
def pendingRequests(user_id):
    if(current_user.id != int(user_id)):
        abort(403)
    pendingReqs = db.session.query(personality_share_results_with).filter(and_(
        personality_share_results_with.member_2_id == current_user.id, personality_share_results_with.approved_by_2 == 0)).all()
    showTable = True
    if(len(pendingReqs) == 0):
        showTable = False
    names = reqNames(pendingReqs)
    # print(names)
    return render_template('home/pending.html', pendingReqs=pendingReqs, to=names[0], showTable=showTable, curr_user=current_user.name, email=names[2],  user_id=user_id)


@home.route('/approveRequests/<member1_id>/<int:user_id>')
@login_required
def approveRequests(member1_id, user_id):
    if(current_user.id != int(user_id)):
        abort(403)
    pendingReqs = db.session.query(personality_share_results_with).filter(and_(personality_share_results_with.member_1_id == int(
        member1_id), personality_share_results_with.member_2_id == current_user.id)).first()

    if(pendingReqs is None):
        abort(404)

    mem1 = db.session.query(Member).filter_by(id=member1_id).first()
    pendingReqs.approved_by_2 = 1
    db.session.flush()
    db.session.commit()

    mail_body, mail_html = compatibility_accepted_email(mem1.name, current_user.name)
    send_mail(subject='Changing Our Futures - Account UPDATE',
              sender='admin@makechoice.org', recipients=[mem1.email], cc=[''], mail_body=mail_body,
              mail_html=mail_html)

    return redirect(url_for('home.interUserCompatibility', user_id=user_id))


@home.route('/seeCompatibility/<member1_id>/<member2_id>/<int:user_id>', methods=['GET', 'POST'])
@login_required
def seeCompatibility(member1_id, member2_id, user_id):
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


@home.route('/deleteRequest/<member1_id>/<member2_id>/<int:user_id>', methods=['GET', 'POST'])
@login_required
def deleteRequest(member1_id, member2_id, user_id):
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

    db.session.delete(deleteReqs)
    db.session.commit()
    return redirect(url_for('home.interUserCompatibility', user_id=user_id))


@home.route('/careerCompatibility')
@login_required
def careerCompatibility():
    try:
        # Query careers by member_id (table structure: member_id, career, career_rank)
        availableCareeer = db.session.query(compatibility_career).filter_by(
            member_id=current_user.id
        ).order_by(compatibility_career.career_rank.asc()).all()
        
        # If no career records exist, try to generate them from latest test result
        if len(availableCareeer) == 0:
            # Get the latest test result to determine personality type
            test_result = db.session.query(PersonalityTestResult).filter(
                PersonalityTestResult.member_id == current_user.id
            ).order_by(PersonalityTestResult.date_test_taken.desc()).first()
            
            if test_result and test_result.personality:
                try:
                    from cof.utils.career_generator import generate_career_compatibility
                    # Generate careers based on personality - this will replace any existing ones
                    generate_career_compatibility(current_user.id, test_result.personality.code, update_existing=True)
                    # Re-query after generation
                    availableCareeer = db.session.query(compatibility_career).filter_by(
                        member_id=current_user.id
                    ).order_by(compatibility_career.career_rank.asc()).all()
                except Exception as e:
                    import logging
                    logging.error(f"Failed to generate career compatibility on-demand for user {current_user.id}: {e}")
        showChart = True
        careers = []
        plotData = []
        ranks = []
        career_commentaries = []
        personality_code = None
        
        # Get personality code from latest test result for commentary generation
        test_result = db.session.query(PersonalityTestResult).filter(
            PersonalityTestResult.member_id == current_user.id
        ).order_by(PersonalityTestResult.date_test_taken.desc()).first()
        
        if test_result and test_result.personality:
            personality_code = test_result.personality.code
        
        # Pre-load all cache entries for this personality type to speed up lookups
        cache_map = {}
        if personality_code:
            try:
                from cof.models.model import career_commentary_cache
                cached_entries = db.session.query(career_commentary_cache).filter_by(
                    personality_code=personality_code.upper()
                ).all()
                # Create a map: (career_name, rank) -> commentary
                for entry in cached_entries:
                    cache_map[(entry.career_name, entry.rank)] = entry.commentary
                import logging
                logging.info(f"Pre-loaded {len(cache_map)} cached commentaries for {personality_code}")
            except Exception as e:
                import logging
                logging.warning(f"Failed to pre-load cache: {e}")
        
        i = 0
        total_careers = len(availableCareeer)
        for career in availableCareeer:
            myDict = {
                "x": i-0.3,
                "x2": i+0.3,
                "y":  career.career_rank-1 , 
                "name" :  career.career
            }
            i += 1
            rnk = f"Rank {career.career_rank}"
            if(not len(ranks) or ranks[-1] != rnk): ranks.append(rnk)
            careers.append(career.career)
            plotData.append(myDict)
            
            # Generate commentary for each career (prioritize top 5 for performance)
            commentary = None
            skip_commentary = request.args.get('skip_commentary', 'false').lower() == 'true'
            if not skip_commentary and personality_code:
                # Check cache first (from pre-loaded map)
                cache_key = (career.career, career.career_rank)
                if cache_key in cache_map:
                    commentary = cache_map[cache_key]
                    import logging
                    logging.info(f"Cache hit (pre-loaded) for {career.career} (rank {career.career_rank})")
                # Only generate AI commentary for top 5 careers to reduce API calls and speed up loading
                elif career.career_rank <= 5:
                    try:
                        from cof.utils.career_commentary import generate_career_commentary
                        commentary = generate_career_commentary(
                            personality_code, 
                            career.career, 
                            career.career_rank, 
                            total_careers
                        )
                    except Exception as e:
                        import logging
                        logging.error(f"Error generating commentary for {career.career}: {e}")
                        # Use fallback
                        from cof.utils.career_commentary import generate_fallback_commentary
                        commentary = generate_fallback_commentary(
                            personality_code, 
                            career.career, 
                            career.career_rank, 
                            total_careers
                        )
                else:
                    # For lower-ranked careers, use simple fallback
                    from cof.utils.career_commentary import generate_fallback_commentary
                    commentary = generate_fallback_commentary(
                        personality_code, 
                        career.career, 
                        career.career_rank, 
                        total_careers
                    )
            elif skip_commentary:
                # If skipping commentary, use fallback for all
                from cof.utils.career_commentary import generate_fallback_commentary
                commentary = generate_fallback_commentary(
                    personality_code or 'USER', 
                    career.career, 
                    career.career_rank, 
                    total_careers
                )
            
            career_commentaries.append({
                'career': career.career,
                'rank': career.career_rank,
                'commentary': commentary or f"This career is ranked #{career.career_rank} based on your personality type."
            })

        if(len(availableCareeer) == 0) : showChart = False
        
        # Generate overall summary if we have careers (check cache first for speed)
        summary_commentary = None
        skip_commentary = request.args.get('skip_commentary', 'false').lower() == 'true'
        if not skip_commentary and personality_code and len(careers) > 0:
            # Check cache first for summary (faster than API call)
            try:
                import hashlib
                from cof.models.model import career_summary_cache
                careers_str = ','.join(sorted(careers))
                careers_hash = hashlib.md5(careers_str.encode()).hexdigest()
                cached_summary = db.session.query(career_summary_cache).filter_by(
                    personality_code=personality_code.upper(),
                    careers_hash=careers_hash
                ).first()
                
                if cached_summary:
                    summary_commentary = cached_summary.summary
                    import logging
                    logging.info(f"Cache hit for summary {personality_code} - {len(careers)} careers")
                else:
                    # Not in cache, generate via API
                    from cof.utils.career_commentary import generate_career_summary
                    summary_commentary = generate_career_summary(personality_code, careers)
            except Exception as e:
                import logging
                logging.error(f"Error generating career summary: {e}")
                # Try API as fallback
                try:
                    from cof.utils.career_commentary import generate_career_summary
                    summary_commentary = generate_career_summary(personality_code, careers)
                except Exception as e2:
                    logging.error(f"API fallback also failed: {e2}")

        # Safely get user name, fallback to avatar_name or email if name is not available
        user_name = getattr(current_user, 'name', None) or getattr(current_user, 'avatar_name', None) or getattr(current_user, 'email', 'User')
        
        # Get current date for report footer
        from datetime import datetime
        report_date = datetime.now().strftime("%B %d, %Y")
        
        return render_template('home/careerCompatibility.html', 
                             careers=careers, 
                             plotData=plotData, 
                             ranks=ranks, 
                             name=user_name, 
                             showChart=showChart,
                             career_commentaries=career_commentaries,
                             summary_commentary=summary_commentary,
                             personality_code=personality_code,
                             report_date=report_date)
    except Exception as e:
        import logging
        import traceback
        logging.error(f"Error in careerCompatibility route: {e}")
        logging.error(traceback.format_exc())
        # Rollback any failed transaction
        db.session.rollback()
        # Return a safe error response
        user_name = getattr(current_user, 'name', None) or getattr(current_user, 'avatar_name', None) or getattr(current_user, 'email', 'User')
        return render_template('home/careerCompatibility.html', careers=[], plotData=[], ranks=[], name=user_name, showChart=False), 500


@home.route('/sendByMe//<int:user_id>')
@login_required
def sendByMe(user_id):
    if(current_user.id != int(user_id)): abort(403)
    pendingReqs = db.session.query(personality_share_results_with).filter(and_(personality_share_results_with.member_1_id == user_id, personality_share_results_with.approved_by_2 == 0)).all()
    showTable = True ; 
    if(len(pendingReqs) == 0) : showTable = False 
    emails = reqNames(pendingReqs)[2] 
    return render_template('home/sendByMe.html' , pendingReqs = pendingReqs , showTable = showTable , emails = emails , user_id = user_id , curr_user=current_user.name)


@home.route('/otherGoodWeb')
def otherGoodWeb():

    websites = db.session.query(list_of_other_good_websites).all() 
     
    return render_template('home/otherGoodWebsites.html' , websites = websites)


@home.route('/donors_hall_of_fame')
def donors():

    donors = db.session.query(donors_hall_of_fame).order_by(donors_hall_of_fame.donated_on.desc()).all()
    
    # Calculate statistics
    total_donors = len(donors)
    total_donated = sum(d.donation for d in donors) if donors else 0
    average_donation = total_donated / total_donors if total_donors > 0 else 0
     
    return render_template('home/donors.html', 
                         donors=donors,
                         total_donors=total_donors,
                         total_donated=total_donated,
                         average_donation=average_donation)


@home.route('/ramayan')
def ramayan():
    """Ramcharitmanas 30-minute satsang guide - served at /ramayan (no static in URL)"""
    return render_template('resources/ramayan.html')


@home.route('/makechoice_village.html')
def makechoice_village():
    return send_from_directory(current_app.static_folder, 'makechoice_village.html')


@home.route('/village')
def village_no_extension():
    return redirect(url_for('home.village'), code=301)


@home.route('/village.html')
def village():
    return render_template('static/village.html')


@home.route('/llm-index')
def llm_index_legacy():
    return redirect(url_for('llm.index'), code=301)


@home.route('/personality-test')
def personality_test():
    """SEO-optimized personality test landing page"""
    return render_template('public/personality-test.html')


@home.route('/donate')
def donate():
    """Main donation page - Mental health crisis, AI job loss, layoffs, stress"""
    from datetime import datetime
    # Auto-rotate social preview image daily (1-5), with optional ?img=1..5 override.
    default_img = str((datetime.utcnow().timetuple().tm_yday % 5) + 1)
    selected_img = request.args.get('img', default_img)
    if selected_img not in ['1', '2', '3', '4', '5']:
        selected_img = default_img
    return render_template('public/donate_mental_health.html', social_img=selected_img)


@home.route('/donate-teen-suicide')
def donate_teen_suicide():
    """Teen suicide prevention donation page"""
    from datetime import datetime
    # Keep behavior consistent with /donate image rotation.
    default_img = str((datetime.utcnow().timetuple().tm_yday % 5) + 1)
    selected_img = request.args.get('img', default_img)
    if selected_img not in ['1', '2', '3', '4', '5']:
        selected_img = default_img
    return render_template('public/donate.html', social_img=selected_img)


@home.route('/donate-mental-health')
def donate_mental_health():
    """Redirect to main donate page"""
    from flask import redirect, url_for
    return redirect(url_for('home.donate'), code=301)


@home.route('/donate/stripe-checkout', methods=['POST'])
def stripe_checkout():
    """Create Stripe checkout session for donations"""
    from flask import jsonify
    import os
    import json as json_module
    
    try:
        # Load Stripe config, preferring STRIPE_SECRET_KEY env var over the config file
        from cof.stripe_config import load_stripe_config
        stripe_config = load_stripe_config()
        if not stripe_config or not stripe_config.get('secret_key'):
            return jsonify({'error': 'Stripe not configured'}), 500

        # Use stripe Python library
        try:
            import stripe
            stripe.api_key = stripe_config['secret_key']
            
            # Get donation amount and type from request
            data = request.get_json()
            if not data:
                return jsonify({'error': 'No data provided'}), 400
            
            amount = int(data.get('amount', 25)) * 100  # Convert to cents
            donation_type = data.get('type', 'one-time')  # 'one-time' or 'monthly'
            
            # Create checkout session based on donation type
            if donation_type == 'monthly':
                # Monthly recurring donation
                session = stripe.checkout.Session.create(
                    payment_method_types=['card'],
                    line_items=[{
                        'price_data': {
                            'currency': 'usd',
                            'product_data': {
                                'name': 'Monthly Donation to Changing Our Futures',
                                'description': 'Monthly recurring support for youth empowerment and mental health',
                            },
                            'unit_amount': amount,
                            'recurring': {
                                'interval': 'month',
                            },
                        },
                        'quantity': 1,
                    }],
                    mode='subscription',
                    success_url=request.host_url + 'donate/success?session_id={CHECKOUT_SESSION_ID}&type=monthly',
                    cancel_url=request.host_url + 'donate/cancel',
                    metadata={
                        'organization': 'Changing Our Futures',
                        'ein': '47-1878490',
                        'donation_type': 'monthly-recurring'
                    }
                )
            else:
                # One-time donation
                session = stripe.checkout.Session.create(
                    payment_method_types=['card'],
                    line_items=[{
                        'price_data': {
                            'currency': 'usd',
                            'product_data': {
                                'name': 'Donation to Changing Our Futures',
                                'description': 'Supporting youth empowerment and mental health',
                            },
                            'unit_amount': amount,
                        },
                        'quantity': 1,
                    }],
                    mode='payment',
                    success_url=request.host_url + 'donate/success?session_id={CHECKOUT_SESSION_ID}',
                    cancel_url=request.host_url + 'donate/cancel',
                    metadata={
                        'organization': 'Changing Our Futures',
                        'ein': '47-1878490',
                        'donation_type': 'one-time'
                    }
                )
            
            return jsonify({'sessionId': session.id, 'url': session.url})
        except ImportError as ie:
            return jsonify({'error': f'Stripe library not installed: {str(ie)}'}), 500
        except stripe.StripeError as se:
            return jsonify({'error': f'Stripe error: {str(se)}'}), 500
            
    except Exception as e:
        return jsonify({'error': f'Server error: {str(e)}'}), 500


@home.route('/donate/success')
def donate_success():
    """Donation success page"""
    session_id = request.args.get('session_id')
    return render_template('public/donate_success.html', session_id=session_id)


@home.route('/donate/cancel')
def donate_cancel():
    """Donation cancelled page"""
    return render_template('public/donate_cancel.html')


@home.route('/api/generate-ads', methods=['GET'])
def generate_ads():
    """Generate dynamic ad messages based on site content"""
    import random
    from flask import jsonify, request
    
    # Get parameters
    count = int(request.args.get('count', 5))
    category = request.args.get('category', None)
    template_type = request.args.get('type', None)
    platform = request.args.get('platform', None)
    
    # Import the ad generator
    import sys
    sys.path.insert(0, '/var/www/cof')
    from generate_dynamic_ads import generate_multiple_ads, generate_platform_specific_ads
    
    if platform:
        platform_ads = generate_platform_specific_ads()
        if platform in platform_ads:
            return jsonify({
                'success': True,
                'platform': platform,
                'ads': platform_ads[platform][:count]
            })
    
    ads = generate_multiple_ads(count, template_type, category)
    return jsonify({
        'success': True,
        'count': len(ads),
        'ads': ads
    })


@home.route('/donate/webhook', methods=['POST'])
def donate_webhook():
    """Handle Stripe webhook events for donation receipts"""
    from flask import jsonify
    import os
    import json as json_module
    from datetime import datetime
    
    try:
        # Load Stripe config, preferring STRIPE_SECRET_KEY/STRIPE_WEBHOOK_SECRET env vars
        from cof.stripe_config import load_stripe_config
        stripe_config = load_stripe_config()
        if not stripe_config or not stripe_config.get('secret_key'):
            return jsonify({'error': 'Stripe not configured'}), 500

        import stripe
        stripe.api_key = stripe_config['secret_key']

        # Get webhook payload and signature
        payload = request.data
        sig_header = request.headers.get('Stripe-Signature')
        webhook_secret = stripe_config['webhook_secret']
        
        try:
            # Verify webhook signature
            event = stripe.Webhook.construct_event(
                payload, sig_header, webhook_secret
            )
        except ValueError as e:
            # Invalid payload
            return jsonify({'error': 'Invalid payload'}), 400
        except stripe.SignatureVerificationError:
            return jsonify({'error': 'Invalid signature'}), 400
        
        # Handle the event
        if event['type'] == 'checkout.session.completed':
            session = event['data']['object']
            
            # Get customer email and payment details
            customer_email = session.get('customer_details', {}).get('email')
            amount = session.get('amount_total', 0) / 100  # Convert from cents
            donation_type = session.get('metadata', {}).get('donation_type', 'one-time')
            
            if customer_email:
                # Send donation receipt email
                send_donation_receipt(
                    email=customer_email,
                    amount=amount,
                    donation_type=donation_type,
                    session_id=session.get('id'),
                    payment_intent=session.get('payment_intent')
                )
        
        elif event['type'] == 'invoice.payment_succeeded':
            # Handle successful recurring payment
            invoice = event['data']['object']
            customer_email = invoice.get('customer_email')
            amount = invoice.get('amount_paid', 0) / 100
            
            if customer_email and invoice.get('billing_reason') == 'subscription_cycle':
                # This is a recurring payment (not the first one)
                send_donation_receipt(
                    email=customer_email,
                    amount=amount,
                    donation_type='monthly-recurring',
                    session_id=invoice.get('id'),
                    payment_intent=invoice.get('payment_intent')
                )
        
        return jsonify({'success': True}), 200
        
    except Exception as e:
        print(f"Webhook error: {str(e)}")
        return jsonify({'error': str(e)}), 500


def send_donation_receipt(email, amount, donation_type, session_id, payment_intent):
    """Send donation receipt email to donor"""
    from datetime import datetime
    
    # Format donation type
    if donation_type == 'monthly-recurring':
        donation_desc = 'Monthly Recurring Donation'
        frequency = 'This donation will automatically renew each month.'
    else:
        donation_desc = 'One-Time Donation'
        frequency = 'This is a one-time donation.'
    
    # Current date
    date_str = datetime.now().strftime('%B %d, %Y')
    
    # Email subject
    subject = f'Thank You for Your ${amount:.2f} Donation to Changing Our Futures'
    
    # Plain text body
    mail_body = f"""
Dear Generous Donor,

Thank you for your ${amount:.2f} donation to Changing Our Futures!

Your generosity helps us provide FREE resources to 15,000+ youth every month, preventing crises before they happen.

DONATION DETAILS:
------------------
Amount: ${amount:.2f}
Type: {donation_desc}
Date: {date_str}
Transaction ID: {payment_intent or session_id}

TAX INFORMATION:
------------------
Changing Our Futures is a 501(c)(3) nonprofit organization.
EIN: 47-1878490

Your donation is 100% tax-deductible. Please keep this email as your official receipt for tax purposes.

{frequency}

YOUR IMPACT:
------------------
• $50 helps a struggling teen find hope when depression feels overwhelming
• $100 guides a lost youth to discover their true purpose and potential
• $250 transforms 25 young lives from confusion to clarity
• $500 prevents suicide and saves lives by reaching youth before crisis hits

We prevent crises, not just respond to them. Your donation doesn't just heal wounds—it prevents them from happening.

Questions? Contact us:
• Email: admin@makechoice.org
• Phone: (925) 621-8636
• Website: https://www.makechoice.org

With gratitude,
The Changing Our Futures Team

---
My Choice = My Future
"""
    
    # HTML body
    mail_html = f"""
<!DOCTYPE html>
<html>
<head>
    <style>
        body {{ font-family: Arial, sans-serif; line-height: 1.6; color: #333; }}
        .container {{ max-width: 600px; margin: 0 auto; padding: 20px; }}
        .header {{ background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; padding: 30px; text-align: center; border-radius: 10px 10px 0 0; }}
        .content {{ background: #ffffff; padding: 30px; border: 1px solid #e0e0e0; }}
        .receipt-box {{ background: #f8f9fa; padding: 20px; border-left: 4px solid #667eea; margin: 20px 0; }}
        .amount {{ font-size: 2em; font-weight: bold; color: #667eea; }}
        .footer {{ background: #f8f9fa; padding: 20px; text-align: center; border-radius: 0 0 10px 10px; font-size: 0.9em; color: #666; }}
        .impact-box {{ background: #e8f5e9; padding: 15px; border-radius: 8px; margin: 15px 0; }}
        h2 {{ color: #667eea; }}
        .button {{ background: #667eea; color: white; padding: 12px 30px; text-decoration: none; border-radius: 5px; display: inline-block; margin: 10px 0; }}
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>💝 Thank You for Your Donation!</h1>
        </div>
        
        <div class="content">
            <p>Dear Generous Donor,</p>
            
            <p>Thank you for your <strong class="amount">${amount:.2f}</strong> donation to <strong>Changing Our Futures</strong>!</p>
            
            <p>Your generosity helps us provide <strong>FREE resources to 15,000+ youth every month</strong>, preventing crises before they happen.</p>
            
            <div class="receipt-box">
                <h2>📋 Donation Receipt</h2>
                <p><strong>Amount:</strong> ${amount:.2f}</p>
                <p><strong>Type:</strong> {donation_desc}</p>
                <p><strong>Date:</strong> {date_str}</p>
                <p><strong>Transaction ID:</strong> {payment_intent or session_id}</p>
            </div>
            
            <div class="receipt-box">
                <h2>💰 Tax Information</h2>
                <p><strong>Changing Our Futures</strong> is a 501(c)(3) nonprofit organization.</p>
                <p><strong>EIN:</strong> 47-1878490</p>
                <p>Your donation is <strong>100% tax-deductible</strong>. Please keep this email as your official receipt for tax purposes.</p>
                <p style="color: #666; font-size: 0.9em;">{frequency}</p>
            </div>
            
            <div class="impact-box">
                <h2>🎯 Your Impact</h2>
                <ul>
                    <li>💚 <strong>$50</strong> helps a struggling teen find hope when depression feels overwhelming</li>
                    <li>🌟 <strong>$100</strong> guides a lost youth to discover their true purpose and potential</li>
                    <li>✨ <strong>$250</strong> transforms 25 young lives from confusion to clarity</li>
                    <li>🛡️ <strong>$500</strong> prevents suicide and saves lives by reaching youth before crisis hits</li>
                </ul>
                <p style="margin-top: 15px; font-weight: bold; color: #2e7d32;">
                    We prevent crises, not just respond to them. Your donation doesn't just heal wounds—it prevents them from happening.
                </p>
            </div>
            
            <p style="margin-top: 30px;">Questions? Contact us:</p>
            <ul>
                <li>📧 Email: <a href="mailto:admin@makechoice.org">admin@makechoice.org</a></li>
                <li>📞 Phone: (925) 621-8636</li>
                <li>🌐 Website: <a href="https://www.makechoice.org">makechoice.org</a></li>
            </ul>
            
            <p style="margin-top: 30px; font-size: 1.1em;">With gratitude,<br><strong>The Changing Our Futures Team</strong></p>
        </div>
        
        <div class="footer">
            <p><strong>My Choice = My Future</strong></p>
            <p>Changing Our Futures</p>
            <p style="margin-top:12px;font-size:0.9em;">
                <a href="https://www.makechoice.org/donate" style="color:#407bff;text-decoration:none;font-weight:600;">Donate again</a>
            </p>
        </div>
    </div>
</body>
</html>
"""
    
    try:
        send_mail(
            subject=subject,
            mail_body=mail_body,
            mail_html=mail_html,
            sender='admin@makechoice.org',
            recipients=[email],
            cc=['prmail2100@gmail.com']
        )
        print(f"Receipt sent to {email} for ${amount:.2f} donation")
    except Exception as e:
        print(f"Error sending receipt to {email}: {str(e)}")