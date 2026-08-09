#!/usr/bin/env python3
"""
Weekly MakeChoice content digest (polls, forum, good links).
CX journey stage: Newsletter.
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
from cof.utils.email_templates import weekly_digest_email

SENT_FOR = 'weekly_digest'
BASE = 'https://www.makechoice.org'


class WeeklyDigestSender:
    def __init__(self, app):
        self.app = app

    def gather_items(self, max_items=6):
        items = []
        with db.engine.connect() as conn:
            polls = conn.execute(
                text(
                    """
                    SELECT id, title, underscore_title
                    FROM poll
                    WHERE is_live = true
                    ORDER BY created_at DESC NULLS LAST
                    LIMIT 3
                    """
                )
            ).fetchall()
            for row in polls:
                slug = (row["underscore_title"] or "").strip()
                if not slug:
                    continue
                items.append(
                    {
                        "kind": "Poll",
                        "title": (row["title"] or "Live poll").strip(),
                        "url": f"{BASE}/polls/{slug}",
                    }
                )

            posts = conn.execute(
                text(
                    """
                    SELECT id, content, date_posted
                    FROM forum_post
                    WHERE COALESCE(TRIM(content), '') <> ''
                    ORDER BY date_posted DESC
                    LIMIT 3
                    """
                )
            ).fetchall()
            for row in posts:
                content = (row["content"] or "").strip().replace("\n", " ")
                title = content[:90] + ("…" if len(content) > 90 else "")
                if not title:
                    continue
                items.append(
                    {
                        "kind": "Forum",
                        "title": title,
                        "url": f"{BASE}/forum/posts/{row['id']}",
                    }
                )

            links = conn.execute(
                text(
                    """
                    SELECT id, caption, url
                    FROM good_link
                    WHERE COALESCE(TRIM(url), '') <> ''
                    ORDER BY id DESC
                    LIMIT 3
                    """
                )
            ).fetchall()
            for row in links:
                items.append(
                    {
                        "kind": "Link",
                        "title": (row["caption"] or row["url"]).strip(),
                        "url": (row["url"] or "").strip(),
                    }
                )

        # Prefer variety: poll, forum, link interleaved already by append order
        return items[:max_items]

    def get_recipients(self, max_users=40):
        sql = text(
            """
            WITH latest_email AS (
                SELECT member_id, MAX(send_on) AS last_email_at
                FROM email_send_to
                WHERE sent_for = :sent_for
                GROUP BY member_id
            )
            SELECT m.id, m.email, m.name, le.last_email_at
            FROM member AS m
            LEFT JOIN latest_email AS le ON le.member_id = m.id
            WHERE
                m.can_send_email = 1
                AND m.active_status = 'ACTIVATED'::activestatus
                AND (
                    le.last_email_at IS NULL
                    OR le.last_email_at < (NOW() - INTERVAL '6 days')
                )
            ORDER BY COALESCE(le.last_email_at, m.created_at) ASC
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
                        "last_email_at": row["last_email_at"],
                    }
                )
        return users

    def send_digest(self, user, items, week_label):
        subject = f"{week_label} — MakeChoice digest"
        mail_body, mail_html = weekly_digest_email(
            user["name"] or "there",
            items=items,
            week_label=week_label,
        )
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

    def process(self, max_users=40):
        print("=" * 70)
        print("Weekly Digest — MakeChoice.org")
        print("=" * 70)

        week_label = f"Week of {datetime.now().strftime('%b %-d')}"

        with self.app.app_context():
            items = self.gather_items()
            if not items:
                print("⚠️  No digest content — skipping send")
                write_email_run_snapshot({
                    "site": "makechoice",
                    "campaign": "weekly_digest",
                    "notify_subject": "Weekly digest: skipped (no content)",
                    "notify_body": "No polls, forum posts, or good links available.",
                    "sent": 0,
                    "errors": 0,
                })
                return

            print(f"📰 Digest items: {len(items)}")
            for item in items:
                print(f"   · [{item['kind']}] {item['title'][:70]}")

            users = self.get_recipients(max_users)
            if not users:
                print("✅ No recipients due for digest")
                write_email_run_snapshot({
                    "site": "makechoice",
                    "campaign": "weekly_digest",
                    "notify_subject": "Weekly digest: sent to 0 users",
                    "notify_body": "No activated members due for digest (cooldown).",
                    "sent": 0,
                    "errors": 0,
                })
                return

            successful = 0
            failed = 0
            for i, user in enumerate(users, 1):
                print(f"[{i}/{len(users)}] {user['name']} <{user['email']}>")
                if self.send_digest(user, items, week_label):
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
                "campaign": "weekly_digest",
                "notify_subject": f"Weekly digest: sent to {successful} user{'s' if successful != 1 else ''}",
                "notify_body": (
                    f"Weekly digest ran.\n"
                    f"Items: {len(items)}\n"
                    f"Eligible: {len(users)}\n"
                    f"Sent: {successful}\n"
                    f"Failed: {failed}"
                ),
                "sent": successful,
                "errors": failed,
                "eligible": len(users),
            })


def main():
    parser = argparse.ArgumentParser(description='Weekly MakeChoice content digest')
    parser.add_argument('--max', type=int, default=500, help='Max emails to send (default 500)')
    parser.add_argument('--dry-run', action='store_true', help='Show content + recipients only')
    args = parser.parse_args()

    app = create_app()
    sender = WeeklyDigestSender(app)

    if args.dry_run:
        print("🔍 DRY RUN — no emails\n")
        with app.app_context():
            items = sender.gather_items()
            print(f"Content ({len(items)}):")
            for item in items:
                print(f"  [{item['kind']}] {item['title']} -> {item['url']}")
            users = sender.get_recipients(args.max)
            print(f"\nWould send to {len(users)} users")
            for i, user in enumerate(users[:10], 1):
                print(f"  {i}. {user['name']} ({user['email']})")
            if len(users) > 10:
                print(f"  … and {len(users) - 10} more")
        return

    sender.process(max_users=args.max)


if __name__ == '__main__':
    main()
