#!/usr/bin/env python3
"""
Script to send email notifications for Jenkins pipeline execution.
Environment variables required:
- RECIPIENT_EMAIL: Email address to send notification
- JENKINS_BUILD_STATUS: BUILD success/failure status
- JENKINS_BUILD_NUMBER: Jenkins build number
- JENKINS_BUILD_URL: Jenkins build URL
- JENKINS_JOB_NAME: Jenkins job name
Optional:
- SMTP_SERVER: SMTP server address (default: smtp.gmail.com)
- SMTP_PORT: SMTP port (default: 587)
- SENDER_EMAIL: Sender email address
- SENDER_PASSWORD: Sender email password
"""

import os
import sys
import smtplib
from email.mime.text import MIMEText
from email.mime.multipart import MIMEMultipart
from datetime import datetime

def send_notification_email():
    """Send notification email about pipeline execution."""

    # Get required environment variables
    recipient_email = os.getenv('RECIPIENT_EMAIL')
    build_status = os.getenv('JENKINS_BUILD_STATUS', 'UNKNOWN')
    build_number = os.getenv('JENKINS_BUILD_NUMBER', 'N/A')
    build_url = os.getenv('JENKINS_BUILD_URL', 'N/A')
    job_name = os.getenv('JENKINS_JOB_NAME', 'Pipeline Job')

    # Get optional SMTP configuration
    smtp_server = os.getenv('SMTP_SERVER', 'smtp.gmail.com')
    smtp_port = int(os.getenv('SMTP_PORT', '587'))
    sender_email = os.getenv('SENDER_EMAIL', 'financial-health-calculator@no-reply.com')
    sender_password = os.getenv('SENDER_PASSWORD', '')

    # Validate recipient email
    if not recipient_email:
        print("ERROR: RECIPIENT_EMAIL environment variable not set")
        sys.exit(1)

    # Status color for email
    status_color = '#28a745' if 'SUCCESS' in build_status.upper() else '#dc3545'
    status_symbol = '✓' if 'SUCCESS' in build_status.upper() else '✗'

    # Create email message
    message = MIMEMultipart('alternative')
    message['Subject'] = f"[{build_status}] Financial Health Calculator - Build {build_number}"
    message['From'] = sender_email
    message['To'] = recipient_email

    # Plain text version
    text = f"""
    Financial Health Calculator - Pipeline Notification

    Build Status: {build_status}
    Build Number: {build_number}
    Job Name: {job_name}
    Build URL: {build_url}
    Timestamp: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}

    Please check the Jenkins dashboard for more details.
    """

    # HTML version
    html = f"""\
    <html>
        <head>
            <style>
                body {{ font-family: Arial, sans-serif; margin: 0; padding: 0; }}
                .container {{ max-width: 600px; margin: 0 auto; padding: 20px; }}
                .header {{ background-color: {status_color}; color: white; padding: 20px; border-radius: 5px 5px 0 0; }}
                .content {{ background-color: #f5f5f5; padding: 20px; border: 1px solid #ddd; }}
                .footer {{ background-color: #333; color: white; padding: 10px; border-radius: 0 0 5px 5px; text-align: center; }}
                .status {{ font-size: 24px; font-weight: bold; }}
                .detail {{ margin: 10px 0; }}
                .label {{ font-weight: bold; color: #333; }}
                .value {{ color: #666; }}
                a {{ color: {status_color}; text-decoration: none; }}
            </style>
        </head>
        <body>
            <div class="container">
                <div class="header">
                    <h1>Financial Health Calculator</h1>
                    <p class="status">{status_symbol} Pipeline {build_status}</p>
                </div>
                <div class="content">
                    <div class="detail">
                        <span class="label">Build Status:</span>
                        <span class="value">{build_status}</span>
                    </div>
                    <div class="detail">
                        <span class="label">Build Number:</span>
                        <span class="value">{build_number}</span>
                    </div>
                    <div class="detail">
                        <span class="label">Job Name:</span>
                        <span class="value">{job_name}</span>
                    </div>
                    <div class="detail">
                        <span class="label">Build URL:</span>
                        <span class="value"><a href="{build_url}">{build_url}</a></span>
                    </div>
                    <div class="detail">
                        <span class="label">Timestamp:</span>
                        <span class="value">{datetime.now().strftime('%Y-%m-%d %H:%M:%S')}</span>
                    </div>
                    <hr>
                    <p>Please check the <a href="{build_url}">Jenkins dashboard</a> for more details and artifacts.</p>
                </div>
                <div class="footer">
                    <p>This is an automated notification. Please do not reply to this email.</p>
                </div>
            </div>
        </body>
    </html>
    """

    # Attach both versions
    part1 = MIMEText(text, 'plain')
    part2 = MIMEText(html, 'html')
    message.attach(part1)
    message.attach(part2)

    # Send email
    try:
        print(f"Connecting to {smtp_server}:{smtp_port}...")

        # Check if we're using authentication
        if sender_password:
            server = smtplib.SMTP(smtp_server, smtp_port)
            server.starttls()
            print("Authenticating...")
            server.login(sender_email, sender_password)
        else:
            # For development/testing without authentication
            server = smtplib.SMTP(smtp_server, smtp_port)
            server.starttls()

        print(f"Sending email to {recipient_email}...")
        server.send_message(message)
        server.quit()

        print(f"✓ Email notification sent successfully to {recipient_email}")
        return 0

    except smtplib.SMTPAuthenticationError:
        print(f"✗ SMTP Authentication failed. Check SENDER_EMAIL and SENDER_PASSWORD.")
        return 1
    except smtplib.SMTPException as e:
        print(f"✗ SMTP error occurred: {e}")
        return 1
    except Exception as e:
        print(f"✗ Error sending email: {e}")
        return 1

if __name__ == '__main__':
    sys.exit(send_notification_email())
