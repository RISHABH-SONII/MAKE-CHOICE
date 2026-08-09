#!/usr/bin/env python3
"""
One-time fix: set personality_test_result rows with future date_test_taken to current time.
Run from project root: cd /var/www/cof && python3 fix_future_test_dates.py
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))


def main():
    from cof import create_app
    from cof.models import db
    from cof.models.model import PersonalityTestResult
    from datetime import datetime

    app = create_app()
    with app.app_context():
        now = datetime.utcnow()
        future = db.session.query(PersonalityTestResult).filter(
            PersonalityTestResult.date_test_taken > now
        ).all()
        print(f"Found {len(future)} test result(s) with future dates.")
        if not future:
            print("Nothing to fix.")
            return
        for row in future:
            old = row.date_test_taken
            row.date_test_taken = now
            print(f"  id={row.id}: {old} -> {now}")
        db.session.commit()
        print("Done. Future dates set to current time.")


if __name__ == "__main__":
    main()
