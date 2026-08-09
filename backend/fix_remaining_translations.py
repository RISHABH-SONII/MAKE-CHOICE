#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Fix remaining English content in partially translated pages
Specifically handles paragraphs with nested HTML tags
"""

import os
import re
from bs4 import BeautifulSoup
import time

try:
    from deep_translator import GoogleTranslator
except ImportError:
    print("Error: pip3 install deep-translator beautifulsoup4")
    exit(1)

LANG_CODES = {
    'id': 'id', 'zh': 'zh-CN', 'es': 'es', 'pt': 'pt', 'tr': 'tr',
    'hi': 'hi', 'fr': 'fr', 'de': 'de', 'ja': 'ja', 'ko': 'ko',
    'ar': 'ar', 'it': 'it', 'ru': 'ru', 'vi': 'vi', 'th': 'th'
}

def translate_paragraph_text(soup, p_tag, translator):
    """Translate all text in a paragraph, handling nested tags"""
    # Get all text nodes in this paragraph
    text_parts = []
    text_nodes = []
    
    for child in p_tag.descendants:
        if isinstance(child, str) and child.strip():
            text = child.strip()
            if len(text) > 2 and not text.startswith('http') and '@' not in text:
                text_parts.append(text)
                # Find the actual NavigableString node
                for node in p_tag.find_all(string=True):
                    if str(node).strip() == text:
                        text_nodes.append(node)
                        break
    
    # Translate each text node
    translated_count = 0
    for text_node in text_nodes:
        text = str(text_node).strip()
        if len(text) > 2:
            try:
                time.sleep(0.1)
                translated = translator.translate(text)
                if translated and translated != text:
                    text_node.replace_with(translated)
                    translated_count += 1
            except Exception as e:
                if "429" in str(e):
                    print(f"    Rate limited, waiting 5 seconds...")
                    time.sleep(5)
                continue
    
    return translated_count

def fix_language_file(lang_code):
    """Fix remaining English content in a language file"""
    template_dir = 'cof/templates/public'
    file_path = os.path.join(template_dir, f'llm-index-{lang_code}.html')
    
    if not os.path.exists(file_path):
        print(f"  File not found: {file_path}")
        return False
    
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    soup = BeautifulSoup(content, 'html.parser')
    translator = GoogleTranslator(source='en', target=LANG_CODES[lang_code])
    
    print(f"  Finding and translating remaining English content...")
    total_translated = 0
    
    # Find all paragraphs and translate their text content
    for p_tag in soup.find_all(['p', 'li', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6']):
        # Check if this paragraph has English text
        text = p_tag.get_text()
        if 'MakeChoice.org is a' in text or 'free, non-profit platform' in text:
            count = translate_paragraph_text(soup, p_tag, translator)
            total_translated += count
    
    # Also translate all standalone text nodes
    for text_node in soup.find_all(string=True):
        text = str(text_node).strip()
        if len(text) > 10 and ('MakeChoice.org' in text or 'platform' in text.lower() or 'personality' in text.lower()):
            parent = text_node.find_parent()
            if parent and parent.name not in ['script', 'style']:
                try:
                    time.sleep(0.1)
                    translated = translator.translate(text)
                    if translated and translated != text:
                        text_node.replace_with(translated)
                        total_translated += 1
                except:
                    pass
    
    if total_translated > 0:
        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(str(soup))
        print(f"  ✓ Fixed: Translated {total_translated} text elements")
        return True
    else:
        print(f"  ✓ Already fully translated")
        return False

def main():
    # Languages that need fixing
    languages = ['es', 'pt', 'tr', 'hi', 'fr', 'de', 'ja', 'ko', 'ar', 'it', 'ru', 'vi', 'th']
    
    print("="*70)
    print("FIXING REMAINING ENGLISH CONTENT")
    print("="*70)
    print(f"Processing {len(languages)} languages...\n")
    
    for i, lang_code in enumerate(languages, 1):
        print(f"[{i}/{len(languages)}] {lang_code.upper()}...")
        fix_language_file(lang_code)
        time.sleep(2)
    
    print(f"\n{'='*70}")
    print("✓ COMPLETE!")
    print(f"{'='*70}")

if __name__ == '__main__':
    main()
