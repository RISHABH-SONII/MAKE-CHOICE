LOGIN_URL = "https://www.makechoice.org/login"
TEST_URL = "https://www.makechoice.org/test"
POLLS_URL = "https://www.makechoice.org/polls"
FORUM_URL = "https://www.makechoice.org/forum/"
DONATE_URL = "https://www.makechoice.org/donate"
PREFS_URL = "https://www.makechoice.org/email-preferences"
LOGO_URL = (
    "https://uploads-ssl.webflow.com/621b252a92e1097327f87039/"
    "621b254b14d082e27bdf8da5_main_logo.png"
)
BRAND_BLUE = "#407bff"
BRAND_BLUE_DARK = "#2b6fe0"
BRAND_TEAL = "#2b8cc9"
LOGO_WIDTH = 200
BODY_BG = "#f0f4f8"
CARD_MAX = 560


def _logo_header():
    return f"""
        <tr>
          <td style="background:#ffffff;padding:14px 20px 12px 20px;text-align:center;border-bottom:2px solid {BRAND_BLUE};">
            <img src="{LOGO_URL}" alt="MakeChoice.org" width="{LOGO_WIDTH}"
                 style="display:block;margin:0 auto;height:auto;max-width:92%;line-height:0;">
          </td>
        </tr>"""


def _footer_links_html(prefix_links=""):
    def _link(url, label):
        return (
            f'<a href="{url}" style="color:{BRAND_BLUE};text-decoration:none;font-weight:600;">'
            f"{label}</a>"
        )

    parts = []
    if prefix_links:
        parts.append(prefix_links.strip())
    parts.append(_link(DONATE_URL, "Donate"))
    parts.append(_link(PREFS_URL, "Email preferences"))
    return " &nbsp;·&nbsp; ".join(parts)


def _email_footer(footer_note, prefix_links=""):
    return f"""
        <tr>
          <td style="padding:14px 24px 18px 24px;background:#f8fafc;border-top:1px solid #e2e8f0;text-align:center;font-size:12px;color:#64748b;line-height:1.7;">
            {footer_note}<br>
            {_footer_links_html(prefix_links)}
          </td>
        </tr>"""


def _cta_button(text, url):
    return f"""
            <table role="presentation" cellpadding="0" cellspacing="0" width="100%">
              <tr><td align="center" style="padding:4px 0 20px 0;">
                <a href="{url}" style="display:inline-block;padding:15px 36px;background:{BRAND_BLUE};color:#ffffff;text-decoration:none;border-radius:8px;font-size:15px;font-weight:700;letter-spacing:0.02em;">{text}</a>
              </td></tr>
            </table>
            <p style="margin:0;font-size:11px;color:#94a3b8;line-height:1.5;text-align:center;">
              <a href="{url}" style="color:{BRAND_BLUE};text-decoration:none;word-break:break-all;">{url}</a>
            </p>"""


def _highlights_table(highlights):
    if not highlights:
        return "", ""
    rows = "".join(
        f'<tr>'
        f'<td style="padding:12px 16px;font-size:12px;color:#64748b;font-weight:600;'
        f'width:36%;border-top:1px solid #e2e8f0;">{h["label"]}</td>'
        f'<td style="padding:12px 16px;font-size:15px;color:#1e293b;font-weight:600;'
        f'border-top:1px solid #e2e8f0;">{h["value"]}</td>'
        f'</tr>'
        for h in highlights
    )
    html = (
        f'<table role="presentation" cellpadding="0" cellspacing="0" width="100%" '
        f'style="margin:0 0 22px 0;background:#ffffff;border:1px solid #e2e8f0;'
        f'border-radius:8px;overflow:hidden;">{rows}</table>'
    )
    text = "\n".join(f"{h['label']}: {h['value']}" for h in highlights) + "\n\n"
    return html, text


def _badge_html(badge):
    if not badge:
        return "", ""
    color = badge.get("color", BRAND_BLUE)
    text = badge["text"]
    html = (
        f'<span style="display:inline-block;margin:0 0 18px 0;padding:6px 14px;'
        f'background:{color}14;color:{color};border:1px solid {color}55;'
        f'border-radius:6px;font-size:11px;font-weight:700;letter-spacing:0.05em;'
        f'text-transform:uppercase;">{text}</span>'
    )
    return html, f"[{text}] "


def _notification_email(
    title,
    greeting_name,
    headline,
    cta_text,
    cta_url=LOGIN_URL,
    highlights=None,
    badge=None,
    footer_note=None,
):
    highlights = highlights or []
    footer_note = footer_note or "Changing Our Futures · My Choice = My Future"

    badge_html, badge_text = _badge_html(badge)
    highlights_html, highlights_text = _highlights_table(highlights)

    mail_html = f"""
<!DOCTYPE html>
<html lang="en">
<head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"></head>
<body style="margin:0;padding:0;background:{BODY_BG};font-family:Arial,Helvetica,sans-serif;">
  <table role="presentation" cellpadding="0" cellspacing="0" width="100%" style="background:{BODY_BG};padding:16px 12px;">
    <tr><td align="center">
      <table role="presentation" cellpadding="0" cellspacing="0" width="100%" style="max-width:{CARD_MAX}px;background:#ffffff;border-radius:12px;overflow:hidden;border:1px solid #e2e8f0;">
        {_logo_header()}
        <tr>
          <td style="padding:22px 28px 20px 28px;">
            <p style="margin:0 0 10px 0;font-size:14px;color:#64748b;">Hi {greeting_name},</p>
            <p style="margin:0 0 18px 0;font-size:19px;font-weight:700;color:#1e293b;line-height:1.4;">{headline}</p>
            {badge_html}
            {highlights_html}
            {_cta_button(cta_text, cta_url)}
          </td>
        </tr>
        {_email_footer(footer_note)}
      </table>
    </td></tr>
  </table>
</body>
</html>
"""

    mail_body = (
        f"Hi {greeting_name},\n\n"
        f"{badge_text}{headline}\n\n"
        f"{highlights_text}"
        f"{cta_text}: {cta_url}\n\n"
        f"{footer_note}\n\n"
        f"Donate: {DONATE_URL}\n"
        f"Email preferences: {PREFS_URL}"
    )
    return mail_body, mail_html


def compatibility_invite_email(recipient_name, inviter_name):
    return _notification_email(
        title="Compatibility Invite",
        greeting_name=recipient_name,
        headline=f"{inviter_name} wants to compare personalities with you.",
        highlights=[{"label": "Invited by", "value": inviter_name}],
        cta_text="View Invite",
        footer_note="Someone sent you a compatibility invite on MakeChoice.",
    )


def compatibility_accepted_email(recipient_name, accepter_name):
    return _notification_email(
        title="Invite Accepted",
        greeting_name=recipient_name,
        headline=f"{accepter_name} accepted your compatibility invite.",
        cta_text="See Your Chart",
    )


def team_admin_assigned_email(recipient_name, company_name):
    return _notification_email(
        title="You're a Team Admin",
        greeting_name=recipient_name,
        headline=f"You're now admin of {company_name}.",
        highlights=[{"label": "Team", "value": company_name}],
        cta_text="Manage Team",
    )


def quiz_reminder_email(recipient_name):
    return _notification_email(
        title="Quiz Ready",
        greeting_name=recipient_name,
        headline="Your 30-day personality quiz window is open.",
        badge={"text": "Eligible now", "color": "#16a34a"},
        cta_text="Take Quiz",
    )


def first_quiz_nudge_email(recipient_name, test_url=TEST_URL):
    return _notification_email(
        title="Start Your Quiz",
        greeting_name=recipient_name,
        headline="Your MakeChoice account is ready — take the free personality quiz next.",
        highlights=[
            {"label": "Time", "value": "About 10–15 minutes"},
            {"label": "Result", "value": "Your MBTI type + career & compatibility insights"},
        ],
        badge={"text": "Next step", "color": "#407bff"},
        cta_text="Take the Free Quiz",
        cta_url=test_url,
        footer_note="Changing Our Futures · My Choice = My Future",
    )


def weekly_digest_email(recipient_name, items=None, week_label=None):
    """
    Content digest: polls, forum posts, good links.
    items: list of dicts with keys title, url, kind (optional), summary (optional)
    """
    items = items or []
    week_label = week_label or "This week on MakeChoice"
    highlights = []
    for item in items[:6]:
        kind = (item.get("kind") or "Update").strip()
        title = (item.get("title") or "Untitled").strip()
        summary = (item.get("summary") or "").strip()
        value = title if not summary else f"{title} — {summary}"
        if len(value) > 140:
            value = value[:137].rstrip() + "…"
        highlights.append({"label": kind, "value": value})

    if not highlights:
        highlights = [
            {"label": "Explore", "value": "Live polls, Choice Rx forum, and curated links await you."}
        ]

    # Prefer first item URL when available, else polls hub
    cta_url = POLLS_URL
    for item in items:
        url = (item.get("url") or "").strip()
        if url:
            cta_url = url
            break

    return _notification_email(
        title="Weekly Digest",
        greeting_name=recipient_name,
        headline=week_label,
        highlights=highlights,
        badge={"text": "Digest", "color": "#2b8cc9"},
        cta_text="Open MakeChoice",
        cta_url=cta_url,
        footer_note="You're getting this because you opted in · Manage preferences anytime",
    )


def team_join_submitted_email(recipient_name, company_name):
    return _notification_email(
        title="Join Request Sent",
        greeting_name=recipient_name,
        headline=f"Your request to join {company_name} is in review.",
        highlights=[{"label": "Team", "value": company_name}],
        badge={"text": "Pending", "color": "#d97706"},
        cta_text="Check Status",
    )


def team_join_admin_review_email(admin_name, requester_name, company_name):
    return _notification_email(
        title="New Join Request",
        greeting_name=admin_name,
        headline=f"{requester_name} wants to join your team.",
        highlights=[
            {"label": "Requester", "value": requester_name},
            {"label": "Team", "value": company_name},
        ],
        badge={"text": "Action needed", "color": "#dc2626"},
        cta_text="Review Request",
    )


def team_join_approved_email(recipient_name, company_name):
    return _notification_email(
        title="You're In!",
        greeting_name=recipient_name,
        headline=f"Welcome to {company_name}.",
        highlights=[{"label": "Team", "value": company_name}],
        badge={"text": "Approved", "color": "#16a34a"},
        cta_text="Get Started",
    )


def followup_checkin_email(recipient_name, issue_name, login_url=LOGIN_URL):
    return _notification_email(
        title="Quick Check-In",
        greeting_name=recipient_name,
        headline="Any progress on your concern?",
        highlights=[{"label": "Your concern", "value": issue_name}],
        cta_text="View Updates",
        cta_url=login_url,
        footer_note="We're here when you need us · My Choice = My Future",
    )


def account_confirmation_email(name, confirmation_url):
    return _notification_email(
        title="Welcome to MakeChoice",
        greeting_name=name,
        headline="One tap to activate your account.",
        cta_text="Activate Account",
        cta_url=confirmation_url,
        footer_note="Didn't sign up? You can ignore this email.",
    )


def password_reset_email(reset_url):
    return _notification_email(
        title="Password Reset",
        greeting_name="there",
        headline="Reset your password — link expires in 24 hours.",
        cta_text="Reset Password",
        cta_url=reset_url,
        badge={"text": "Expires in 24h", "color": "#d97706"},
        footer_note="Didn't request this? Your password stays the same.",
    )


def team_member_removal_email(recipient_name, team_name):
    return _notification_email(
        title="Team Update",
        greeting_name=recipient_name,
        headline=f"You've been removed from {team_name}.",
        highlights=[{"label": "Former team", "value": team_name}],
        cta_text="Browse Teams",
        footer_note="You can join any open team at any time.",
    )


def contact_form_email(name, email, subject, message):
    mail_html = f"""
<!DOCTYPE html>
<html lang="en">
<head><meta charset="utf-8"></head>
<body style="margin:0;padding:16px 12px;background:{BODY_BG};font-family:Arial,sans-serif;">
  <table role="presentation" cellpadding="0" cellspacing="0" width="100%" style="max-width:{CARD_MAX}px;margin:0 auto;background:#fff;border-radius:12px;overflow:hidden;border:1px solid #e2e8f0;">
    {_logo_header()}
    <tr><td style="padding:22px 28px;">
      <p style="margin:0 0 16px 0;font-size:17px;font-weight:700;color:#1e293b;">New contact message</p>
      <table role="presentation" width="100%" style="background:#f8fafc;border:1px solid #e2e8f0;border-radius:8px;margin-bottom:16px;">
        <tr><td style="padding:12px 16px;font-size:12px;color:#64748b;border-bottom:1px solid #e2e8f0;">From</td><td style="padding:12px 16px;font-size:15px;font-weight:600;color:#1e293b;border-bottom:1px solid #e2e8f0;">{name}</td></tr>
        <tr><td style="padding:12px 16px;font-size:12px;color:#64748b;border-bottom:1px solid #e2e8f0;">Email</td><td style="padding:12px 16px;font-size:14px;border-bottom:1px solid #e2e8f0;"><a href="mailto:{email}" style="color:{BRAND_BLUE};">{email}</a></td></tr>
        <tr><td style="padding:12px 16px;font-size:12px;color:#64748b;">Subject</td><td style="padding:12px 16px;font-size:15px;font-weight:600;color:#1e293b;">{subject}</td></tr>
      </table>
      <p style="margin:0 0 8px 0;font-size:12px;color:#64748b;font-weight:600;text-transform:uppercase;letter-spacing:0.04em;">Message</p>
      <p style="margin:0;padding:18px;background:#fff;border:1px solid #e2e8f0;border-radius:8px;font-size:14px;line-height:1.65;color:#334155;white-space:pre-wrap;">{message}</p>
    </td></tr>
    {_email_footer("Changing Our Futures · My Choice = My Future")}
  </table>
</body>
</html>
"""
    mail_body = f"From: {name} <{email}>\nSubject: {subject}\n\n{message}"
    return mail_body, mail_html


def forum_answer_email(author_name, question, answer_preview, post_url, unsubscribe_url=None):
    preview = answer_preview[:200] + ("..." if len(answer_preview) > 200 else "")
    prefix_links = ""
    if unsubscribe_url:
        prefix_links = (
            f'<a href="{unsubscribe_url}" style="color:{BRAND_BLUE};text-decoration:none;font-weight:600;">'
            f"Unsubscribe</a> &nbsp;·&nbsp; "
        )
    mail_html = f"""
<!DOCTYPE html>
<html lang="en">
<head><meta charset="utf-8"></head>
<body style="margin:0;padding:0;background:{BODY_BG};font-family:Arial,Helvetica,sans-serif;">
  <table role="presentation" cellpadding="0" cellspacing="0" width="100%" style="background:{BODY_BG};padding:16px 12px;">
    <tr><td align="center">
      <table role="presentation" width="100%" style="max-width:{CARD_MAX}px;background:#fff;border-radius:12px;overflow:hidden;border:1px solid #e2e8f0;">
        {_logo_header()}
        <tr><td style="padding:22px 28px 20px 28px;">
          <p style="margin:0 0 10px 0;font-size:14px;color:#64748b;">Hi {author_name},</p>
          <p style="margin:0 0 18px 0;font-size:19px;font-weight:700;color:#1e293b;line-height:1.4;">Choice Rx has a new answer for you.</p>
          <table role="presentation" width="100%" style="background:#f8fafc;border:1px solid #e2e8f0;border-radius:8px;margin-bottom:14px;">
            <tr><td style="padding:16px;font-size:14px;color:#334155;line-height:1.55;">
              <span style="font-size:11px;font-weight:700;color:#64748b;text-transform:uppercase;letter-spacing:0.04em;">Your question</span><br>
              <em style="margin-top:8px;display:block;color:#1e293b;">"{question}"</em>
            </td></tr>
          </table>
          <table role="presentation" width="100%" style="background:#f0fdf4;border:1px solid #bbf7d0;border-radius:8px;margin-bottom:24px;">
            <tr><td style="padding:16px;font-size:14px;color:#334155;line-height:1.55;">
              <span style="font-size:11px;font-weight:700;color:#16a34a;text-transform:uppercase;letter-spacing:0.04em;">Answer preview</span><br>
              {preview}
            </td></tr>
          </table>
          {_cta_button("View Full Answer", post_url)}
        </td></tr>
        {_email_footer("Changing Our Futures · My Choice = My Future", prefix_links)}
      </table>
    </td></tr>
  </table>
</body>
</html>
"""
    mail_body = (
        f"Hi {author_name},\n\nYour question was answered.\n\nQuestion: {question}\n\n"
        f"View: {post_url}\n\nDonate: {DONATE_URL}"
    )
    return mail_body, mail_html


def poll_winner_email(user_name, poll_title, poll_reward, winners_url):
    mail_html = f"""
<!DOCTYPE html>
<html lang="en">
<head><meta charset="utf-8"></head>
<body style="margin:0;padding:0;background:{BODY_BG};font-family:Arial,Helvetica,sans-serif;">
  <table role="presentation" cellpadding="0" cellspacing="0" width="100%" style="background:{BODY_BG};padding:16px 12px;">
    <tr><td align="center">
      <table role="presentation" width="100%" style="max-width:{CARD_MAX}px;background:#fff;border-radius:12px;overflow:hidden;border:1px solid #e2e8f0;">
        {_logo_header()}
        <tr><td style="padding:22px 28px 20px 28px;">
          <p style="margin:0 0 10px 0;font-size:14px;color:#64748b;">Hi {user_name},</p>
          <p style="margin:0 0 22px 0;font-size:19px;font-weight:700;color:#1e293b;line-height:1.4;">You're a scholarship winner.</p>
          <table role="presentation" width="100%" style="background:#fffbeb;border:1px solid #fde68a;border-radius:8px;margin-bottom:14px;">
            <tr><td style="padding:16px;text-align:center;">
              <span style="font-size:11px;font-weight:700;color:#b45309;text-transform:uppercase;letter-spacing:0.04em;">Award</span><br>
              <span style="font-size:28px;font-weight:700;color:#16a34a;display:block;margin:8px 0;">{poll_reward}</span>
            </td></tr>
          </table>
          <table role="presentation" width="100%" style="background:#f8fafc;border:1px solid #e2e8f0;border-radius:8px;margin-bottom:22px;">
            <tr><td style="padding:14px 16px;font-size:14px;color:#334155;"><span style="font-size:11px;font-weight:700;color:#64748b;text-transform:uppercase;">Poll</span><br>"{poll_title}"</td></tr>
          </table>
          <p style="margin:0 0 22px 0;font-size:14px;color:#475569;line-height:1.6;">Your response stood out. Thank you for sharing your thoughtful answer with our community.</p>
          {_cta_button("View Winners Circle", winners_url)}
        </td></tr>
        {_email_footer("Changing Our Futures · My Choice = My Future")}
      </table>
    </td></tr>
  </table>
</body>
</html>
"""
    mail_body = f"Hi {user_name},\n\nCongratulations! You won {poll_reward} for poll: {poll_title}\n\n{winners_url}"
    return mail_body, mail_html


# Registry for admin email previews (slug -> subject + generator)
EMAIL_PREVIEW_REGISTRY = {
    "account_confirmation": {
        "subject": "Changing Our Futures - Account Confirmation Link",
        "label": "Account Registration Verification",
        "generate": lambda: account_confirmation_email(
            "Alex", "https://www.makechoice.org/validate/sample-token"
        ),
    },
    "password_reset": {
        "subject": "Changing Our Futures - Account Password Change Link",
        "label": "Password Reset Link",
        "generate": lambda: password_reset_email(
            "https://www.makechoice.org/reset-password/sample-token"
        ),
    },
    "contact_form": {
        "subject": "Contact Form: Getting started with MakeChoice",
        "label": "Contact Form Submission",
        "generate": lambda: contact_form_email(
            "Jordan Lee",
            "jordan@example.com",
            "Getting started with MakeChoice",
            "Hi team,\n\nI'd love to learn more about bringing MakeChoice to our school district. Could someone reach out this week?\n\nThanks!",
        ),
    },
    "compatibility_invite": {
        "subject": "Changing Our Futures - Account UPDATE",
        "label": "Compatibility Invite Sent",
        "generate": lambda: compatibility_invite_email("Alex", "Sam"),
    },
    "compatibility_accepted": {
        "subject": "Changing Our Futures - Account UPDATE",
        "label": "Compatibility Invite Accepted",
        "generate": lambda: compatibility_accepted_email("Sam", "Alex"),
    },
    "team_join_submitted": {
        "subject": "Team Join Request",
        "label": "Team Join Request (User)",
        "generate": lambda: team_join_submitted_email("Alex", "Growth Team"),
    },
    "team_join_admin_review": {
        "subject": "Team Join Request - Admin Notification",
        "label": "Team Join Request (Admin)",
        "generate": lambda: team_join_admin_review_email("Admin Alex", "Jordan", "Growth Team"),
    },
    "team_join_approved": {
        "subject": "Changing Our Futures - Account UPDATE",
        "label": "Team Join Approved",
        "generate": lambda: team_join_approved_email("Jordan", "Growth Team"),
    },
    "team_admin_assigned": {
        "subject": "Changing Our Futures - Account UPDATE",
        "label": "Team Admin Assignment",
        "generate": lambda: team_admin_assigned_email("Alex", "Growth Team"),
    },
    "team_member_removal": {
        "subject": "Changing Our Futures - Account UPDATE",
        "label": "Team Member Removal",
        "generate": lambda: team_member_removal_email("Alex", "Growth Team"),
    },
    "poll_winner": {
        "subject": "Changing Our Futures - MakeChoice.org",
        "label": "Poll/Scholarship Winner",
        "generate": lambda: poll_winner_email(
            "Alex Rivera",
            "What does success mean to you?",
            "$50 Scholarship",
            "https://www.makechoice.org/winners/1",
        ),
    },
    "issue_followup": {
        "subject": "Quick check-in on your concern",
        "label": "Issue Follow-up",
        "generate": lambda: followup_checkin_email("Alex", "Managing anxiety at school"),
    },
    "quiz_reminder": {
        "subject": "Changing Our Futures - Quiz UPDATE",
        "label": "Personality Test Reminder",
        "generate": lambda: quiz_reminder_email("Alex"),
    },
    "first_quiz_nudge": {
        "subject": "Your next step on MakeChoice — take the free personality quiz",
        "label": "First Quiz Nudge (Trial)",
        "generate": lambda: first_quiz_nudge_email("Alex"),
    },
    "weekly_digest": {
        "subject": "This week on MakeChoice — polls, forum & links",
        "label": "Weekly Content Digest",
        "generate": lambda: weekly_digest_email(
            "Alex",
            [
                {
                    "kind": "Poll",
                    "title": "Who would you vote for?",
                    "url": "https://www.makechoice.org/polls/who_would_you_vote_for",
                    "summary": "Cast your vote and see how personalities differ.",
                },
                {
                    "kind": "Forum",
                    "title": "What can I do when I feel overwhelmed?",
                    "url": "https://www.makechoice.org/forum/posts/121",
                },
                {
                    "kind": "Link",
                    "title": "You are a product of your choices",
                    "url": "https://youtu.be/fC6QKjkhaZo",
                },
            ],
            week_label="Week of July 6 — highlights for you",
        ),
    },
    "forum_answer": {
        "subject": "Your Question Has Been Answered - MakeChoice.org",
        "label": "Forum Question Answered",
        "generate": lambda: forum_answer_email(
            "Alex",
            "How do I talk to my parents about career choices they disagree with?",
            "Start by finding a calm moment and framing the conversation around your goals, not their expectations. Share specific examples of paths you've researched and ask for their input on your plan rather than their approval of a single choice.",
            "https://www.makechoice.org/forum/posts/123",
        ),
    },
}


def build_email_preview(template_id):
    """Return (subject, mail_body, mail_html) for admin preview. Raises KeyError if unknown."""
    entry = EMAIL_PREVIEW_REGISTRY.get(template_id)
    if not entry:
        raise KeyError(template_id)

    mail_body, mail_html = entry["generate"]()
    return entry["subject"], mail_body, mail_html
