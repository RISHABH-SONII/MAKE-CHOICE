#!/usr/bin/env python3
"""
AI Forum Assistant for MakeChoice.org Choice Rx
Uses DeepSeek API to automatically answer unanswered questions
and sends email notifications to users
"""

import os
import sys
import requests
import warnings
from datetime import datetime

# Suppress PytzUsageWarning from apscheduler - must be done before importing Flask app
warnings.filterwarnings('ignore', message='.*zone attribute.*')
warnings.filterwarnings('ignore', message='.*normalize method.*')
warnings.filterwarnings('ignore', category=UserWarning, module='apscheduler')
warnings.filterwarnings('ignore', category=DeprecationWarning, module='apscheduler')

# Add the application to path
sys.path.insert(0, '/var/www/cof')

from cof.models.model import ForumPost, Answer, Member, db
from cof.mail_management_enhanced import send_mail_enhanced
from cof import create_app

# Suppress warnings again after app creation (in case apscheduler is imported during app init)
warnings.filterwarnings('ignore', message='.*zone attribute.*')
warnings.filterwarnings('ignore', message='.*normalize method.*')

# DeepSeek API Configuration
DEEPSEEK_API_KEY = "sk-cdcae533d85f46bc8a93e7b429eae28d"
DEEPSEEK_API_URL = "https://api.deepseek.com/v1/chat/completions"

class AIForumAssistant:
    def __init__(self, app):
        self.app = app
        self.api_key = DEEPSEEK_API_KEY
        self.api_url = DEEPSEEK_API_URL
        
    def get_unanswered_questions(self):
        """Fetch all forum posts that have no answers"""
        with self.app.app_context():
            # Get posts with no answers
            unanswered_posts = db.session.query(ForumPost).outerjoin(Answer).filter(
                Answer.id == None
            ).all()
            return unanswered_posts
    
    def generate_answer_with_deepseek(self, question_text):
        """Use DeepSeek API to generate an answer to the question"""
        headers = {
            "Content-Type": "application/json",
            "Authorization": f"Bearer {self.api_key}"
        }
        
        # Create a helpful prompt for the AI
        system_prompt = """You're someone who genuinely cares about helping others through life's challenges. Write like a real person would - conversational, warm, and authentic.

CRITICAL - Sound Human, Not AI:
- Write naturally, like you're talking to a friend over coffee
- Use contractions (you're, don't, can't, it's) frequently
- Vary your sentence structure - mix short and long sentences
- Don't number everything or make constant bullet lists
- Skip the AI clichés: avoid "It's important to note," "I understand that," "Remember that"
- Don't always follow the same structure (sympathy → advice → encouragement)
- Sometimes start with a question or observation
- Use casual phrases: "Here's the thing," "You know what helps?" "Think about it this way"
- Occasional minor imperfections are fine (but stay clear and helpful)
- Sound like an experienced friend sharing wisdom, not a textbook

Topics you help with: mental health, relationships, career struggles, family issues, confidence, stress, life transitions

Your Style:
- Keep it real and conversational (150-250 words)
- Share practical advice that actually works
- Be warm but not preachy
- Mix empathy with actionable ideas naturally
- Sometimes use "I've seen" or "Many people find" instead of formal language
- Don't over-structure - let it flow naturally
- End naturally, not with motivational poster slogans

Write like you're a wise friend who's been through things and genuinely wants to help."""

        payload = {
            "model": "deepseek-chat",
            "messages": [
                {"role": "system", "content": system_prompt},
                {"role": "user", "content": f"Someone just asked: \"{question_text}\"\n\nHelp them out with genuine advice."}
            ],
            "temperature": 0.8,  # Slightly higher for more natural variation
            "max_tokens": 500,
            "frequency_penalty": 0.3,  # Reduce repetitive phrases
            "presence_penalty": 0.2  # Encourage topic diversity
        }
        
        try:
            response = requests.post(
                self.api_url,
                headers=headers,
                json=payload,
                timeout=30
            )
            response.raise_for_status()
            
            result = response.json()
            answer_text = result['choices'][0]['message']['content'].strip()
            return answer_text
            
        except requests.exceptions.RequestException as e:
            print(f"❌ API Error: {e}")
            return None
        except (KeyError, IndexError) as e:
            print(f"❌ Response parsing error: {e}")
            return None
    
    def get_or_create_choice_rx_admin(self):
        """Get or create the Choice Rx Helper member account"""
        ai_member = db.session.query(Member).filter(
            Member.email == 'choicerx.admin@makechoice.org'
        ).first()
        
        if not ai_member:
            from cof.models.model import Gender, MemberRole, ActiveStatus
            ai_member = Member(
                email='choicerx.admin@makechoice.org',
                password='CHOICE_RX_ADMIN_NO_LOGIN',
                name='Choice Rx Helper',
                date_of_birth=datetime(2024, 1, 1).date(),
                avatar_name='Choice Rx Helper',
                avatar_image='avatars-1.png',
                gender=Gender.other,
                role=MemberRole.advisor,
                active_status=ActiveStatus.ACTIVATED,
                latitude=0.0,
                longitude=0.0,
                country='Global',
                can_send_email=0
            )
            db.session.add(ai_member)
            db.session.commit()
            print("✅ Choice Rx Helper member created")
        
        return ai_member
    
    def post_answer(self, post, answer_text, ai_member, ai_member_id=None):
        """Post the AI-generated answer to the forum"""
        # Use pre-captured ID to avoid DetachedInstanceError (ai_member can detach after long API calls)
        member_id = ai_member_id if ai_member_id is not None else db.session.merge(ai_member).id
        new_answer = Answer(
            content=answer_text,
            post_id=post.id,
            member_id=member_id,
            date_posted=datetime.now()
        )
        db.session.add(new_answer)
        db.session.commit()
        db.session.refresh(new_answer)  # Refresh to get the ID
        return new_answer
    
    def send_notification_email(self, post, answer):
        """Send email notification to the question author"""
        if not post.author or not post.author.email:
            print(f"⚠️  No author email for post {post.id}")
            return False
        
        # Check if user wants to receive forum emails
        if post.author.can_send_email == 0:
            print(f"⚠️  User has unsubscribed: {post.author.email}")
            return False
        
        subject = "Your Question Has Been Answered - MakeChoice.org"
        
        from cof.views.email_preferences import generate_unsubscribe_token
        from cof.utils.email_templates import forum_answer_email

        unsubscribe_token = generate_unsubscribe_token(post.author.email)
        post_url = f"https://www.makechoice.org/forum/posts/{post.id}"
        unsubscribe_url = f"https://www.makechoice.org/unsubscribe?token={unsubscribe_token}"

        mail_body, mail_html = forum_answer_email(
            post.author.name,
            post.content,
            answer.content,
            post_url,
            unsubscribe_url=unsubscribe_url,
        )
        
        try:
            result = send_mail_enhanced(
                subject=subject,
                mail_body=mail_body,
                mail_html=mail_html,
                sender='admin@makechoice.org',
                recipients=[post.author.email],
                cc='',
                check_preferences=True
            )
            if result['total_sent'] > 0:
                print(f"✅ Email sent to {post.author.email}")
                return True
            else:
                print(f"⚠️ Email skipped or failed for {post.author.email}")
                return False
        except Exception as e:
            print(f"❌ Email error: {e}")
            return False
    
    def process_unanswered_questions(self, max_questions=5, send_emails=True):
        """Main function to process unanswered questions"""
        print("=" * 70)
        print("AI Forum Assistant - MakeChoice.org Choice Rx")
        print("=" * 70)
        
        with self.app.app_context():
            # Get Choice RX Admin account and capture ID immediately (before any long operations)
            ai_member = self.get_or_create_choice_rx_admin()
            ai_member_id = ai_member.id  # Capture while session is active - avoids DetachedInstanceError
            
            # Get unanswered questions
            unanswered = self.get_unanswered_questions()
            
            if not unanswered:
                print("✅ No unanswered questions found!")
                return
            
            print(f"\n📋 Found {len(unanswered)} unanswered question(s)")
            print(f"📝 Processing up to {max_questions} questions...\n")
            
            processed = 0
            successful = 0
            
            for post in unanswered[:max_questions]:
                # Refresh the post in current session
                post = db.session.merge(post)
                
                processed += 1
                print(f"\n[{processed}/{min(len(unanswered), max_questions)}] Processing Question #{post.id}")
                print(f"Question: {post.content[:100]}...")
                print(f"Author: {post.author.name if post.author else 'Unknown'}")
                print(f"Posted: {post.date_posted.strftime('%Y-%m-%d %H:%M')}")
                
                # Generate answer using DeepSeek
                print("🤖 Generating AI answer...")
                answer_text = self.generate_answer_with_deepseek(post.content)
                
                if not answer_text:
                    print("❌ Failed to generate answer")
                    continue
                
                print(f"✅ Answer generated ({len(answer_text)} chars)")
                
                # Post the answer
                print("📝 Posting answer to forum...")
                try:
                    answer = self.post_answer(post, answer_text, ai_member, ai_member_id)
                    print(f"✅ Answer posted (ID: {answer.id})")
                    
                    # Send email notification
                    if send_emails and post.author:
                        print(f"📧 Sending email to {post.author.email}...")
                        email_sent = self.send_notification_email(post, answer)
                        if email_sent:
                            successful += 1
                    else:
                        successful += 1
                        
                except Exception as e:
                    print(f"❌ Error posting answer: {e}")
                    import traceback
                    traceback.print_exc()
                    continue
            
            print("\n" + "=" * 70)
            print(f"📊 Summary:")
            print(f"   Total unanswered: {len(unanswered)}")
            print(f"   Processed: {processed}")
            print(f"   Successful: {successful}")
            print(f"   Failed: {processed - successful}")
            print("=" * 70)


def main():
    """Main entry point"""
    import argparse
    
    parser = argparse.ArgumentParser(description='AI Forum Assistant for MakeChoice.org')
    parser.add_argument('--max', type=int, default=5, 
                       help='Maximum number of questions to process (default: 5)')
    parser.add_argument('--no-email', action='store_true',
                       help='Skip sending email notifications')
    parser.add_argument('--dry-run', action='store_true',
                       help='Dry run - generate answers but don\'t post or email')
    
    args = parser.parse_args()
    
    # Create Flask app
    app = create_app()
    
    # Create assistant
    assistant = AIForumAssistant(app)
    
    if args.dry_run:
        print("🔍 DRY RUN MODE - No changes will be made\n")
        # Just show what would be processed
        unanswered = assistant.get_unanswered_questions()
        print(f"Found {len(unanswered)} unanswered questions:")
        for i, post in enumerate(unanswered[:args.max], 1):
            print(f"{i}. {post.content[:80]}...")
    else:
        # Process questions
        assistant.process_unanswered_questions(
            max_questions=args.max,
            send_emails=not args.no_email
        )


if __name__ == '__main__':
    main()

