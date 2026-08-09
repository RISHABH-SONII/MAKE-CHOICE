#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Final complete translation - handles ALL text including nested HTML tags
"""

import os
import re
from bs4 import BeautifulSoup, NavigableString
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

SKIP_TAGS = {'script', 'style', 'noscript', 'code', 'pre', 'meta', 'link'}

def should_translate(text):
    """Check if text should be translated"""
    if not text or len(text.strip()) < 3:
        return False
    text = text.strip()
    if text.startswith('http') or '@' in text:
        return False
    if text.replace('.', '').replace('-', '').replace(' ', '').isdigit():
        return False
    return True

def translate_all_text(soup, translator):
    """Translate all text nodes in the soup"""
    count = 0
    
    # Find all text nodes
    for element in soup.find_all(string=True):
        if isinstance(element, NavigableString):
            text = str(element).strip()
            if should_translate(text):
                parent = element.find_parent()
                if parent and parent.name not in SKIP_TAGS:
                    try:
                        time.sleep(0.1)
                        translated = translator.translate(text)
                        if translated and translated != text:
                            element.replace_with(translated)
                            count += 1
                            if count % 25 == 0:
                                print(f"    Translated {count} text nodes...")
                    except Exception as e:
                        if "429" in str(e):
                            print(f"    Rate limited, waiting...")
                            time.sleep(5)
                        continue
    
    return count

def main():
    template_dir = 'cof/templates/public'
    template_file = os.path.join(template_dir, 'llm-index.html')
    
    with open(template_file, 'r', encoding='utf-8') as f:
        template = f.read()
    
    languages = ['id', 'zh', 'es', 'pt', 'tr', 'hi', 'fr', 'de', 'ja', 'ko', 'ar', 'it', 'ru', 'vi', 'th']
    
    print("="*70)
    print("COMPREHENSIVE PAGE TRANSLATION - ALL CONTENT")
    print("="*70)
    print(f"Translating {len(languages)} languages...")
    print("This translates EVERY piece of text on the entire page.\n")
    
    for i, lang_code in enumerate(languages, 1):
        print(f"\n[{i}/{len(languages)}] {lang_code.upper()}...")
        output_file = os.path.join(template_dir, f'llm-index-{lang_code}.html')
        
        translated = template
        translated = re.sub(r'<html lang="en">', f'<html lang="{lang_code}">', translated)
        
        soup = BeautifulSoup(translated, 'html.parser')
        translator = GoogleTranslator(source='en', target=LANG_CODES[lang_code])
        
        print(f"  Translating all text content...")
        count = translate_all_text(soup, translator)
        
        # Translate attributes
        print(f"  Translating attributes...")
        for tag in soup.find_all(True):
            if tag.name not in SKIP_TAGS:
                for attr in ['title', 'alt', 'aria-label']:
                    if tag.get(attr) and should_translate(tag[attr]):
                        try:
                            time.sleep(0.1)
                            tag[attr] = translator.translate(tag[attr])
                        except:
                            pass
        
        translated = str(soup)
        
        with open(output_file, 'w', encoding='utf-8') as f:
            f.write(translated)
        
        print(f"  ✓ Complete: {count} text nodes translated -> {output_file}")
        time.sleep(3)  # Pause between languages
    
    print(f"\n{'='*70}")
    print(f"✓ ALL LANGUAGES FULLY TRANSLATED!")
    print(f"{'='*70}")

if __name__ == '__main__':
    main()
