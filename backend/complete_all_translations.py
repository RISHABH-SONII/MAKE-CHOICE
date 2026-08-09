#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Complete translation script - translates ALL remaining English text
Handles paragraphs, list items, headings, and all nested content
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
    if not text or len(text.strip()) < 2:
        return False
    text = text.strip()
    # Skip URLs, emails, pure numbers
    if text.startswith('http') or '@' in text:
        return False
    if text.replace('.', '').replace('-', '').replace(' ', '').isdigit():
        return False
    # Skip if it's just punctuation
    if not any(c.isalnum() for c in text):
        return False
    return True

def translate_all_text_nodes(soup, translator):
    """Translate ALL text nodes in the soup"""
    translated_count = 0
    errors = 0
    
    # Find all text nodes recursively
    all_text_nodes = []
    for element in soup.find_all(string=True):
        if isinstance(element, NavigableString):
            text = str(element).strip()
            if should_translate(text):
                parent = element.find_parent()
                if parent and parent.name not in SKIP_TAGS:
                    all_text_nodes.append(element)
    
    print(f"  Found {len(all_text_nodes)} text nodes to translate")
    
    # Translate each text node
    for i, text_node in enumerate(all_text_nodes, 1):
        text = str(text_node).strip()
        if should_translate(text):
            try:
                time.sleep(0.1)  # Rate limiting
                translated = translator.translate(text)
                if translated and translated != text:
                    text_node.replace_with(translated)
                    translated_count += 1
                    if translated_count % 25 == 0:
                        print(f"    Progress: {translated_count}/{len(all_text_nodes)} translated...")
            except Exception as e:
                errors += 1
                if "429" in str(e) or "rate" in str(e).lower():
                    print(f"    Rate limited, waiting 5 seconds...")
                    time.sleep(5)
                elif errors < 5:  # Only print first few errors
                    print(f"    Error: {e}")
                continue
    
    # Translate attributes
    attr_count = 0
    for tag in soup.find_all(True):
        if tag.name not in SKIP_TAGS:
            for attr in ['title', 'alt', 'aria-label']:
                if tag.get(attr) and should_translate(tag[attr]):
                    try:
                        time.sleep(0.1)
                        translated = translator.translate(tag[attr])
                        if translated:
                            tag[attr] = translated
                            attr_count += 1
                    except:
                        pass
    
    print(f"  ✓ Translated {translated_count} text nodes and {attr_count} attributes")
    return translated_count

def translate_language(lang_code):
    """Translate a single language file completely"""
    template_dir = 'cof/templates/public'
    file_path = os.path.join(template_dir, f'llm-index-{lang_code}.html')
    
    if not os.path.exists(file_path):
        print(f"  File not found: {file_path}")
        return False
    
    print(f"\n[{lang_code.upper()}] Processing...")
    
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()
    
    soup = BeautifulSoup(content, 'html.parser')
    translator = GoogleTranslator(source='en', target=LANG_CODES[lang_code])
    
    count = translate_all_text_nodes(soup, translator)
    
    if count > 0:
        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(str(soup))
        print(f"  ✓ Saved: {file_path}")
        return True
    else:
        print(f"  ✓ Already complete")
        return False

def main():
    # Languages that need completion
    languages = ['es', 'pt', 'tr', 'hi', 'fr', 'de', 'ja', 'ko', 'ar', 'it', 'ru', 'vi', 'th']
    
    print("="*70)
    print("COMPLETE TRANSLATION - ALL REMAINING CONTENT")
    print("="*70)
    print(f"Translating {len(languages)} languages...")
    print("This will translate EVERY piece of English text remaining.\n")
    
    for i, lang_code in enumerate(languages, 1):
        try:
            translate_language(lang_code)
            time.sleep(3)  # Pause between languages
        except KeyboardInterrupt:
            print("\n\nInterrupted by user")
            break
        except Exception as e:
            print(f"  ✗ Error: {e}")
            continue
    
    print(f"\n{'='*70}")
    print("✓ TRANSLATION COMPLETE!")
    print(f"{'='*70}")

if __name__ == '__main__':
    main()
