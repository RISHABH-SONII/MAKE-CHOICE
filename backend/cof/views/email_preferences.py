"""
Email Preferences and Unsubscribe Management
"""

from flask import Blueprint, render_template, request, redirect, url_for, flash, jsonify
from flask_login import login_required, current_user
from itsdangerous import URLSafeSerializer, BadSignature
from flask import current_app
from cof.models.model import Member, db
from sqlalchemy import text

email_prefs = Blueprint('email_prefs', __name__)

def generate_unsubscribe_token(email):
    """Generate secure token for unsubscribe links"""
    s = URLSafeSerializer(current_app.secret_key)
    return s.dumps({'email': email})

def verify_unsubscribe_token(token):
    """Verify and decode unsubscribe token"""
    s = URLSafeSerializer(current_app.secret_key)
    try:
        data = s.loads(token, max_age=2592000)  # 30 days
        return data.get('email')
    except BadSignature:
        return None

@email_prefs.route('/unsubscribe', methods=['GET', 'POST'])
def unsubscribe():
    """Public unsubscribe page"""
    # RFC 8058 one-click unsubscribe (Gmail/Yahoo POST)
    if request.method == 'POST':
        raw_body = request.get_data(as_text=True) or ''
        header = request.headers.get('List-Unsubscribe') or request.headers.get('List-Unsubscribe-Post') or ''
        is_one_click = 'List-Unsubscribe=One-Click' in raw_body or 'One-Click' in header
        if is_one_click:
            email_param = (request.args.get('email') or '').strip()
            if email_param and '@' in email_param:
                user = db.session.query(Member).filter(Member.email == email_param).first()
                if user:
                    user.can_send_email = 0
                    db.session.commit()
                return 'Unsubscribed', 200, {'Content-Type': 'text/plain; charset=utf-8'}
            return 'Invalid email', 400, {'Content-Type': 'text/plain; charset=utf-8'}

    token = request.args.get('token')
    email = request.args.get('email')
    
    if request.method == 'GET':
        # Verify token if provided
        verified_email = None
        if token:
            verified_email = verify_unsubscribe_token(token)
        elif email:
            verified_email = email
        
        return render_template('email/unsubscribe.html', 
                             email=verified_email,
                             token=token)
    
    elif request.method == 'POST':
        # Process unsubscribe
        token = request.form.get('token')
        email_input = request.form.get('email')
        
        # Verify token or use provided email
        target_email = None
        if token:
            target_email = verify_unsubscribe_token(token)
        elif email_input:
            target_email = email_input
        
        if not target_email:
            flash('Invalid unsubscribe link. Please try again or contact support.', 'danger')
            return redirect(url_for('email_prefs.unsubscribe'))
        
        # Find user and unsubscribe
        user = db.session.query(Member).filter(Member.email == target_email).first()
        if user:
            user.can_send_email = 0
            db.session.commit()
            flash(f'Successfully unsubscribed {target_email} from all emails.', 'success')
            return render_template('email/unsubscribe_success.html', email=target_email)
        else:
            flash(f'Email {target_email} not found in our system.', 'warning')
            return render_template('email/unsubscribe_success.html', email=target_email)

@email_prefs.route('/preferences', methods=['GET', 'POST'])
@login_required
def preferences():
    """Email preferences management page (logged-in users)"""
    
    if request.method == 'GET':
        # Get current preferences
        try:
            query = text("SELECT * FROM email_preferences WHERE member_id = :id")
            prefs = db.session.execute(query, {'id': current_user.id}).first()
            
            if not prefs:
                # Create default preferences
                insert = text("""
                    INSERT INTO email_preferences (member_id) 
                    VALUES (:id)
                    RETURNING *
                """)
                prefs = db.session.execute(insert, {'id': current_user.id}).first()
                db.session.commit()
        except:
            prefs = None
        
        return render_template('email/preferences.html', 
                             preferences=prefs,
                             can_send_email=current_user.can_send_email)
    
    elif request.method == 'POST':
        # Update preferences
        receive_forum = 1 if request.form.get('receive_forum_answers') else 0
        receive_tests = 1 if request.form.get('receive_test_reminders') else 0
        receive_issues = 1 if request.form.get('receive_issue_followups') else 0
        receive_compat = 1 if request.form.get('receive_compatibility_invites') else 0
        receive_team = 1 if request.form.get('receive_team_notifications') else 0
        receive_polls = 1 if request.form.get('receive_poll_notifications') else 0
        receive_all = 1 if request.form.get('receive_all') else 0
        
        try:
            # Update or insert preferences
            query = text("""
                INSERT INTO email_preferences 
                (member_id, receive_forum_answers, receive_test_reminders, receive_issue_followups,
                 receive_compatibility_invites, receive_team_notifications, receive_poll_notifications,
                 receive_marketing, updated_at)
                VALUES (:id, :forum, :tests, :issues, :compat, :team, :polls, :marketing, :now)
                ON CONFLICT (member_id) DO UPDATE SET
                    receive_forum_answers = :forum,
                    receive_test_reminders = :tests,
                    receive_issue_followups = :issues,
                    receive_compatibility_invites = :compat,
                    receive_team_notifications = :team,
                    receive_poll_notifications = :polls,
                    receive_marketing = :marketing,
                    updated_at = :now
            """)
            
            db.session.execute(query, {
                'id': current_user.id,
                'forum': receive_forum,
                'tests': receive_tests,
                'issues': receive_issues,
                'compat': receive_compat,
                'team': receive_team,
                'polls': receive_polls,
                'marketing': receive_all,
                'now': datetime.now()
            })
            
            # Update master can_send_email flag
            current_user.can_send_email = receive_all
            db.session.commit()
            
            flash('Email preferences updated successfully!', 'success')
        except Exception as e:
            flash(f'Error updating preferences: {str(e)}', 'danger')
        
        return redirect(url_for('email_prefs.preferences'))

@email_prefs.route('/resubscribe/<token>')
def resubscribe(token):
    """Allow users to re-enable emails"""
    email = verify_unsubscribe_token(token)
    
    if not email:
        flash('Invalid or expired link', 'danger')
        return redirect(url_for('home.index'))
    
    user = db.session.query(Member).filter(Member.email == email).first()
    if user:
        user.can_send_email = 1
        db.session.commit()
        flash('Successfully re-subscribed to emails!', 'success')
    
    return render_template('email/resubscribe_success.html', email=email)

