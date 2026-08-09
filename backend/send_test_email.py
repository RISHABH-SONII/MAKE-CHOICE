#!/usr/bin/env python3
"""
Send a test email to verify full functionality
"""
import smtplib
from email.mime.text import MIMEText
from email.mime.multipart import MIMEMultipart
import sys

# Email configuration
MAIL_SERVER = 'smtp.gmail.com'
MAIL_PORT = 465
MAIL_USERNAME = 'admin@makechoice.org'
MAIL_PASSWORD = 'aohofiihdnwyryix'

def send_test_email(recipient):
    """Send a test email"""
    try:
        # Create message
        msg = MIMEMultipart('alternative')
        msg['Subject'] = 'MakeChoice.org - Email System Test'
        msg['From'] = 'admin@makechoice.org'
        msg['To'] = recipient
        
        # Email body
        text = "This is a test email from MakeChoice.org to verify email functionality is working correctly."
        html = """
        <html>
          <body style="font-family: Arial, sans-serif;">
            <div style="background-color: #f4f4f4; padding: 20px; border-radius: 10px;">
              <img src="https://uploads-ssl.webflow.com/621b252a92e1097327f87039/621b254b14d082e27bdf8da5_main_logo.png" 
                   alt="MakeChoice" style="width: 150px; display: block; margin: 0 auto 20px;">
              <h2 style="color: #407BFF; text-align: center;">Email System Test</h2>
              <p>This is a test email from <strong>MakeChoice.org</strong>.</p>
              <p>If you received this, the email system is working correctly! ✅</p>
              <hr style="margin: 20px 0;">
              <p style="font-size: 12px; color: #666;">
                Test Date: """ + str(__import__('datetime').datetime.now()) + """<br>
                Server: """ + MAIL_SERVER + """<br>
                From: """ + MAIL_USERNAME + """
              </p>
            </div>
          </body>
        </html>
        """
        
        part1 = MIMEText(text, 'plain')
        part2 = MIMEText(html, 'html')
        msg.attach(part1)
        msg.attach(part2)
        
        # Send email
        print(f"Connecting to {MAIL_SERVER}:{MAIL_PORT}...")
        server = smtplib.SMTP_SSL(MAIL_SERVER, MAIL_PORT)
        print(f"Logging in as {MAIL_USERNAME}...")
        server.login(MAIL_USERNAME, MAIL_PASSWORD)
        print(f"Sending email to {recipient}...")
        server.send_message(msg)
        server.quit()
        
        print("✅ SUCCESS: Test email sent successfully!")
        print(f"Check inbox at: {recipient}")
        return True
        
    except Exception as e:
        print(f"❌ FAILED: {e}")
        return False

if __name__ == '__main__':
    if len(sys.argv) > 1:
        recipient = sys.argv[1]
    else:
        recipient = 'prmail2100@gmail.com'  # Operator updates inbox
    
    print("=" * 60)
    print("MakeChoice.org Email System Test")
    print("=" * 60)
    send_test_email(recipient)

