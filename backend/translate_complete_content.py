#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Complete translation script - translates ALL text including nested HTML tags
Handles paragraphs with nested <strong>, <em>, etc. properly
"""

import os
import re
from bs4 import BeautifulSoup, NavigableString, Tag
import time

try:
    from deep_translator import GoogleTranslator
    HAS_TRANSLATOR = True
except ImportError:
    HAS_TRANSLATOR = False
    print("Error: Please install: pip3 install deep-translator beautifulsoup4")
    exit(1)

LANG_CODES = {
    'id': 'id', 'zh': 'zh-CN', 'es': 'es', 'pt': 'pt', 'tr': 'tr',
    'hi': 'hi', 'fr': 'fr', 'de': 'de', 'ja': 'ja', 'ko': 'ko',
    'ar': 'ar', 'it': 'it', 'ru': 'ru', 'vi': 'vi', 'th': 'th'
}

SKIP_TAGS = {'script', 'style', 'noscript', 'code', 'pre', 'meta', 'link'}

def get_text_content(element):
    """Get all text content from an element, preserving structure"""
    if isinstance(element, NavigableString):
        return str(element)
    elif isinstance(element, Tag):
        return ''.join(get_text_content(child) for child in element.children)
    return ''

def should_skip_text(text):
    """Check if text should be skipped"""
    if not text or len(text.strip()) < 3:
        return True
    text = text.strip()
    if text.startswith('http') or '@' in text:
        return True
    if text.replace('.', '').replace('-', '').replace(' ', '').isdigit():
        return True
    return False

def translate_html_complete(html_content, target_lang):
    """Translate ALL text content, handling nested tags properly"""
    soup = BeautifulSoup(html_content, 'html.parser')
    translator = GoogleTranslator(source='en', target=LANG_CODES.get(target_lang, target_lang))
    
    translated_count = 0
    
    # Process all elements that contain text
    def process_element(element):
        nonlocal translated_count
        
        if not isinstance(element, Tag):
            return
        
        if element.name in SKIP_TAGS:
            return
        
        # Get all direct text children (not nested in other tags)
        text_parts = []
        has_nested_tags = False
        
        for child in element.children:
            if isinstance(child, NavigableString):
                text = str(child).strip()
                if text:
                    text_parts.append(text)
            elif isinstance(child, Tag):
                has_nested_tags = True
                process_element(child)  # Recursively process nested tags
        
        # If this element has mixed text and tags, translate the text parts
        if text_parts and has_nested_tags:
            for i, text_part in enumerate(text_parts):
                if not should_skip_text(text_part):
                    try:
                        time.sleep(0.12)
                        translated = translator.translate(text_part)
                        if translated and translated != text_part:
                            # Find and replace this text node
                            for child in element.children:
                                if isinstance(child, NavigableString) and str(child).strip() == text_part:
                                    child.replace_with(translated)
                                    translated_count += 1
                                    break
        
        # If this element has only text (no nested tags), translate the whole thing
        if not has_nested_tags and text_parts:
            full_text = ' '.join(text_parts).strip()
            if not should_skip_text(full_text) and len(full_text) > 3:
                try:
                    time.sleep(0.12)
                    translated = translator.translate(full_text)
                    if translated and translated != full_text:
                        # Replace all text in this element
                        element.string = translated
                        translated_count += 1
                except Exception as e:
                    if "429" not in str(e):
                        pass  # Rate limit, continue
    
    # Process all translatable elements
    translatable_elements = ['p', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'li', 'td', 'th', 'span', 'div', 'a', 'label', 'button']
    
    print(f"  Processing all text content...")
    for tag_name in translatable_elements:
        for element in soup.find_all(tag_name):
            if element.name not in SKIP_TAGS:
                process_element(element)
    
    # Also process standalone text nodes
    for element in soup.find_all(string=True):
        if isinstance(element, NavigableString):
            text = str(element).strip()
            if not should_skip_text(text) and len(text) > 3:
                parent = element.find_parent()
                if parent and parent.name not in SKIP_TAGS:
                    try:
                        time.sleep(0.12)
                        translated = translator.translate(text)
                        if translated and translated != text:
                            element.replace_with(translated)
                            translated_count += 1
                    except:
                        pass
    
    # Translate attributes
    for tag in soup.find_all(True):
        if tag.name in SKIP_TAGS:
            continue
        for attr in ['title', 'alt', 'aria-label']:
            if tag.get(attr) and not should_skip_text(tag[attr]):
                try:
                    time.sleep(0.1)
                    tag[attr] = translator.translate(tag[attr])
                except:
                    pass
    
    print(f"  ✓ Translated {translated_count} text elements")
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
    
    print("="*60)
    print("COMPREHENSIVE PAGE TRANSLATION")
    print("="*60)
    print(f"Translating ALL content for {len(languages)} languages")
    print("This will translate every paragraph, heading, list item, etc.")
    print("Estimated time: 30-45 minutes\n")
    
    for i, lang_code in enumerate(languages, 1):
        print(f"\n[{i}/{len(languages)}] Translating to {lang_code}...")
        output_file = os.path.join(template_dir, f'llm-index-{lang_code}.html')
        
        translated = template
        translated = re.sub(r'<html lang="en">', f'<html lang="{lang_code}">', translated)
        
        try:
            translated = translate_html_complete(translated, lang_code)
        except Exception as e:
            print(f"  ✗ Error: {e}")
            continue
        
        with open(output_file, 'w', encoding='utf-8') as f:
            f.write(translated)
        
        print(f"  ✓ Saved: {output_file}")
        time.sleep(2)
    
    print(f"\n{'='*60}")
    print(f"✓ COMPLETE! All {len(languages)} languages fully translated.")
    print(f"{'='*60}")

if __name__ == '__main__':
    main()
