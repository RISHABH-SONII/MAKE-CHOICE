#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Script to add language switchers to all language versions
"""

import os
import re

# Language names in their native scripts
LANGUAGE_NAMES = {
    'en': 'English',
    'id': 'Bahasa Indonesia',
    'zh': '中文 (Chinese)',
    'es': 'Español',
    'pt': 'Português',
    'tr': 'Türkçe',
    'hi': 'हिन्दी',
    'fr': 'Français',
    'de': 'Deutsch',
    'ja': '日本語',
    'ko': '한국어',
    'ar': 'العربية',
    'it': 'Italiano',
    'ru': 'Русский',
    'vi': 'Tiếng Việt',
    'th': 'ไทย'
}

# Language switcher header text in different languages
SWITCHER_HEADERS = {
    'en': 'Available Languages / Bahasa Tersedia / 可用语言 / Idiomas Disponibles:',
    'id': 'Bahasa Tersedia / Available Languages:',
    'zh': '可用语言 / Available Languages:',
    'es': 'Idiomas Disponibles / Available Languages:',
    'pt': 'Idiomas Disponíveis / Available Languages:',
    'tr': 'Mevcut Diller / Available Languages:',
    'hi': 'उपलब्ध भाषाएं / Available Languages:',
    'fr': 'Langues Disponibles / Available Languages:',
    'de': 'Verfügbare Sprachen / Available Languages:',
    'ja': '利用可能な言語 / Available Languages:',
    'ko': '사용 가능한 언어 / Available Languages:',
    'ar': 'اللغات المتاحة / Available Languages:',
    'it': 'Lingue Disponibili / Available Languages:',
    'ru': 'Доступные Языки / Available Languages:',
    'vi': 'Ngôn Ngữ Có Sẵn / Available Languages:',
    'th': 'ภาษาที่มี / Available Languages:'
}

# URL paths
URLS = {
    'en': '/llm/index',
    'id': '/llm/index/id',
    'zh': '/llm/index/zh',
    'es': '/llm/index/es',
    'pt': '/llm/index/pt',
    'tr': '/llm/index/tr',
    'hi': '/llm/index/hi',
    'fr': '/llm/index/fr',
    'de': '/llm/index/de',
    'ja': '/llm/index/ja',
    'ko': '/llm/index/ko',
    'ar': '/llm/index/ar',
    'it': '/llm/index/it',
    'ru': '/llm/index/ru',
    'vi': '/llm/index/vi',
    'th': '/llm/index/th'
}

# Color scheme for language buttons
COLORS = [
    '#4a90e2', '#28a745', '#dc3545', '#ffc107', '#17a2b8',
    '#6f42c1', '#fd7e14', '#20c997', '#343a40', '#e83e8c',
    '#007bff', '#28a745', '#6c757d', '#dc3545', '#ffc107', '#17a2b8'
]

def generate_language_switcher(current_lang):
    """Generate language switcher HTML"""
    header = SWITCHER_HEADERS.get(current_lang, SWITCHER_HEADERS['en'])
    
    buttons = []
    color_idx = 0
    for lang_code, lang_name in LANGUAGE_NAMES.items():
        url = URLS[lang_code]
        color = COLORS[color_idx % len(COLORS)]
        text_color = '#000' if color in ['#ffc107'] else '#fff'
        
        buttons.append(f'                <a href="{url}" style="padding: 5px 10px; background: {color}; color: {text_color}; text-decoration: none; border-radius: 4px; font-size: 0.9rem;">{lang_name}</a>')
        color_idx += 1
    
    switcher_html = f'''        <!-- Language Switcher -->
        <div style="margin-top: 20px; padding: 15px; background: #f8f9fa; border-radius: 8px; border: 1px solid #dee2e6;">
            <strong>{header}</strong>
            <div style="margin-top: 10px; display: flex; flex-wrap: wrap; gap: 10px;">
{chr(10).join(buttons)}
            </div>
        </div>'''
    
    return switcher_html

template_dir = 'cof/templates/public'
files_to_process = ['llm-index.html'] + [f'llm-index-{lang}.html' for lang in LANGUAGE_NAMES.keys() if lang != 'en']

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
    
    # Check if language switcher already exists
    if 'Language Switcher' in content:
        print(f'Language switcher already exists in {filename}, skipping...')
        continue
    
    # Generate language switcher
    switcher = generate_language_switcher(current_lang)
    
    # Insert after the header closing tag (before </header>)
    pattern = r'(</header>)'
    replacement = switcher + r'\n    ' + r'\1'
    
    content = re.sub(pattern, replacement, content)
    
    # Write back
    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(content)
    
    print(f'Added language switcher to: {filename}')

print('Done! Added language switchers to all files.')
