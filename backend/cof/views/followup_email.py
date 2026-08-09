from datetime import datetime
from flask.globals import current_app
from flask import render_template
from sqlalchemy import false
from cof.mail_management import send_mail
from cof.models.model import MemberIssue
from cof.models.model import db
from dateutil import tz

def should_send_email(member_issue):
    elapsed_time = datetime.now(tz=tz.UTC).date() - member_issue.date_take.date()
    if elapsed_time.days % 15 == 0:
        return True
    return False

def send_email(member_issue, app):
    subject = 'Quick check-in on your concern'
    mail_body = (
        f"Hi {member_issue.member.name},\n\n"
        f"Any progress on your concern?\n\n"
        f"Your concern: {member_issue.issue.name}\n\n"
        f"View updates: https://www.makechoice.org/login"
    )
    mail_html = render_template('email/email.html', issue_id=member_issue.issue_id, member_issue=member_issue, app=app)
    sender='admin@makechoice.org'
    recipients=[member_issue.member.email]
    cc=['']
    send_mail(subject=subject, mail_body=mail_body, mail_html=mail_html, sender=sender, recipients=recipients, cc=cc, marketing=True, unsubscribe_email=member_issue.member.email)

def email_scheduler(app):
    with app.app_context():
        member_issues = db.session.query(MemberIssue).all()
        member_id_dict = {}
        for member_issue in member_issues:
            if not member_issue.is_solved:
                if should_send_email(member_issue):
                    if member_issue.member_id not in member_id_dict:
                        member_id_dict[member_issue.member_id] = member_issue.issue.name
                        send_email(member_issue, app)
        