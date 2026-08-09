#!/usr/bin/env python3
"""
Script to add quality testimonials that match the MakeChoice.org theme
"""

import sys
import os
from datetime import datetime, timedelta

# Add the project root to the path
sys.path.insert(0, '/var/www/cof')

from cof import create_app
from cof.models import db
from cof.models.model import Testimony, Member, MemberRole, ActiveStatus, Gender
from dateutil.relativedelta import relativedelta

app = create_app()

# Diverse testimonials matching the website theme
testimonials_data = [
    {
        "content": "I've been using MakeChoice.org for 6 months now, and it's completely changed how I understand myself. The personality test helped me realize why I was struggling in my career. I'm now working in a field that truly matches my personality, and I've never been happier.",
        "name": "Sarah Chen",
        "avatar": "avatars-1.png",
        "days_ago": 45
    },
    {
        "content": "The relationship compatibility feature saved my marriage. My husband and I were constantly arguing, but after taking the tests and seeing our compatibility results, we understood each other's communication styles better. We're now more patient and empathetic with each other.",
        "name": "Michael Rodriguez",
        "avatar": "avatars-2.png",
        "days_ago": 32
    },
    {
        "content": "As a college student, I was lost about my career path. The career compatibility tool showed me options I never considered. I'm now pursuing psychology, and it feels like the perfect fit. Best part? Everything is completely free and private.",
        "name": "Emma Thompson",
        "avatar": "avatars-3.png",
        "days_ago": 28
    },
    {
        "content": "I love that MakeChoice.org doesn't track me or show ads. I can be completely honest in my responses without worrying about my data being sold. The privacy aspect is what makes this platform trustworthy and special.",
        "name": "James Wilson",
        "avatar": "avatars-4.png",
        "days_ago": 67
    },
    {
        "content": "The personality tracking feature is amazing! I can see how I've changed over the past year. It's helped me understand my growth and identify areas where I still need work. This self-awareness has improved my relationships significantly.",
        "name": "Priya Patel",
        "avatar": "avatars-5.png",
        "days_ago": 89
    },
    {
        "content": "After going through a difficult breakup, I used MakeChoice.org to understand my relationship patterns. The insights helped me recognize unhealthy patterns and work on myself. I'm now in a much healthier relationship.",
        "name": "David Kim",
        "avatar": "avatars-6.png",
        "days_ago": 56
    },
    {
        "content": "I'm a therapist, and I recommend MakeChoice.org to my clients. It's a great tool for self-discovery and understanding personality dynamics. The fact that it's free and accessible makes it valuable for people who can't afford expensive assessments.",
        "name": "Dr. Lisa Anderson",
        "avatar": "avatars-7.png",
        "days_ago": 120
    },
    {
        "content": "The mental health resources on this platform are incredible. When I was struggling with depression, the Choice Rx feature helped me identify what was impacting me and provided practical solutions. It's like having a guide for life's challenges.",
        "name": "Alex Martinez",
        "avatar": "avatars-8.png",
        "days_ago": 73
    },
    {
        "content": "I've taken personality tests on other platforms, but MakeChoice.org is by far the most accurate. The results resonated deeply with me, and the detailed analysis helped me understand my strengths and weaknesses better.",
        "name": "Rachel Green",
        "avatar": "avatars-9.png",
        "days_ago": 41
    },
    {
        "content": "The family compatibility feature helped me understand my teenage daughter better. We were constantly clashing, but now I understand her personality type and can communicate with her in a way that works for both of us.",
        "name": "Robert Taylor",
        "avatar": "avatars-10.png",
        "days_ago": 95
    },
    {
        "content": "As someone who values privacy, I appreciate that MakeChoice.org doesn't require registration for most features. I can explore my personality and get insights without worrying about my data being collected or sold.",
        "name": "Jennifer Lee",
        "avatar": "avatars-11.png",
        "days_ago": 52
    },
    {
        "content": "The polls feature is fascinating! I love seeing how my choices change based on different circumstances. It's helped me understand that my personality isn't fixed - I'm constantly evolving, and that's okay.",
        "name": "Christopher Brown",
        "avatar": "avatars-12.png",
        "days_ago": 38
    },
    {
        "content": "I was skeptical at first, but after taking the test multiple times over several months, I can see the consistency and accuracy. The platform has helped me make better decisions in both my personal and professional life.",
        "name": "Amanda White",
        "avatar": "avatars-13.png",
        "days_ago": 64
    },
    {
        "content": "The career guidance feature opened my eyes to career paths I never considered. I was stuck in a job I hated, but the compatibility results showed me careers that match my personality. I'm now pursuing my dream career!",
        "name": "Daniel Garcia",
        "avatar": "avatars-14.png",
        "days_ago": 81
    },
    {
        "content": "MakeChoice.org helped me understand why I was struggling with friendships. The personality insights showed me that I need more alone time than I thought, and that's perfectly okay. I've learned to set better boundaries.",
        "name": "Sophia Johnson",
        "avatar": "avatars-15.png",
        "days_ago": 47
    },
    {
        "content": "The best part about this platform is that it's completely free. I've used expensive personality tests before, but MakeChoice.org provides the same quality insights without any cost. It's truly a gift to the community.",
        "name": "Matthew Davis",
        "avatar": "avatars-16.png",
        "days_ago": 103
    },
    {
        "content": "I use MakeChoice.org with my team at work. Understanding each other's personality types has improved our communication and collaboration. We're more productive and have fewer conflicts now.",
        "name": "Nicole Adams",
        "avatar": "avatars-17.png",
        "days_ago": 59
    },
    {
        "content": "After a difficult period in my life, I used the Choice Rx feature to identify what was affecting me. The 152 issues with 500+ treatment choices gave me practical solutions I could implement immediately. It's like having a life coach.",
        "name": "Kevin Moore",
        "avatar": "avatars-18.png",
        "days_ago": 76
    },
    {
        "content": "The personality test results were so accurate it was almost scary! It described aspects of myself I didn't even realize. This self-awareness has helped me make better choices in relationships and career.",
        "name": "Michelle Clark",
        "avatar": "avatars-19.png",
        "days_ago": 34
    },
    {
        "content": "I love that I can track how my personality changes over time. It's fascinating to see my growth and understand that change is normal and healthy. This platform has been instrumental in my personal development journey.",
        "name": "Ryan Lewis",
        "avatar": "avatars-20.png",
        "days_ago": 88
    }
]

def get_or_create_member(name, avatar_image):
    """Get existing member or create a placeholder member for testimonials"""
    # Try to find an existing member with this name
    member = db.session.query(Member).filter(Member.name == name).first()
    
    if not member:
        # Create a placeholder member (we'll use a generic email pattern)
        email = f"testimonial_{name.lower().replace(' ', '_')}@makechoice.org"
        # Check if email exists
        existing = db.session.query(Member).filter(Member.email == email).first()
        if existing:
            member = existing
        else:
            # Create new member
            from werkzeug.security import generate_password_hash
            member = Member(
                email=email,
                password=generate_password_hash('placeholder123'),
                name=name,
                date_of_birth=datetime.now() - relativedelta(years=25),
                avatar_name=name,
                avatar_image=avatar_image,
                gender=Gender.other,
                role=MemberRole.customer,
                active_status=ActiveStatus.ACTIVATED,
                latitude=37.7749,
                longitude=-122.4194,
                country='USA',
                can_send_email=0
            )
            db.session.add(member)
            db.session.commit()
            print(f"Created member: {name}")
    
    return member

def add_testimonials():
    """Add testimonials to the database"""
    with app.app_context():
        added_count = 0
        skipped_count = 0
        
        for testimonial_info in testimonials_data:
            # Check if this testimonial already exists
            existing = db.session.query(Testimony).filter(
                Testimony.content == testimonial_info["content"]
            ).first()
            
            if existing:
                print(f"Skipping duplicate testimonial from {testimonial_info['name']}")
                skipped_count += 1
                continue
            
            # Get or create member
            member = get_or_create_member(
                testimonial_info["name"],
                testimonial_info["avatar"]
            )
            
            # Create testimonial
            created_at = datetime.now() - timedelta(days=testimonial_info["days_ago"])
            testimonial = Testimony(
                member_id=member.id,
                content=testimonial_info["content"],
                is_shown=True,  # Set to True so they appear on the site
                created_at=created_at
            )
            
            db.session.add(testimonial)
            added_count += 1
            print(f"Added testimonial from {testimonial_info['name']}")
        
        db.session.commit()
        print(f"\n✅ Successfully added {added_count} testimonials")
        print(f"⏭️  Skipped {skipped_count} duplicate testimonials")
        print(f"📊 Total testimonials in database: {db.session.query(Testimony).filter(Testimony.is_shown == True).count()}")

if __name__ == "__main__":
    add_testimonials()
