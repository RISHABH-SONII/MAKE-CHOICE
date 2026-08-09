#!/usr/bin/env python3
"""
Test script to verify email credentials are working
"""
import smtplib
from email.mime.text import MIMEText
from email.mime.multipart import MIMEMultipart

# Email configuration from mail_management.py
MAIL_SERVER = 'smtp.gmail.com'
MAIL_PORT = 465
MAIL_USERNAME = 'admin@makechoice.org'
MAIL_PASSWORD = 'aohofiihdnwyryix'

def test_smtp_connection():
    """Test if we can connect to Gmail SMTP server"""
    print("Testing SMTP connection...")
    print(f"Server: {MAIL_SERVER}:{MAIL_PORT}")
    print(f"Username: {MAIL_USERNAME}")
    print(f"Password: {'*' * len(MAIL_PASSWORD)}")
    print("-" * 50)
    
    try:
        # Create SMTP SSL connection
        server = smtplib.SMTP_SSL(MAIL_SERVER, MAIL_PORT)
        print("✅ SSL connection established")
        
        # Login
        server.login(MAIL_USERNAME, MAIL_PASSWORD)
        print("✅ Login successful!")
        
        # Close connection
        server.quit()
        print("✅ Connection closed properly")
        print("-" * 50)
        print("SUCCESS: Email credentials are working!")
        return True
        
    except smtplib.SMTPAuthenticationError as e:
        print("❌ Authentication failed!")
        print(f"Error: {e}")
        print("-" * 50)
        print("POSSIBLE REASONS:")
        print("1. App password may have been revoked")
        print("2. 2FA settings changed on the Google account")
        print("3. 'Less secure app access' was disabled")
        print("4. Account requires re-authentication")
        return False
        
    except smtplib.SMTPException as e:
        print(f"❌ SMTP error: {e}")
        return False
        
    except Exception as e:
        print(f"❌ Unexpected error: {e}")
        return False

def test_send_email(recipient):
    """Test sending an actual email"""
    print(f"\nTesting email send to: {recipient}")
    print("-" * 50)
    
    try:
        # Create message
        msg = MIMEMultipart('alternative')
        msg['Subject'] = 'MakeChoice.org - Email Test'
        msg['From'] = MAIL_USERNAME
        msg['To'] = recipient
        
        # Email body
        text = "This is a test email from MakeChoice.org to verify email functionality."
        html = """
        <html>
          <body>
            <h2>Email Test</h2>
            <p>This is a test email from <strong>MakeChoice.org</strong> to verify email functionality.</p>
            <p>If you received this, the email system is working correctly! ✅</p>
          </body>
        </html>
        """
        
        part1 = MIMEText(text, 'plain')
        part2 = MIMEText(html, 'html')
        msg.attach(part1)
        msg.attach(part2)
        
        # Send email
        server = smtplib.SMTP_SSL(MAIL_SERVER, MAIL_PORT)
        server.login(MAIL_USERNAME, MAIL_PASSWORD)
        server.send_message(msg)
        server.quit()
        
        print("✅ Test email sent successfully!")
        print(f"Check inbox at: {recipient}")
        return True
        
    except Exception as e:
        print(f"❌ Failed to send email: {e}")
        return False

if __name__ == '__main__':
    # Test connection and authentication
    connection_ok = test_smtp_connection()
    
    # Only test sending if connection worked
    if connection_ok:
        print("\n" + "=" * 50)
        send_test = input("\nWould you like to send a test email? (y/n): ")
        if send_test.lower() == 'y':
            recipient = input("Enter recipient email address: ")
            test_send_email(recipient)
    else:
        print("\n⚠️  Email credentials need to be updated!")

