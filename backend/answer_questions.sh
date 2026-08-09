#!/bin/bash
#
# Quick script to run the AI Forum Assistant
# Usage: ./answer_questions.sh [options]
#
# Examples:
#   ./answer_questions.sh              # Answer up to 5 questions with emails
#   ./answer_questions.sh --max 10     # Answer up to 10 questions
#   ./answer_questions.sh --no-email   # Answer questions without sending emails
#   ./answer_questions.sh --dry-run    # See what would be answered (no changes)
#

cd /var/www/cof
source venv/bin/activate 2>/dev/null || true
# Filter out PytzUsageWarning messages from stderr before redirecting
python3 ai_forum_assistant.py "$@" 2>&1 | grep -v "PytzUsageWarning" | grep -v "zone attribute" | grep -v "normalize method" | grep -v "pytz-deprecation-shim"

