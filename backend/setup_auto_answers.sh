#!/bin/bash
#
# Setup automatic AI forum answering with cron
#

echo "=================================================="
echo "AI Forum Assistant - Automatic Scheduling Setup"
echo "=================================================="
echo ""

echo "This will set up automatic AI-powered answer posting for Choice Rx forum."
echo ""
echo "Choose a schedule:"
echo "1) Twice daily (9 AM and 9 PM) - 5 questions each time"
echo "2) Once daily (9 AM) - 10 questions"
echo "3) Every 6 hours - 3 questions each time"
echo "4) Custom schedule"
echo "5) View current cron jobs"
echo "6) Remove automatic scheduling"
echo "0) Cancel"
echo ""
read -p "Enter your choice [0-6]: " choice

case $choice in
    1)
        echo "Setting up: Twice daily (9 AM and 9 PM), 5 questions each"
        CRON_LINE="0 9,21 * * * cd /var/www/cof && ./answer_questions.sh --max 5 >> /var/log/ai_forum_assistant.log 2>&1"
        ;;
    2)
        echo "Setting up: Once daily (9 AM), 10 questions"
        CRON_LINE="0 9 * * * cd /var/www/cof && ./answer_questions.sh --max 10 >> /var/log/ai_forum_assistant.log 2>&1"
        ;;
    3)
        echo "Setting up: Every 6 hours, 3 questions each"
        CRON_LINE="0 */6 * * * cd /var/www/cof && ./answer_questions.sh --max 3 >> /var/log/ai_forum_assistant.log 2>&1"
        ;;
    4)
        echo ""
        echo "Enter custom cron expression (e.g., '0 */4 * * *' for every 4 hours):"
        read -p "Cron time: " CRON_TIME
        read -p "Max questions per run: " MAX_QUESTIONS
        CRON_LINE="$CRON_TIME cd /var/www/cof && ./answer_questions.sh --max $MAX_QUESTIONS >> /var/log/ai_forum_assistant.log 2>&1"
        ;;
    5)
        echo ""
        echo "Current cron jobs:"
        crontab -l 2>/dev/null | grep -E "answer_questions|ai_forum" || echo "No AI forum assistant cron jobs found"
        echo ""
        exit 0
        ;;
    6)
        echo "Removing AI forum assistant from cron..."
        crontab -l 2>/dev/null | grep -v "answer_questions" | grep -v "ai_forum" | crontab -
        echo "✅ Removed from cron"
        echo ""
        exit 0
        ;;
    0)
        echo "Cancelled"
        exit 0
        ;;
    *)
        echo "Invalid choice"
        exit 1
        ;;
esac

# Create log directory if it doesn't exist
sudo mkdir -p /var/log
sudo touch /var/log/ai_forum_assistant.log
sudo chmod 666 /var/log/ai_forum_assistant.log

# Add to crontab
(crontab -l 2>/dev/null | grep -v "answer_questions"; echo "$CRON_LINE") | crontab -

echo ""
echo "✅ Cron job added successfully!"
echo ""
echo "Schedule: $CRON_LINE"
echo ""
echo "Logs will be saved to: /var/log/ai_forum_assistant.log"
echo ""
echo "To view logs: tail -f /var/log/ai_forum_assistant.log"
echo "To test now: cd /var/www/cof && ./answer_questions.sh --max 1"
echo "To remove: $0 (choose option 6)"
echo ""
echo "=================================================="

