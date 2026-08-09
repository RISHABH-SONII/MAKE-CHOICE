"""
Enhanced Email Management System for MakeChoice.org
Includes bounce handling, tracking, and preference enforcement
"""

from flask_mail import Mail, Message
from datetime import datetime
import smtplib
import re
import uuid
from urllib.parse import quote
from email.mime.text import MIMEText
from email.mime.multipart import MIMEMultipart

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

def init_app(app):
    app.config.update(mail_settings)
    mail.init_app(app)

def log_email_bounce(recipient, bounce_type, error_message):
    """Log email bounce to database"""
    from cof.models.model import db, Member
    try:
        # Check if bounce table exists, if not create it
        from sqlalchemy import text
        
        # Create bounce log entry
        query = text("""
            INSERT INTO email_bounce (member_email, bounce_type, error_message, bounce_date, bounce_count)
            VALUES (:email, :type, :error, :date, 1)
            ON CONFLICT (member_email) 
            DO UPDATE SET 
                bounce_count = email_bounce.bounce_count + 1,
                last_bounce_date = :date,
                bounce_type = :type,
                error_message = :error
        """)
        
        db.session.execute(query, {
            'email': recipient,
            'type': bounce_type,
            'error': str(error_message)[:500],
            'date': datetime.now()
        })
        db.session.commit()
        
        # Auto-disable if hard bounce count >= 3
        if bounce_type == 'hard':
            check_query = text("SELECT bounce_count FROM email_bounce WHERE member_email = :email")
            result = db.session.execute(check_query, {'email': recipient}).first()
            if result and result[0] >= 3:
                # Disable emails for this user
                user = db.session.query(Member).filter(Member.email == recipient).first()
                if user:
                    user.can_send_email = 0
                    db.session.commit()
                    print(f"⚠️ Auto-disabled emails for {recipient} after 3 hard bounces")
                
    except Exception as e:
        print(f"Warning: Could not log bounce: {e}")
        # Don't fail the whole system if logging fails

def is_email_suppressed(recipient):
    """Check if email should be suppressed (bounced or unsubscribed)"""
    from cof.models.model import db, Member
    from sqlalchemy import text
    
    try:
        # Check if user has unsubscribed
        user = db.session.query(Member).filter(Member.email == recipient).first()
        if user and user.can_send_email == 0:
            return True, "User unsubscribed"
        
        # Check bounce table for permanent failures
        try:
            query = text("""
                SELECT bounce_count, bounce_type 
                FROM email_bounce 
                WHERE member_email = :email 
                AND bounce_count >= 3
            """)
            result = db.session.execute(query, {'email': recipient}).first()
            if result:
                return True, f"Email bounced {result[0]} times"
        except:
            pass  # Bounce table might not exist yet
            
        return False, None
    except:
        return False, None  # If check fails, allow sending (fail open)

def send_mail_enhanced(subject, mail_body, mail_html, sender, recipients, cc="", check_preferences=True, marketing=False):
    if not sender or 'gmail.com' in str(sender).lower():
        sender = DEFAULT_MAIL_SENDER
    """
    Enhanced send_mail with bounce handling and preference checking
    
    Args:
        check_preferences: If True, respects can_send_email setting
    """
    from cof.models.model import db, Member
    
    # Ensure recipients is a list
    if isinstance(recipients, str):
        recipients = [recipients]
    
    successful_sends = []
    failed_sends = []
    skipped_sends = []
    
    for recipient in recipients:
        # Check if email should be suppressed
        if check_preferences:
            suppressed, reason = is_email_suppressed(recipient)
            if suppressed:
                print(f"⚠️ Skipping {recipient}: {reason}")
                skipped_sends.append((recipient, reason))
                continue
        
        # Try to send email
        msg = Message(subject=subject, sender=sender, recipients=[recipient], cc=cc if cc else [])
        msg.body = mail_body.strip() if isinstance(mail_body, str) and mail_body.strip() else _html_to_text_fallback(mail_html)
        if mail_html:
            msg.html = mail_html
        # Use msgId — not extra_headers — so Date/Message-ID are not duplicated
        # (Gmail 550 5.7.1 RFC 5322: multiple Date headers).
        msg.msgId = f'<{uuid.uuid4()}@makechoice.org>'
        if marketing:
            unsub = f'https://www.makechoice.org/unsubscribe?email={quote(recipient)}'
            msg.extra_headers = msg.extra_headers or {}
            msg.extra_headers['List-Unsubscribe'] = f'<{unsub}>'
            msg.extra_headers['List-Unsubscribe-Post'] = 'List-Unsubscribe=One-Click'
            msg.extra_headers['Precedence'] = 'bulk'
        
        try:
            mail.send(msg)
            successful_sends.append(recipient)
            print(f"✅ Email sent to {recipient}")
            
        except smtplib.SMTPRecipientsRefused as e:
            # Hard bounce - recipient doesn't exist
            error_msg = str(e)
            log_email_bounce(recipient, 'hard', error_msg)
            failed_sends.append((recipient, 'hard_bounce'))
            print(f"❌ Hard bounce: {recipient} - {error_msg}")
            
        except smtplib.SMTPServerDisconnected as e:
            # Soft bounce - temporary issue
            error_msg = str(e)
            log_email_bounce(recipient, 'soft', error_msg)
            failed_sends.append((recipient, 'soft_bounce'))
            print(f"⚠️ Soft bounce: {recipient} - {error_msg}")
            
        except smtplib.SMTPException as e:
            # Other SMTP errors
            error_msg = str(e)
            log_email_bounce(recipient, 'smtp_error', error_msg)
            failed_sends.append((recipient, 'smtp_error'))
            print(f"❌ SMTP error: {recipient} - {error_msg}")
            
        except Exception as e:
            # Unknown errors
            error_msg = str(e)
            log_email_bounce(recipient, 'unknown', error_msg)
            failed_sends.append((recipient, 'unknown_error'))
            print(f"❌ Unknown error: {recipient} - {error_msg}")
    
    # Return detailed results
    return {
        'successful': successful_sends,
        'failed': failed_sends,
        'skipped': skipped_sends,
        'total_attempted': len(recipients),
        'total_sent': len(successful_sends)
    }

# Backward compatibility - use old function name but new implementation
def send_mail(subject, mail_body, mail_html, sender, recipients, cc="", marketing=False):
    """Legacy function - calls enhanced version"""
    try:
        result = send_mail_enhanced(subject, mail_body, mail_html, sender, recipients, cc, check_preferences=True, marketing=marketing)
        if result['total_sent'] == 0 and result['total_attempted'] > 0:
            # All sends failed
            raise Exception(f"Failed to send to any recipients. {len(result['failed'])} failures, {len(result['skipped'])} skipped")
        return result
    except Exception as e:
        print(f"An mail exception occurred\n{str(e)}")
        raise

