#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Efficient comprehensive translation script for llm-index.html
Uses BeautifulSoup to extract and translate all text content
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
    print("Warning: deep-translator not available")

LANG_CODES = {
    'id': 'id', 'zh': 'zh-CN', 'es': 'es', 'pt': 'pt', 'tr': 'tr',
    'hi': 'hi', 'fr': 'fr', 'de': 'de', 'ja': 'ja', 'ko': 'ko',
    'ar': 'ar', 'it': 'it', 'ru': 'ru', 'vi': 'vi', 'th': 'th'
}

SKIP_TAGS = {'script', 'style', 'noscript', 'code', 'pre', 'meta', 'link'}

def translate_html_comprehensive(html_content, target_lang):
    """Translate all text in HTML while preserving structure"""
    if not HAS_TRANSLATOR:
        print("  Error: Translator not available")
        return html_content
    
    soup = BeautifulSoup(html_content, 'html.parser')
    translator = GoogleTranslator(source='en', target=LANG_CODES.get(target_lang, target_lang))
    
    # Collect all text nodes first
    text_nodes = []
    def collect_text(node, parent_tag=None):
        if isinstance(node, NavigableString):
            text = str(node).strip()
            if text and len(text) > 2:
                parent = node.find_parent()
                if parent and parent.name not in SKIP_TAGS:
                    # Skip URLs, emails, numbers
                    if not (text.startswith('http') or '@' in text or 
                           text.replace('.', '').replace('-', '').isdigit()):
                        text_nodes.append((node, text))
        elif hasattr(node, 'children'):
            for child in list(node.children):
                collect_text(child, node.name if hasattr(node, 'name') else None)
    
    collect_text(soup)
    print(f"  Found {len(text_nodes)} text nodes to translate")
    
    # Translate in batches
    translated_count = 0
    for node, text in text_nodes:
        try:
            time.sleep(0.15)  # Rate limiting
            translated = translator.translate(text)
            if translated and translated != text:
                node.replace_with(translated)
                translated_count += 1
                if translated_count % 10 == 0:
                    print(f"    Translated {translated_count}/{len(text_nodes)} nodes...")
        except Exception as e:
            print(f"    Error translating '{text[:30]}...': {e}")
            continue
    
    # Translate attributes
    for tag in soup.find_all(True):
        if tag.name in SKIP_TAGS:
            continue
        for attr in ['title', 'alt', 'aria-label']:
            if tag.get(attr):
                try:
                    time.sleep(0.1)
                    tag[attr] = translator.translate(tag[attr])
                except:
                    pass
    
    print(f"  ✓ Translated {translated_count} text nodes")
    return str(soup)

def main():
    template_dir = 'cof/templates/public'
    template_file = os.path.join(template_dir, 'llm-index.html')
    
    if not os.path.exists(template_file):
        print(f"Error: {template_file} not found")
        return
    
    if not HAS_TRANSLATOR:
        print("Please install: pip3 install deep-translator beautifulsoup4")
        return
    
    with open(template_file, 'r', encoding='utf-8') as f:
        template = f.read()
    
    languages = ['id', 'zh', 'es', 'pt', 'tr', 'hi', 'fr', 'de', 'ja', 'ko', 'ar', 'it', 'ru', 'vi', 'th']
    
    print(f"Translating {len(languages)} languages...")
    print("This will take 20-40 minutes due to API rate limits.\n")
    
    for i, lang_code in enumerate(languages, 1):
        print(f"\n[{i}/{len(languages)}] Processing {lang_code}...")
        output_file = os.path.join(template_dir, f'llm-index-{lang_code}.html')
        
        translated = template
        translated = re.sub(r'<html lang="en">', f'<html lang="{lang_code}">', translated)
        translated = translate_html_comprehensive(translated, lang_code)
        
        with open(output_file, 'w', encoding='utf-8') as f:
            f.write(translated)
        
        print(f"  ✓ Saved: {output_file}")
        time.sleep(2)  # Pause between languages
    
    print(f"\n{'='*60}")
    print(f"✓ Complete! Translated all {len(languages)} languages.")
    print(f"{'='*60}")
    print("It will take time due to API rate limits, but will translate everything.")

if __name__ == '__main__':
    main()
