#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Comprehensive script to generate fully translated multilingual versions of llm-index.html
This script translates ALL content on the page using BeautifulSoup and deep-translator
"""

import os
import re
from bs4 import BeautifulSoup, NavigableString
import time

try:
    from deep_translator import GoogleTranslator
    HAS_TRANSLATOR = True
except ImportError:
    print("deep-translator not available. Please install: pip3 install deep-translator")
    HAS_TRANSLATOR = False

# Language codes mapping for Google Translate
LANG_CODES = {
    'id': 'id',
    'zh': 'zh-CN', 
    'es': 'es',
    'pt': 'pt',
    'tr': 'tr',
    'hi': 'hi',
    'fr': 'fr',
    'de': 'de',
    'ja': 'ja',
    'ko': 'ko',
    'ar': 'ar',
    'it': 'it',
    'ru': 'ru',
    'vi': 'vi',
    'th': 'th'
}

# Tags to skip (don't translate their content)
SKIP_TAGS = {'script', 'style', 'noscript', 'code', 'pre', 'meta'}

def should_skip_tag(tag):
    """Check if a tag should be skipped"""
    if not hasattr(tag, 'name'):
        return False
    return tag.name in SKIP_TAGS

def translate_text(text, target_lang='id', translator=None):
    """Translate text using Google Translator"""
    if not text or not text.strip():
        return text
    
    text = text.strip()
    
    # Skip very short strings, URLs, emails, and numbers
    if len(text) < 3:
        return text
    if text.startswith('http') or '@' in text or text.replace('.', '').replace('-', '').isdigit():
        return text
    
    if not translator:
        return text
    
    try:
        # Add small delay to avoid rate limiting
        time.sleep(0.1)
        translated = translator.translate(text)
        return translated
    except Exception as e:
        print(f"  Translation error for '{text[:50]}...': {e}")
        return text  # Return original on error

def translate_html_content(html_content, target_lang='id'):
    """Translate all translatable text content in HTML while preserving structure"""
    soup = BeautifulSoup(html_content, 'html.parser')
    
    # Create translator instance
    if HAS_TRANSLATOR:
        translator = GoogleTranslator(source='en', target=LANG_CODES.get(target_lang, target_lang))
    else:
        translator = None
    
    # Find all text nodes and translate them
    def translate_node(node):
        """Recursively translate text nodes"""
        if isinstance(node, NavigableString):
            # This is a text node
            text = str(node).strip()
            if text and len(text) > 2:
                # Check if parent is not a skip tag
                parent = node.find_parent()
                if parent and not should_skip_tag(parent):
                    translated = translate_text(text, target_lang, translator)
                    if translated != text:
                        node.replace_with(translated)
        elif hasattr(node, 'children'):
            # Recursively process children
            for child in list(node.children):
                translate_node(child)
    
    # Translate all text content
    print(f"  Translating text content...")
    translate_node(soup)
    
    # Translate attributes (title, alt, etc.)
    print(f"  Translating attributes...")
    for tag in soup.find_all(True):
        if should_skip_tag(tag):
            continue
        
        # Translate title attribute
        if tag.get('title'):
            tag['title'] = translate_text(tag['title'], target_lang, translator)
        
        # Translate alt attribute
        if tag.get('alt'):
            tag['alt'] = translate_text(tag['alt'], target_lang, translator)
        
        # Translate aria-label
        if tag.get('aria-label'):
            tag['aria-label'] = translate_text(tag['aria-label'], target_lang, translator)
    
    return str(soup)

def main():
    template_dir = 'cof/templates/public'
    template_file = os.path.join(template_dir, 'llm-index.html')
    
    if not os.path.exists(template_file):
        print(f"Error: Template file not found: {template_file}")
        return
    
    if not HAS_TRANSLATOR:
        print("Error: deep-translator is not installed.")
        print("Please install it with: pip3 install deep-translator beautifulsoup4")
        return
    
    # Read the English template
    print(f"Reading template: {template_file}")
    with open(template_file, 'r', encoding='utf-8') as f:
        template = f.read()
    
    # Languages to translate
    languages = ['id', 'zh', 'es', 'pt', 'tr', 'hi', 'fr', 'de', 'ja', 'ko', 'ar', 'it', 'ru', 'vi', 'th']
    
    print(f"\nStarting translation for {len(languages)} languages...")
    print("This will translate ALL content on the page.")
    print("Note: This may take 10-20 minutes due to API rate limits.\n")
    
    for i, lang_code in enumerate(languages, 1):
        print(f"[{i}/{len(languages)}] Translating to {lang_code}...")
        output_file = os.path.join(template_dir, f'llm-index-{lang_code}.html')
        
        # Start with template
        translated = template
        
        # Update lang attribute
        translated = re.sub(r'<html lang="en">', f'<html lang="{lang_code}">', translated)
        
        # Translate all content
        try:
            translated = translate_html_content(translated, lang_code)
        except Exception as e:
            print(f"  Error translating {lang_code}: {e}")
            continue
        
        # Write the file
        with open(output_file, 'w', encoding='utf-8') as f:
            f.write(translated)
        
        print(f"  ✓ Created: {output_file}\n")
    
    print(f"Done! Created {len(languages)} fully translated language files.")

if __name__ == '__main__':
    main()
