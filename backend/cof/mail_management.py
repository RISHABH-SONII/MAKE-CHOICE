import re
import uuid
from flask_mail import Mail, Message
from urllib.parse import quote

from cof.email_config import load_cof_email_config

admin_mail = 'admin@makechoice.org'
DEFAULT_MAIL_SENDER = 'admin@makechoice.org'
mail_settings = load_cof_email_config()
mail = Mail()


def _html_to_text_fallback(mail_html):
    """Create a readable plain-text fallback from HTML."""
    if not mail_html:
        return ""
    text = re.sub(r"<br\s*/?>", "\n", mail_html, flags=re.IGNORECASE)
    text = re.sub(r"</p\s*>", "\n\n", text, flags=re.IGNORECASE)
    text = re.sub(r"<[^>]+>", "", text)
    text = re.sub(r"\n{3,}", "\n\n", text)
    return text.strip()


def _unsubscribe_url(email):
    email = (email or '').strip()
    if not email:
        return 'https://www.makechoice.org/unsubscribe'
    return f'https://www.makechoice.org/unsubscribe?email={quote(email)}'


def init_app(app):
    app.config.update(mail_settings)
    mail.init_app(app)


def send_mail(subject, mail_body, mail_html, sender, recipients, cc="", marketing=False, unsubscribe_email=None):
    if not sender or 'gmail.com' in str(sender).lower():
        sender = DEFAULT_MAIL_SENDER
    msg = Message(subject=subject, sender=sender, recipients=recipients, cc=cc)
    msg.body = mail_body.strip() if isinstance(mail_body, str) and mail_body.strip() else _html_to_text_fallback(mail_html)
    if mail_html:
        msg.html = mail_html

    # Set Message-ID via Flask-Mail's msgId (not extra_headers). Flask-Mail already
    # emits Date and Message-ID; adding them again via extra_headers duplicates them
    # (email.Message.__setitem__ appends), which Gmail rejects as RFC 5322 non-compliant.
    msg.msgId = f'<{uuid.uuid4()}@makechoice.org>'

    if marketing:
        target = unsubscribe_email
        if not target and recipients:
            target = recipients[0] if isinstance(recipients, (list, tuple)) else recipients
        unsub = _unsubscribe_url(target)
        msg.extra_headers = msg.extra_headers or {}
        msg.extra_headers['List-Unsubscribe'] = f'<{unsub}>'
        msg.extra_headers['List-Unsubscribe-Post'] = 'List-Unsubscribe=One-Click'
        msg.extra_headers['Precedence'] = 'bulk'

    try:
        mail.send(msg)
    except Exception as e:
        print("An mail exception occurred\n" + str(e))
        raise
