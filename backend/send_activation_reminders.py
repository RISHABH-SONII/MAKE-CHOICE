#!/usr/bin/env python3
"""
Script to send activation reminder emails to users who signed up but haven't activated their accounts.
This addresses the bug where activation links were not being sent during signup.
"""

import os
import sys
from datetime import datetime

# Add the application to path
sys.path.insert(0, '/var/www/cof')

from flask import url_for
from itsdangerous import URLSafeSerializer as Serializer
from cof.models.model import ActiveStatus, Member, db
from cof.mail_management import send_mail
from cof import create_app


class ActivationReminderSender:
    """Handles sending activation reminder emails to users who haven't activated their accounts."""
    
    def __init__(self, app):
        self.app = app
    
    def get_unactivated_users(self):
        """
        Query database for users who signed up but haven't activated their accounts.
        Returns users with active_status == ActiveStatus.NEW
        """
        with self.app.app_context():
            unactivated = db.session.query(Member).filter(
                Member.active_status == ActiveStatus.NEW
            ).all()
            
            users = []
            for member in unactivated:
                users.append({
                    'id': member.id,
                    'email': member.email,
                    'name': member.name,
                    'created_at': member.created_at
                })
            
            return users
    
    def generate_activation_link(self, email):
        """
        Generate activation link for a user.
        Uses the same method as in the registration process.
        """
        with self.app.app_context():
            s = Serializer(self.app.secret_key)
            token = s.dumps({"email": email})
            confirmation_url = url_for('auth.validate_email', token=str(token), _external=True)
            return confirmation_url
    
    def create_reminder_email_content(self, name, confirmation_url, created_at=None):
        """
        Create email content for activation reminder.
        """
        signup_date_str = ""
        if created_at:
            signup_date_str = f" on {created_at.strftime('%B %d, %Y')}"
        
        mail_body = (
            f"Hello {name},\r\n"
            f"Welcome to MakeChoice.org\r\n\r\n"
            f"We noticed that you signed up for an account{signup_date_str}, "
            f"but haven't activated it yet.\r\n\r\n"
            f"Unfortunately, we discovered a bug in our system that prevented activation emails "
            f"from being sent during signup. We've fixed the issue and want to make sure you can "
            f"activate your account.\r\n\r\n"
            f"Please use this link to activate your account:\r\n"
            f"{confirmation_url}\r\n\r\n"
            f"If you didn't create an account, you can safely ignore this email.\r\n\r\n"
            f"Best regards,\r\n"
            f"The MakeChoice.org Team"
        )
        
        mail_html = f"""
<!DOCTYPE html>
<html>
<head>
    <style>
        body {{ font-family: Arial, sans-serif; line-height: 1.6; color: #333; }}
        .container {{ max-width: 600px; margin: 0 auto; padding: 20px; }}
        .header {{ background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; padding: 30px; text-align: center; border-radius: 10px 10px 0 0; }}
        .content {{ background: #ffffff; padding: 30px; border: 1px solid #e0e0e0; }}
        .button {{ background: #667eea; color: white; padding: 15px 30px; text-decoration: none; border-radius: 5px; display: inline-block; margin: 20px 0; font-weight: bold; }}
        .footer {{ background: #f8f9fa; padding: 20px; text-align: center; border-radius: 0 0 10px 10px; font-size: 0.9em; color: #666; }}
        .link {{ color: #667eea; word-break: break-all; }}
        .notice {{ background: #fff3cd; border: 1px solid #ffc107; padding: 15px; border-radius: 5px; margin: 20px 0; }}
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>Complete Your Account Activation</h1>
        </div>
        <div class="content">
            <p>Hello {name},</p>
            <p>We noticed that you signed up for an account{signup_date_str}, but haven't activated it yet.</p>
            <div class="notice">
                <p><strong>Important:</strong> Unfortunately, we discovered a bug in our system that prevented activation emails from being sent during signup. We've fixed the issue and want to make sure you can activate your account.</p>
            </div>
            <p>To complete your registration and activate your account, please click the button below:</p>
            <div style="text-align: center;">
                <a href="{confirmation_url}" class="button">Activate My Account</a>
            </div>
            <p>Or copy and paste this link into your browser:</p>
            <p class="link">{confirmation_url}</p>
            <p>If you did not create an account with us, please ignore this email.</p>
        </div>
        <div class="footer">
            <p><strong>Changing Our Futures</strong></p>
            <p>My Choice = My Future</p>
        </div>
    </div>
</body>
</html>
"""
        
        return mail_body, mail_html
    
    def send_reminder_email(self, user, dry_run=False):
        """
        Send activation reminder email to a user.
        
        Args:
            user: Dictionary with 'email', 'name', 'id', 'created_at'
            dry_run: If True, don't actually send, just print what would be sent
        """
        try:
            confirmation_url = self.generate_activation_link(user['email'])
            mail_body, mail_html = self.create_reminder_email_content(
                user['name'], 
                confirmation_url, 
                user.get('created_at')
            )
            
            if dry_run:
                print(f"[DRY RUN] Would send activation reminder to: {user['email']}")
                print(f"[DRY RUN] Name: {user['name']}")
                print(f"[DRY RUN] Activation URL: {confirmation_url}")
                return True
            
            send_mail(
                subject='Changing Our Futures - Account Activation Reminder',
                sender='admin@makechoice.org',
                recipients=[user['email']],
                cc=[''],
                mail_body=mail_body,
                mail_html=mail_html
            )
            
            print(f"✓ Sent activation reminder to: {user['email']} ({user['name']})")
            return True
            
        except Exception as e:
            print(f"✗ Error sending email to {user.get('email', 'unknown')}: {str(e)}")
            return False
    
    def send_reminders_to_all(self, dry_run=False, limit=None):
        """
        Main method to send reminders to all unactivated users.
        
        Args:
            dry_run: If True, don't actually send emails, just log what would be sent
            limit: Optional limit on number of emails to send (for testing)
        
        Returns:
            Dictionary with statistics about the operation
        """
        print("=" * 60)
        print("ACTIVATION REMINDER SENDER")
        print("=" * 60)
        
        if dry_run:
            print("DRY RUN MODE - No emails will be sent\n")
        
        unactivated_users = self.get_unactivated_users()
        total_users = len(unactivated_users)
        
        if total_users == 0:
            print("No unactivated users found.")
            return {
                'total_users': 0,
                'emails_sent': 0,
                'emails_failed': 0,
                'dry_run': dry_run
            }
        
        print(f"Found {total_users} unactivated user(s)\n")
        
        if limit:
            unactivated_users = unactivated_users[:limit]
            print(f"Limiting to first {len(unactivated_users)} users\n")
        
        emails_sent = 0
        emails_failed = 0
        
        for i, user in enumerate(unactivated_users, 1):
            print(f"[{i}/{len(unactivated_users)}] Processing: {user['email']}...")
            if self.send_reminder_email(user, dry_run=dry_run):
                emails_sent += 1
            else:
                emails_failed += 1
            print()  # Blank line for readability
        
        stats = {
            'total_users': total_users,
            'emails_sent': emails_sent,
            'emails_failed': emails_failed,
            'dry_run': dry_run
        }
        
        print("=" * 60)
        print("SUMMARY")
        print("=" * 60)
        print(f"Total unactivated users: {stats['total_users']}")
        print(f"Emails sent: {stats['emails_sent']}")
        print(f"Emails failed: {stats['emails_failed']}")
        if stats['dry_run']:
            print("Mode: DRY RUN (no emails were actually sent)")
        print("=" * 60)
        
        return stats


def main():
    """Main entry point for the script."""
    import argparse
    
    parser = argparse.ArgumentParser(
        description='Send activation reminder emails to users who signed up but haven\'t activated their accounts'
    )
    parser.add_argument(
        '--dry-run',
        action='store_true',
        help='Run without actually sending emails (for testing)'
    )
    parser.add_argument(
        '--limit',
        type=int,
        help='Limit the number of emails to send (for testing)'
    )
    
    args = parser.parse_args()
    
    # Create Flask app
    app = create_app()
    
    # Initialize the reminder sender
    sender = ActivationReminderSender(app)
    
    # Send reminders
    stats = sender.send_reminders_to_all(dry_run=args.dry_run, limit=args.limit)
    
    # Exit with appropriate code
    sys.exit(0 if stats['emails_failed'] == 0 else 1)


if __name__ == '__main__':
    main()
