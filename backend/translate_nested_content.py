#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Improved translation script that handles nested HTML tags properly
Translates entire text content of elements, preserving HTML structure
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

def extract_text_preserving_tags(element):
    """Extract text from element, returning list of (text, is_tag) tuples"""
    result = []
    for child in element.children:
        if isinstance(child, NavigableString):
            text = str(child).strip()
            if text:
                result.append((text, False))
        elif hasattr(child, 'name') and child.name:
            # Get text from nested tag
            nested_text = child.get_text(strip=True)
            if nested_text:
                result.append((nested_text, True))
    return result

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

def translate_element_content(soup, element, translator):
    """Translate all text content in an element, handling nested tags"""
    if element.name in SKIP_TAGS:
        return 0
    
    translated_count = 0
    
    # Get all text nodes in this element
    text_nodes = []
    for child in element.descendants:
        if isinstance(child, NavigableString):
            text = str(child).strip()
            if should_translate(text):
                parent = child.find_parent()
                if parent and parent.name not in SKIP_TAGS:
                    text_nodes.append(child)
    
    # Translate each text node
    for text_node in text_nodes:
        text = str(text_node).strip()
        if should_translate(text):
            try:
                time.sleep(0.1)
                translated = translator.translate(text)
                if translated and translated != text:
                    text_node.replace_with(translated)
                    translated_count += 1
            except Exception as e:
                if "429" in str(e):
                    time.sleep(5)
                continue
    
    return translated_count

def translate_html_complete(html_content, target_lang):
    """Translate ALL text content including nested tags"""
    soup = BeautifulSoup(html_content, 'html.parser')
    translator = GoogleTranslator(source='en', target=LANG_CODES[target_lang])
    
    print(f"  Translating all text content...")
    total_count = 0
    
    # Process all elements that can contain text
    elements_to_process = soup.find_all(['p', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'li', 'td', 'th', 'span', 'div', 'a', 'label', 'button', 'strong', 'em'])
    
    for element in elements_to_process:
        if element.name not in SKIP_TAGS:
            count = translate_element_content(soup, element, translator)
            total_count += count
            if total_count % 30 == 0 and total_count > 0:
                print(f"    Translated {total_count} text nodes...")
    
    # Also process standalone text nodes
    for text_node in soup.find_all(string=True):
        if isinstance(text_node, NavigableString):
            text = str(text_node).strip()
            if should_translate(text):
                parent = text_node.find_parent()
                if parent and parent.name not in SKIP_TAGS:
                    try:
                        time.sleep(0.1)
                        translated = translator.translate(text)
                        if translated and translated != text:
                            text_node.replace_with(translated)
                            total_count += 1
                    except:
                        pass
    
    # Translate attributes
    for tag in soup.find_all(True):
        if tag.name not in SKIP_TAGS:
            for attr in ['title', 'alt', 'aria-label']:
                if tag.get(attr) and should_translate(tag[attr]):
                    try:
                        time.sleep(0.1)
                        tag[attr] = translator.translate(tag[attr])
                    except:
                        pass
    
    print(f"  ✓ Translated {total_count} text elements")
    return str(soup)

def main():
    template_dir = 'cof/templates/public'
    template_file = os.path.join(template_dir, 'llm-index.html')
    
    with open(template_file, 'r', encoding='utf-8') as f:
        template = f.read()
    
    # Languages that still need translation (those with English content)
    languages_to_fix = ['es', 'pt', 'tr', 'hi', 'fr', 'de', 'ja', 'ko', 'ar', 'it', 'ru', 'vi', 'th']
    
    print("="*70)
    print("COMPLETING TRANSLATION FOR REMAINING LANGUAGES")
    print("="*70)
    print(f"Processing {len(languages_to_fix)} languages that need completion...\n")
    
    for i, lang_code in enumerate(languages_to_fix, 1):
        print(f"\n[{i}/{len(languages_to_fix)}] {lang_code.upper()}...")
        output_file = os.path.join(template_dir, f'llm-index-{lang_code}.html')
        
        # Read existing file or use template
        if os.path.exists(output_file):
            with open(output_file, 'r', encoding='utf-8') as f:
                content = f.read()
        else:
            content = template
        
        content = re.sub(r'<html lang="[^"]*">', f'<html lang="{lang_code}">', content)
        
        try:
            translated = translate_html_complete(content, lang_code)
        except Exception as e:
            print(f"  ✗ Error: {e}")
            continue
        
        with open(output_file, 'w', encoding='utf-8') as f:
            f.write(translated)
        
        print(f"  ✓ Saved: {output_file}")
        time.sleep(3)
    
    print(f"\n{'='*70}")
    print(f"✓ COMPLETE!")
    print(f"{'='*70}")

if __name__ == '__main__':
    main()
