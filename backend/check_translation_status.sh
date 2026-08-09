#!/bin/bash
# Script to check translation progress

echo "Translation Status Check"
echo "========================"
echo ""

# Check if process is running
if ps aux | grep -q "[p]ython3 translate_nested"; then
    echo "✓ Translation process is RUNNING"
    ps aux | grep "[p]ython3 translate_nested" | grep -v grep | awk '{print "  PID:", $2, "| CPU:", $3"%", "| Memory:", $4"%"}'
    echo ""
    echo "Recent progress:"
    tail -10 /var/www/cof/translation_complete.log 2>/dev/null || echo "  (log file not available yet)"
else
    echo "✗ Translation process is NOT running"
    echo ""
    echo "Last log entries:"
    tail -20 /var/www/cof/translation_complete.log 2>/dev/null || echo "  (no log file found)"
fi

echo ""
echo "File Status:"
for lang in id zh es pt tr hi fr de ja ko ar it ru vi th; do
    file="cof/templates/public/llm-index-${lang}.html"
    if [ -f "$file" ]; then
        eng_count=$(grep -o "MakeChoice.org is a.*free.*non-profit platform" "$file" 2>/dev/null | wc -l)
        if [ "$eng_count" -eq 0 ]; then
            echo "  $lang: ✓ FULLY TRANSLATED"
        else
            echo "  $lang: ⚠ $eng_count English paragraphs remain"
        fi
    else
        echo "  $lang: ✗ File not found"
    fi
done
