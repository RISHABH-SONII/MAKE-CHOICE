#!/usr/bin/env python3
"""Send sample notification emails for all shared templates."""
import smtplib
from email.mime.multipart import MIMEMultipart
from email.mime.text import MIMEText

from cof.utils.email_templates import (
    compatibility_invite_email,
    compatibility_accepted_email,
    team_admin_assigned_email,
    quiz_reminder_email,
    team_join_submitted_email,
    team_join_admin_review_email,
    team_join_approved_email,
)

MAIL_SERVER = "smtp.gmail.com"
MAIL_PORT = 465
MAIL_USERNAME = "admin@makechoice.org"
MAIL_PASSWORD = "aohofiihdnwyryix"
RECIPIENT = "prmail2100@gmail.com"


def send_sample(subject, body, html):
    msg = MIMEMultipart("alternative")
    msg["Subject"] = subject
    msg["From"] = MAIL_USERNAME
    msg["To"] = RECIPIENT
    msg.attach(MIMEText(body, "plain"))
    msg.attach(MIMEText(html, "html"))

    with smtplib.SMTP_SSL(MAIL_SERVER, MAIL_PORT) as server:
        server.login(MAIL_USERNAME, MAIL_PASSWORD)
        server.send_message(msg)


def main():
    samples = [
        ("Sample - Compatibility Invite", *compatibility_invite_email("Eric", "Shubham")),
        ("Sample - Compatibility Accepted", *compatibility_accepted_email("Shubham", "Eric")),
        ("Sample - Team Admin Assigned", *team_admin_assigned_email("Eric", "Growth Team")),
        ("Sample - Quiz Reminder", *quiz_reminder_email("Eric")),
        ("Sample - Team Join Submitted", *team_join_submitted_email("Eric", "Growth Team")),
        ("Sample - Team Join Admin Review", *team_join_admin_review_email("Admin Eric", "Shubham", "Growth Team")),
        ("Sample - Team Join Approved", *team_join_approved_email("Shubham", "Growth Team")),
    ]

    for subject, body, html in samples:
        send_sample(subject, body, html)
        print(f"Sent: {subject}")


if __name__ == "__main__":
    main()
