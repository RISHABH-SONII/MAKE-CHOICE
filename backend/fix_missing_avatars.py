#!/usr/bin/env python3
"""
Script to fix members with missing avatar images
"""

import sys
import os
import random

# Add the project root to the path
sys.path.insert(0, '/var/www/cof')

from cof import create_app
from cof.models import db
from cof.models.model import Member

app = create_app()

# Available avatar files (excluding the deleted one)
available_avatars = [
    'avatars-1.png',
    'avatars-2.png',
    'avatars-3.png',
    'avatars-4.png',
    'avatars-5.png',
    'avatars-6.png',
    'avatars-7.png',
    'avatars-8.png',
    'avatars-9.png',
    'avatars-10.png',
    'avatars-11.png',
    'avatars-12.png',
    'avatars-13.png',
    'avatars-14.png',
    'avatars-15.png',
    'avatars-16.png',
    'avatars-17.png',
    'avatars-18.png',
    'avatars-19.png',
    'avatars-20.png',
    'avatars-21.png',
    'avatars-22.png',
    'avatars-23.png',
    'avatars-24.png',
    'avatars-25.png',
    'avatars-26.png',
    'avatars-27.png',
]

def fix_missing_avatars():
    """Update all members with missing avatar to use a valid default"""
    with app.app_context():
        from sqlalchemy import or_

        # Removed stock file avatars-0.png and legacy non-file names (e.g. Seed_0)
        members = db.session.query(Member).filter(
            or_(
                Member.avatar_image == 'avatars-0.png',
                Member.avatar_image == 'Seed_0',
            )
        ).all()

        print(f"Found {len(members)} members with broken avatar_image (0.png / Seed_0)")
        
        if len(members) == 0:
            print("No members to fix!")
            return
        
        # Update each member with a random valid avatar
        updated_count = 0
        default_avatar = 'avatars-1.png'  # Use a safe default
        
        for member in members:
            # Use a deterministic avatar based on member ID for consistency
            avatar_index = (member.id % len(available_avatars))
            member.avatar_image = available_avatars[avatar_index]
            updated_count += 1
            
            if updated_count % 1000 == 0:
                print(f"Updated {updated_count} members...")
                db.session.commit()  # Commit in batches
        
        # Final commit
        db.session.commit()
        
        print(f"\n✅ Successfully updated {updated_count} members")
        print(f"📊 All members now have valid avatars")
        
        # Verify
        remaining = (
            db.session.query(Member)
            .filter(
                or_(
                    Member.avatar_image == 'avatars-0.png',
                    Member.avatar_image == 'Seed_0',
                )
            )
            .count()
        )
        print(f"🔍 Remaining members with broken avatar_image: {remaining}")


def sync_all_avatar_filenames():
    """Rewrite avatar_image to normalized basenames (strips img_avatars/, fixes legacy names)."""
    with app.app_context():
        from cof.avatar_util import normalize_avatar_filename

        members = db.session.query(Member).filter(Member.avatar_image != None).all()
        updated = 0
        for m in members:
            fn = normalize_avatar_filename(m.avatar_image)
            if m.avatar_image != fn:
                m.avatar_image = fn
                updated += 1
        if updated:
            db.session.commit()
        print(f"Normalized / synced {updated} member.avatar_image values")


if __name__ == "__main__":
    fix_missing_avatars()
    sync_all_avatar_filenames()
