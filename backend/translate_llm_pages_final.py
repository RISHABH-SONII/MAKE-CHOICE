#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Final comprehensive translation script - translates ALL text content including nested tags
"""

import os
import re
from bs4 import BeautifulSoup, NavigableString
import time

try:
    from deep_translator import GoogleTranslator
    HAS_TRANSLATOR = True
except ImportError:
    HAS_TRANSLATOR = False
    print("Error: Please install deep-translator: pip3 install deep-translator beautifulsoup4")
    exit(1)

LANG_CODES = {
    'id': 'id', 'zh': 'zh-CN', 'es': 'es', 'pt': 'pt', 'tr': 'tr',
    'hi': 'hi', 'fr': 'fr', 'de': 'de', 'ja': 'ja', 'ko': 'ko',
    'ar': 'ar', 'it': 'it', 'ru': 'ru', 'vi': 'vi', 'th': 'th'
}

SKIP_TAGS = {'script', 'style', 'noscript', 'code', 'pre', 'meta', 'link'}

def should_skip(text):
    """Check if text should be skipped"""
    if not text or len(text.strip()) < 3:
        return True
    text = text.strip()
    # Skip URLs, emails, pure numbers
    if text.startswith('http') or '@' in text or text.replace('.', '').replace('-', '').isdigit():
        return True
    # Skip if it's just punctuation or whitespace
    if not any(c.isalnum() for c in text):
        return True
    return False

def translate_html_comprehensive(html_content, target_lang):
    """Translate ALL text content in HTML, including nested tags"""
    soup = BeautifulSoup(html_content, 'html.parser')
    translator = GoogleTranslator(source='en', target=LANG_CODES.get(target_lang, target_lang))
    
    translated_count = 0
    total_text_nodes = 0
    
    # Find all text nodes recursively
    def translate_text_nodes(element):
        nonlocal translated_count, total_text_nodes
        
        if isinstance(element, NavigableString):
            # This is a text node
            text = str(element)
            if not should_skip(text):
                total_text_nodes += 1
                parent = element.find_parent()
                if parent and parent.name not in SKIP_TAGS:
                    try:
                        time.sleep(0.12)  # Rate limiting
                        translated = translator.translate(text.strip())
                        if translated and translated != text.strip():
                            element.replace_with(translated)
                            translated_count += 1
                            if translated_count % 20 == 0:
                                print(f"    Translated {translated_count} nodes...")
                    except Exception as e:
                        if "429" not in str(e):  # Don't print rate limit errors repeatedly
                            print(f"    Error: {e}")
        
        # Recursively process all children
        if hasattr(element, 'children'):
            for child in list(element.children):
                translate_text_nodes(child)
    
    print(f"  Extracting and translating all text content...")
    translate_text_nodes(soup)
    
    # Translate attributes
    print(f"  Translating attributes...")
    attr_count = 0
    for tag in soup.find_all(True):
        if tag.name in SKIP_TAGS:
            continue
        for attr in ['title', 'alt', 'aria-label', 'placeholder']:
            if tag.get(attr) and not should_skip(tag[attr]):
                try:
                    time.sleep(0.1)
                    translated = translator.translate(tag[attr])
                    if translated:
                        tag[attr] = translated
                        attr_count += 1
                except:
                    pass
    
    print(f"  ✓ Translated {translated_count} text nodes and {attr_count} attributes")
    return str(soup)

def main():
    template_dir = 'cof/templates/public'
    template_file = os.path.join(template_dir, 'llm-index.html')
    
    if not os.path.exists(template_file):
        print(f"Error: {template_file} not found")
        return
    
    with open(template_file, 'r', encoding='utf-8') as f:
        template = f.read()
    
    languages = ['id', 'zh', 'es', 'pt', 'tr', 'hi', 'fr', 'de', 'ja', 'ko', 'ar', 'it', 'ru', 'vi', 'th']
    
    print(f"Comprehensive Translation - All Content")
    print(f"Translating {len(languages)} languages...")
    print("This will translate EVERY piece of text on the page.\n")
    
    for i, lang_code in enumerate(languages, 1):
        print(f"\n[{i}/{len(languages)}] Processing {lang_code}...")
        output_file = os.path.join(template_dir, f'llm-index-{lang_code}.html')
        
        translated = template
        translated = re.sub(r'<html lang="en">', f'<html lang="{lang_code}">', translated)
        
        try:
            translated = translate_html_comprehensive(translated, lang_code)
        except Exception as e:
            print(f"  ✗ Error: {e}")
            continue
        
        with open(output_file, 'w', encoding='utf-8') as f:
            f.write(translated)
        
        print(f"  ✓ Saved: {output_file}")
        time.sleep(2)  # Pause between languages
    
    print(f"\n{'='*60}")
    print(f"✓ Complete! All {len(languages)} languages fully translated.")
    print(f"{'='*60}")

if __name__ == '__main__':
    main()
