#!/usr/bin/env python3
"""
Feature Introduction Email System for MakeChoice.org
Sends gentle, non-salesy emails introducing Compatibility and Career features
to users who haven't used them yet. Max 1 feature intro per person every 2 months.
"""

import os
import sys
from datetime import datetime

sys.path.insert(0, '/var/www/cof')
sys.path.insert(1, '/var/www/common/lib/python')

from email_run_snapshot import write_email_run_snapshot

from sqlalchemy import text
from cof.models.model import db
from cof.mail_management_enhanced import send_mail_enhanced
from cof import create_app


class FeatureIntroSender:
    def __init__(self, app):
        self.app = app

    def get_users_for_compatibility_intro(self, max_users=50):
        """
        Users who:
        - Have at least one personality test
        - Have NEVER sent or received a compatibility invite (no rows in personality_share_results_with)
        - No feature intro (any type) in last 2 months
        - can_send_email == 1
        """
        sql = text("""
            WITH latest_intro AS (
                SELECT member_id, MAX(sent_at) AS last_intro_at
                FROM feature_intro_sent
                GROUP BY member_id
            )
            SELECT m.id, m.email, m.name
            FROM member m
            JOIN personality_test_result ptr ON ptr.member_id = m.id
            LEFT JOIN personality_share_results_with psr
                ON (psr.member_1_id = m.id OR psr.member_2_id = m.id)
            LEFT JOIN latest_intro li ON li.member_id = m.id
            WHERE
                m.can_send_email = 1
                AND psr.member_1_id IS NULL
                AND (li.last_intro_at IS NULL OR li.last_intro_at < (NOW() - INTERVAL '2 months'))
            GROUP BY m.id, m.email, m.name
            ORDER BY m.id ASC
            LIMIT :max_users
        """)
        with db.engine.connect() as conn:
            result = conn.execute(sql, {"max_users": max_users})
            return [{"id": r["id"], "email": r["email"], "name": r["name"]} for r in result]

    def get_users_for_career_intro(self, max_users=50):
        """
        Users who:
        - Have at least one personality test
        - No feature intro (any type) in last 2 months
        - can_send_email == 1
        (We don't track career page visits; rely on 2-month cadence)
        """
        sql = text("""
            WITH latest_intro AS (
                SELECT member_id, MAX(sent_at) AS last_intro_at
                FROM feature_intro_sent
                GROUP BY member_id
            )
            SELECT m.id, m.email, m.name
            FROM member m
            JOIN personality_test_result ptr ON ptr.member_id = m.id
            LEFT JOIN latest_intro li ON li.member_id = m.id
            WHERE
                m.can_send_email = 1
                AND (li.last_intro_at IS NULL OR li.last_intro_at < (NOW() - INTERVAL '2 months'))
            GROUP BY m.id, m.email, m.name
            ORDER BY m.id ASC
            LIMIT :max_users
        """)
        with db.engine.connect() as conn:
            result = conn.execute(sql, {"max_users": max_users})
            return [{"id": r["id"], "email": r["email"], "name": r["name"]} for r in result]

    def send_compatibility_intro(self, user):
        subject = "See how you connect with family and friends – MakeChoice.org"
        from cof.views.email_preferences import generate_unsubscribe_token
        token = generate_unsubscribe_token(user["email"])

        mail_html = f"""
<!DOCTYPE html>
<html>
<body style="font-family: Arial, sans-serif; line-height: 1.6; color: #333;">
    <div style="max-width: 600px; margin: 0 auto; padding: 20px; background-color: #f4f4f4; border-radius: 10px;">
        <div style="text-align: center; margin-bottom: 20px;">
            <img src="https://uploads-ssl.webflow.com/621b252a92e1097327f87039/621b254b14d082e27bdf8da5_main_logo.png"
                 alt="MakeChoice.org" style="width: 150px;">
        </div>
        <div style="background-color: white; padding: 30px; border-radius: 8px;">
            <p>Hello {user["name"]},</p>
            <p>You've taken the personality test on MakeChoice.org – here's a feature you might find useful.</p>
            <p><strong>Compatibility with family and friends</strong> lets you see how your personality fits with people you know. Invite them by email and view a shared compatibility chart.</p>
            <p style="text-align: center; margin: 25px 0;">
                <a href="https://www.makechoice.org/interUserCompatibility/{user["id"]}"
                   style="background-color: #407BFF; color: white; padding: 12px 24px; text-decoration: none;
                          border-radius: 8px; display: inline-block; font-weight: 600;">
                    View Compatibility
                </a>
            </p>
            <p style="font-size: 14px; color: #666;">When you're ready, you can explore it in your account. No pressure – it's here whenever you need it.</p>
            <p style="font-size: 13px; color: #555; margin-top: 15px;">Everything on MakeChoice.org is free – we're a nonprofit, so there's no cost to you.</p>
        </div>
        <div style="text-align: center; margin-top: 20px; font-size: 12px; color: #666;">
            <p>© 2025 MakeChoice.org</p>
            <p><a href="https://www.makechoice.org/unsubscribe?token={token}" style="color: #999;">Unsubscribe</a> | <a href="https://www.makechoice.org/preferences" style="color: #999;">Email preferences</a></p>
        </div>
    </div>
</body>
</html>
"""
        mail_body = f"""Hello {user["name"]},

You've taken the personality test on MakeChoice.org – here's a feature you might find useful.

Compatibility with family and friends lets you see how your personality fits with people you know. Invite them by email and view a shared compatibility chart.

Everything on MakeChoice.org is free – we're a nonprofit, so there's no cost to you.

View it here: https://www.makechoice.org/interUserCompatibility/{user["id"]}

Best, The MakeChoice.org Team

Unsubscribe: https://www.makechoice.org/unsubscribe?token={token}
"""
        try:
            r = send_mail_enhanced(
                subject=subject, mail_body=mail_body, mail_html=mail_html,
                sender='admin@makechoice.org', recipients=[user["email"]],
                cc='', check_preferences=True
            )
            return r.get('total_sent', 0) > 0
        except Exception as e:
            print(f"❌ Email error: {e}")
            return False

    def send_career_intro(self, user):
        subject = "Your personality-based career report – MakeChoice.org"
        from cof.views.email_preferences import generate_unsubscribe_token
        token = generate_unsubscribe_token(user["email"])

        mail_html = f"""
<!DOCTYPE html>
<html>
<body style="font-family: Arial, sans-serif; line-height: 1.6; color: #333;">
    <div style="max-width: 600px; margin: 0 auto; padding: 20px; background-color: #f4f4f4; border-radius: 10px;">
        <div style="text-align: center; margin-bottom: 20px;">
            <img src="https://uploads-ssl.webflow.com/621b252a92e1097327f87039/621b254b14d082e27bdf8da5_main_logo.png"
                 alt="MakeChoice.org" style="width: 150px;">
        </div>
        <div style="background-color: white; padding: 30px; border-radius: 8px;">
            <p>Hello {user["name"]},</p>
            <p>You've taken the personality test on MakeChoice.org – here's something that might help with career decisions.</p>
            <p><strong>Career compatibility</strong> shows careers that match your personality, with a full report you can save or share as a PDF.</p>
            <p style="text-align: center; margin: 25px 0;">
                <a href="https://www.makechoice.org/careerCompatibility"
                   style="background-color: #407BFF; color: white; padding: 12px 24px; text-decoration: none;
                          border-radius: 8px; display: inline-block; font-weight: 600;">
                    View Career Report
                </a>
            </p>
            <p style="font-size: 14px; color: #666;">You can download your report as a PDF whenever you'd like. No pressure – it's here when you need it.</p>
            <p style="font-size: 13px; color: #555; margin-top: 15px;">Everything on MakeChoice.org is free – we're a nonprofit, so there's no cost to you.</p>
        </div>
        <div style="text-align: center; margin-top: 20px; font-size: 12px; color: #666;">
            <p>© 2025 MakeChoice.org</p>
            <p><a href="https://www.makechoice.org/unsubscribe?token={token}" style="color: #999;">Unsubscribe</a> | <a href="https://www.makechoice.org/preferences" style="color: #999;">Email preferences</a></p>
        </div>
    </div>
</body>
</html>
"""
        mail_body = f"""Hello {user["name"]},

You've taken the personality test on MakeChoice.org – here's something that might help with career decisions.

Career compatibility shows careers that match your personality, with a full report you can save or share as a PDF.

Everything on MakeChoice.org is free – we're a nonprofit, so there's no cost to you.

View it here: https://www.makechoice.org/careerCompatibility

Best, The MakeChoice.org Team

Unsubscribe: https://www.makechoice.org/unsubscribe?token={token}
"""
        try:
            r = send_mail_enhanced(
                subject=subject, mail_body=mail_body, mail_html=mail_html,
                sender='admin@makechoice.org', recipients=[user["email"]],
                cc='', check_preferences=True
            )
            return r.get('total_sent', 0) > 0
        except Exception as e:
            print(f"❌ Email error: {e}")
            return False

    def log_sent(self, member_id, feature_type):
        with db.engine.begin() as conn:
            conn.execute(
                text("""
                    INSERT INTO feature_intro_sent (member_id, feature_type, sent_at)
                    VALUES (:member_id, :feature_type, :sent_at)
                """),
                {"member_id": member_id, "feature_type": feature_type, "sent_at": datetime.now()},
            )

    def process(self, feature_type, max_per_run=50):
        """Process one feature type: 'compatibility' or 'career'"""
        print("=" * 70)
        print(f"Feature Intro: {feature_type.title()} – MakeChoice.org")
        print("=" * 70)

        with self.app.app_context():
            if feature_type == "compatibility":
                users = self.get_users_for_compatibility_intro(max_per_run)
                send_fn = self.send_compatibility_intro
            elif feature_type == "career":
                users = self.get_users_for_career_intro(max_per_run)
                send_fn = self.send_career_intro
            else:
                print(f"❌ Unknown feature_type: {feature_type}")
                return

            if not users:
                print(f"✅ No users need {feature_type} intro at this time")
                write_email_run_snapshot({
                    "site": "makechoice",
                    "campaign": f"feature_intro_{feature_type}",
                    "notify_subject": f"{feature_type.title()} intro: sent to 0 users",
                    "notify_body": f"No users need {feature_type} intro at this time.",
                    "sent": 0,
                    "errors": 0,
                })
                return

            print(f"\n📋 Found {len(users)} user(s) for {feature_type} intro")
            successful = 0
            for i, u in enumerate(users, 1):
                print(f"[{i}/{len(users)}] {u['name']} ({u['email']})")
                if send_fn(u):
                    self.log_sent(u["id"], feature_type)
                    successful += 1
                    print("   ✅ Sent")
                else:
                    print("   ❌ Failed")
            print("\n" + "=" * 70)
            print(f"📊 Sent: {successful}/{len(users)}")
            print("=" * 70)
            failed = len(users) - successful
            write_email_run_snapshot({
                "site": "makechoice",
                "campaign": f"feature_intro_{feature_type}",
                "notify_subject": f"{feature_type.title()} intro: sent to {successful} user{'s' if successful != 1 else ''}",
                "notify_body": (
                    f"Feature intro ({feature_type}) ran.\n"
                    f"Eligible users: {len(users)}\n"
                    f"Emails sent: {successful}\n"
                    f"Failed: {failed}"
                ),
                "sent": successful,
                "errors": failed,
                "eligible": len(users),
            })


def main():
    import argparse
    p = argparse.ArgumentParser(description="Feature introduction emails")
    p.add_argument("feature", choices=["compatibility", "career"], help="Which feature intro to send")
    p.add_argument("--max", type=int, default=50, help="Max emails per run")
    p.add_argument("--dry-run", action="store_true", help="List recipients only")
    args = p.parse_args()

    app = create_app()
    sender = FeatureIntroSender(app)

    with app.app_context():
        if args.feature == "compatibility":
            users = sender.get_users_for_compatibility_intro(args.max)
        else:
            users = sender.get_users_for_career_intro(args.max)

        if args.dry_run:
            print(f"DRY RUN – would send {args.feature} intro to {len(users)} users:")
            for u in users:
                print(f"  {u['name']} ({u['email']})")
            return

    sender.process(args.feature, args.max)


if __name__ == "__main__":
    main()
