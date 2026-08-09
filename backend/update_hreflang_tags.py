#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Script to update hreflang tags in all language versions to link to each other
"""

import os
import re

# All supported languages
LANGUAGES = {
    'en': {'hreflang': 'en', 'url': '/llm/index'},
    'id': {'hreflang': 'id', 'url': '/llm/index/id'},
    'zh': {'hreflang': 'zh', 'url': '/llm/index/zh'},
    'es': {'hreflang': 'es', 'url': '/llm/index/es'},
    'pt': {'hreflang': 'pt', 'url': '/llm/index/pt'},
    'tr': {'hreflang': 'tr', 'url': '/llm/index/tr'},
    'hi': {'hreflang': 'hi', 'url': '/llm/index/hi'},
    'fr': {'hreflang': 'fr', 'url': '/llm/index/fr'},
    'de': {'hreflang': 'de', 'url': '/llm/index/de'},
    'ja': {'hreflang': 'ja', 'url': '/llm/index/ja'},
    'ko': {'hreflang': 'ko', 'url': '/llm/index/ko'},
    'ar': {'hreflang': 'ar', 'url': '/llm/index/ar'},
    'it': {'hreflang': 'it', 'url': '/llm/index/it'},
    'ru': {'hreflang': 'ru', 'url': '/llm/index/ru'},
    'vi': {'hreflang': 'vi', 'url': '/llm/index/vi'},
    'th': {'hreflang': 'th', 'url': '/llm/index/th'}
}

# Additional hreflang variants
ADDITIONAL_HREFLANGS = {
    'en': ['en-US', 'en-GB', 'en-CA', 'en-AU'],
    'id': ['id-ID'],
    'zh': ['zh-CN'],
    'pt': ['pt-BR'],
    'tr': ['tr-TR'],
    'hi': ['hi-IN'],
    'es': ['es-AR', 'es-ES', 'es-MX'],
    'fr': ['fr-FR', 'fr-CA'],
    'de': ['de-DE', 'de-AT'],
    'ja': ['ja-JP'],
    'ko': ['ko-KR'],
    'ar': ['ar-SA', 'ar-EG'],
    'it': ['it-IT'],
    'ru': ['ru-RU'],
    'vi': ['vi-VN'],
    'th': ['th-TH']
}

template_dir = 'cof/templates/public'
base_url = 'https://www.makechoice.org'

def generate_hreflang_tags(current_lang):
    """Generate all hreflang tags for a given language"""
    tags = []
    
    # Add all language variants
    for lang_code, lang_info in LANGUAGES.items():
        # Main language tag
        tags.append(f'    <link rel="alternate" hreflang="{lang_info["hreflang"]}" href="{base_url}{lang_info["url"]}">')
        
        # Additional variants
        if lang_code in ADDITIONAL_HREFLANGS:
            for variant in ADDITIONAL_HREFLANGS[lang_code]:
                tags.append(f'    <link rel="alternate" hreflang="{variant}" href="{base_url}{lang_info["url"]}">')
    
    # Add x-default pointing to English
    tags.append(f'    <link rel="alternate" hreflang="x-default" href="{base_url}/llm/index">')
    
    return '\n'.join(tags)

# Process all language files
files_to_process = ['llm-index.html'] + [f'llm-index-{lang}.html' for lang in LANGUAGES.keys() if lang != 'en']

for filename in files_to_process:
    filepath = os.path.join(template_dir, filename)
    
    if not os.path.exists(filepath):
        print(f'Skipping {filename} (not found)')
        continue
    
    # Determine current language
    if filename == 'llm-index.html':
        current_lang = 'en'
    else:
        current_lang = filename.replace('llm-index-', '').replace('.html', '')
    
    # Read file
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()
    
    # Generate new hreflang tags
    new_hreflang = generate_hreflang_tags(current_lang)
    
    # Replace hreflang section
    # Find the hreflang section (between <!-- Hreflang Tags and -->)
    pattern = r'(<!-- Hreflang Tags.*?-->)(.*?)(\n    <!--)'
    
    def replace_hreflang(match):
        return match.group(1) + '\n' + new_hreflang + match.group(3)
    
    content = re.sub(pattern, replace_hreflang, content, flags=re.DOTALL)
    
    # Write back
    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(content)
    
    print(f'Updated hreflang tags in: {filename}')

print('Done! Updated all hreflang tags.')
