#!/usr/bin/env python3
"""
First-quiz nudge for activated MakeChoice members who never took the personality test.
CX journey stage: Trial.
"""

import argparse
import sys
from datetime import datetime

sys.path.insert(0, '/var/www/cof')
sys.path.insert(1, '/var/www/common/lib/python')

from email_run_snapshot import write_email_run_snapshot
from sqlalchemy import text

from cof import create_app
from cof.mail_management_enhanced import send_mail_enhanced
from cof.models.model import db
from cof.utils.email_templates import TEST_URL, first_quiz_nudge_email

SENT_FOR = 'first_quiz_nudge'


class FirstQuizNudgeSender:
    def __init__(self, app):
        self.app = app

    def get_users_needing_nudge(self, max_users=20):
        """
        Activated members who:
        - Never took a personality test
        - Account older than 2 days
        - can_send_email == 1
        - No first_quiz_nudge in the last 14 days
        """
        sql = text(
            """
            WITH latest_email AS (
                SELECT member_id, MAX(send_on) AS last_email_at
                FROM email_send_to
                WHERE sent_for = :sent_for
                GROUP BY member_id
            )
            SELECT
                m.id,
                m.email,
                m.name,
                m.created_at,
                le.last_email_at
            FROM member AS m
            LEFT JOIN latest_email AS le ON le.member_id = m.id
            WHERE
                m.can_send_email = 1
                AND m.active_status = 'ACTIVATED'::activestatus
                AND m.created_at < (NOW() - INTERVAL '2 days')
                AND NOT EXISTS (
                    SELECT 1 FROM personality_test_result p WHERE p.member_id = m.id
                )
                AND (
                    le.last_email_at IS NULL
                    OR le.last_email_at < (NOW() - INTERVAL '14 days')
                )
            ORDER BY m.created_at ASC
            LIMIT :max_users
            """
        )
        users = []
        with db.engine.connect() as conn:
            for row in conn.execute(sql, {"sent_for": SENT_FOR, "max_users": max_users}):
                users.append(
                    {
                        "id": row["id"],
                        "email": row["email"],
                        "name": row["name"],
                        "created_at": row["created_at"],
                        "last_email_at": row["last_email_at"],
                    }
                )
        return users

    def send_nudge(self, user):
        subject = 'Your next step on MakeChoice — take the free personality quiz'
        mail_body, mail_html = first_quiz_nudge_email(user["name"] or "there", TEST_URL)
        try:
            result = send_mail_enhanced(
                subject=subject,
                mail_body=mail_body,
                mail_html=mail_html,
                sender='admin@makechoice.org',
                recipients=[user["email"]],
                cc='',
                check_preferences=True,
            )
            return result['total_sent'] > 0
        except Exception as e:
            print(f"❌ Email error for {user['email']}: {e}")
            return False

    def process(self, max_nudges=20):
        print("=" * 70)
        print("First Quiz Nudge — MakeChoice.org")
        print("=" * 70)

        with self.app.app_context():
            users = self.get_users_needing_nudge(max_nudges)
            if not users:
                print("✅ No users need a first-quiz nudge")
                write_email_run_snapshot({
                    "site": "makechoice",
                    "campaign": "first_quiz_nudge",
                    "notify_subject": "First quiz nudge: sent to 0 users",
                    "notify_body": "No activated members without a quiz need a nudge.",
                    "sent": 0,
                    "errors": 0,
                })
                return

            print(f"\n📋 Found {len(users)} user(s)")
            successful = 0
            failed = 0
            for i, user in enumerate(users, 1):
                print(f"[{i}/{len(users)}] {user['name']} <{user['email']}>")
                if self.send_nudge(user):
                    print("   ✅ Sent")
                    successful += 1
                    with db.engine.begin() as conn:
                        conn.execute(
                            text(
                                """
                                INSERT INTO email_send_to (member_id, sent_for, send_on)
                                VALUES (:member_id, :sent_for, :send_on)
                                """
                            ),
                            {
                                "member_id": user["id"],
                                "sent_for": SENT_FOR,
                                "send_on": datetime.now(),
                            },
                        )
                else:
                    print("   ❌ Failed")
                    failed += 1

            print("=" * 70)
            print(f"Sent: {successful}  Failed: {failed}")
            write_email_run_snapshot({
                "site": "makechoice",
                "campaign": "first_quiz_nudge",
                "notify_subject": f"First quiz nudge: sent to {successful} user{'s' if successful != 1 else ''}",
                "notify_body": (
                    f"First-quiz nudge ran.\n"
                    f"Eligible checked: {len(users)}\n"
                    f"Emails sent: {successful}\n"
                    f"Failed: {failed}"
                ),
                "sent": successful,
                "errors": failed,
                "eligible": len(users),
            })


def main():
    parser = argparse.ArgumentParser(description='First personality-quiz nudge emails')
    parser.add_argument('--max', type=int, default=20, help='Max emails to send (default 20)')
    parser.add_argument('--dry-run', action='store_true', help='List recipients only')
    args = parser.parse_args()

    app = create_app()
    sender = FirstQuizNudgeSender(app)

    if args.dry_run:
        print("🔍 DRY RUN — no emails\n")
        with app.app_context():
            users = sender.get_users_needing_nudge(args.max)
            print(f"Would send to {len(users)} users:")
            for i, user in enumerate(users, 1):
                print(f"{i}. {user['name']} ({user['email']})")
        return

    sender.process(max_nudges=args.max)


if __name__ == '__main__':
    main()
