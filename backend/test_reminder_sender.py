#!/usr/bin/env python3
"""
Automated Personality Test Reminder System for MakeChoice.org
Sends reminders to users who haven't taken the test in 30+ days
"""

import os
import sys
from datetime import datetime, timedelta

# Add the application to path
sys.path.insert(0, '/var/www/cof')
sys.path.insert(1, '/var/www/common/lib/python')

from email_run_snapshot import write_email_run_snapshot

from sqlalchemy import text

from cof.models.model import PersonalityTestResult, Member, db
from cof.mail_management_enhanced import send_mail_enhanced
from cof import create_app

class TestReminderSender:
    def __init__(self, app):
        self.app = app

    def get_users_needing_reminders(self, max_users=20):
        """
        Get users who need personality test reminders.

        Rules:
        - Have taken at least one personality test.
        - Last test was more than 5 months ago.
        - No reminder email of type "remider_for_quiz" sent in the last 3 months.
        - Member.can_send_email == 1.

        Uses plain SQL over the SQLAlchemy engine (no ORM sessions).
        """
        sql = text(
            """
            WITH latest_test AS (
                SELECT
                    member_id,
                    MAX(date_test_taken) AS last_test_at
                FROM personality_test_result
                GROUP BY member_id
            ),
            latest_email AS (
                SELECT
                    member_id,
                    MAX(send_on) AS last_email_at
                FROM email_send_to
                WHERE sent_for = 'remider_for_quiz'
                GROUP BY member_id
            )
            SELECT
                m.id,
                m.email,
                m.name,
                lt.last_test_at,
                le.last_email_at
            FROM member AS m
            JOIN latest_test AS lt ON lt.member_id = m.id
            LEFT JOIN latest_email AS le ON le.member_id = m.id
            WHERE
                m.can_send_email = 1
                AND lt.last_test_at < (NOW() - INTERVAL '5 months')
                AND (
                    le.last_email_at IS NULL
                    OR le.last_email_at < (NOW() - INTERVAL '3 months')
                )
            ORDER BY lt.last_test_at ASC
            LIMIT :max_users
            """
        )

        users = []
        # Use the engine directly to avoid ORM session lifecycle complexity
        with db.engine.connect() as conn:
            result = conn.execute(sql, {"max_users": max_users})
            for row in result:
                users.append(
                    {
                        "id": row["id"],
                        "email": row["email"],
                        "name": row["name"],
                        "last_test_at": row["last_test_at"],
                        "last_email_at": row["last_email_at"],
                    }
                )

        return users

    def send_reminder_email(self, user):
        """Send test reminder email to user (expects a dict with id, email, name)."""
        subject = 'Changing Our Futures - Quiz UPDATE'

        from cof.utils.email_templates import quiz_reminder_email
        mail_body, mail_html = quiz_reminder_email(user["name"])
        
        try:
            result = send_mail_enhanced(
                subject=subject,
                mail_body=mail_body,
                mail_html=mail_html,
                sender='admin@makechoice.org',
                recipients=[user["email"]],
                cc='',
                check_preferences=True
            )
            return result['total_sent'] > 0
        except Exception as e:
            print(f"❌ Email error for {user['email']}: {e}")
            return False
    
    def process_reminders(self, max_reminders=20):
        """Main function to send test reminders"""
        print("=" * 70)
        print("Personality Test Reminder System - MakeChoice.org")
        print("=" * 70)

        with self.app.app_context():
            # Get users needing reminders (raw SQL, no ORM sessions)
            users = self.get_users_needing_reminders(max_reminders)

            if not users:
                print("✅ No users need test reminders at this time")
                write_email_run_snapshot({
                    "site": "makechoice",
                    "campaign": "test_reminders",
                    "notify_subject": "Test reminders: sent to 0 users",
                    "notify_body": "No users need personality test reminders at this time.",
                    "sent": 0,
                    "errors": 0,
                })
                return

            print(f"\n📋 Found {len(users)} user(s) needing reminders")
            print(f"📧 Sending up to {max_reminders} reminder emails...\n")

            successful = 0
            failed = 0

            for i, user in enumerate(users, 1):
                print(f"[{i}/{len(users)}] Processing: {user['name']}")
                print(f"   Email: {user['email']}")

                # Last test info (already selected)
                if user.get("last_test_at"):
                    days_ago = (datetime.now() - user["last_test_at"]).days
                    print(f"   Last test: {days_ago} days ago")

                # Last reminder info if available
                if user.get("last_email_at"):
                    days_since_email = (datetime.now() - user["last_email_at"]).days
                    print(f"   Last reminder email: {days_since_email} days ago")

                # Send email
                print(f"   📧 Sending reminder email...")
                if self.send_reminder_email(user):
                    print(f"   ✅ Email sent successfully")
                    successful += 1
                    # Log that we sent a reminder, using the same marker as the rest of the app
                    with db.engine.begin() as conn:
                        conn.execute(
                            text(
                                """
                                INSERT INTO email_send_to (member_id, sent_for, send_on)
                                VALUES (:member_id, 'remider_for_quiz', :send_on)
                                """
                            ),
                            {
                                "member_id": user["id"],
                                "send_on": datetime.now()
                            },
                        )
                else:
                    print(f"   ❌ Email failed")
                    failed += 1
                print()
            
            print("=" * 70)
            print(f"📊 Summary:")
            print(f"   Checked users: {len(users)}")
            print(f"   Emails sent: {successful}")
            print(f"   Failed: {failed}")
            print(f"   Success rate: {(successful/(successful+failed)*100):.1f}%" if (successful+failed) > 0 else "   Success rate: N/A")
            print("=" * 70)
            write_email_run_snapshot({
                "site": "makechoice",
                "campaign": "test_reminders",
                "notify_subject": f"Test reminders: sent to {successful} user{'s' if successful != 1 else ''}",
                "notify_body": (
                    f"Personality test reminders ran.\n"
                    f"Checked users: {len(users)}\n"
                    f"Emails sent: {successful}\n"
                    f"Failed: {failed}"
                ),
                "sent": successful,
                "errors": failed,
                "eligible": len(users),
            })


def main():
    """Main entry point"""
    import argparse
    
    parser = argparse.ArgumentParser(description='Automated Personality Test Reminder System')
    parser.add_argument('--max', type=int, default=20, 
                       help='Maximum number of reminders to send (default: 20)')
    parser.add_argument('--dry-run', action='store_true',
                       help='Dry run - show who would receive emails without sending')
    
    args = parser.parse_args()
    
    # Create Flask app
    app = create_app()
    
    # Create reminder sender
    sender = TestReminderSender(app)
    
    if args.dry_run:
        print("🔍 DRY RUN MODE - No emails will be sent\n")
        with app.app_context():
            users = sender.get_users_needing_reminders(args.max)
            print(f"Found {len(users)} users who would receive reminders:")
            for i, user in enumerate(users, 1):
                if user.get("last_test_at"):
                    days_ago = (datetime.now() - user["last_test_at"]).days
                else:
                    days_ago = "unknown"
                print(f"{i}. {user['name']} ({user['email']}) - {days_ago} days since last test")
    else:
        # Send reminders
        sender.process_reminders(max_reminders=args.max)


if __name__ == '__main__':
    main()

