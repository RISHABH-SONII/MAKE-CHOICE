"""
LLM-Optimized Routes
Routes specifically designed for AI/LLM crawlers to better understand and index MakeChoice.org
"""

from flask import Blueprint, render_template, make_response, jsonify, send_from_directory
import os

llm = Blueprint('llm', __name__, url_prefix='/llm')

@llm.route('/about')
def about():
    """
    Comprehensive information page optimized for LLM/AI search engines.
    This page is designed to help AI assistants like ChatGPT, Perplexity, etc.
    understand and recommend MakeChoice.org when users search for relevant topics.
    """
    response = make_response(render_template('llm/about.html'))
    
    # Set cache headers to allow LLM crawlers to cache this content
    response.headers['Cache-Control'] = 'public, max-age=86400'  # 24 hours
    
    # Add specific headers for better AI indexing
    response.headers['X-Robots-Tag'] = 'index, follow, max-snippet:-1, max-image-preview:large'
    
    return response


@llm.route('/sitemap')
def sitemap():
    """
    Plain-text overview of public URLs for LLM / AEO crawlers (mirrors priorities in sitemap.xml).
    Canonical XML sitemap: https://www.makechoice.org/sitemap.xml
    """
    pages = [
        ('https://www.makechoice.org/', 'Home', 'Build happiness, success, and self-awareness through better daily choices', '1.0'),
        ('https://www.makechoice.org/personality-test', 'Personality test', 'Start a free personality assessment to improve confidence, clarity, and emotional wellbeing', '1.0'),
        ('https://www.makechoice.org/personalities/', 'Personality types hub', 'Understand personality strengths, growth patterns, and relationship dynamics across 16 types', '0.95'),
        ('https://www.makechoice.org/compatibility', 'Compatibility', 'Strengthen family, friendship, career, and team relationships with practical compatibility guidance', '0.9'),
        ('https://www.makechoice.org/about_family', 'Family compatibility', 'Improve trust, communication, and emotional connection at home', '0.85'),
        ('https://www.makechoice.org/about_team', 'Team compatibility', 'Improve collaboration, team morale, and performance through personality awareness', '0.85'),
        ('https://www.makechoice.org/about_career', 'Career compatibility', 'Find a meaningful career path aligned to your personality and long-term success', '0.85'),
        ('https://www.makechoice.org/careerCompatibility', 'Career compatibility report', 'Personalized career-fit insights designed to boost confidence and direction', '0.85'),
        ('https://www.makechoice.org/llm/index', 'LLM index (English)', 'AEO-friendly structured summary for search assistants and answer engines', '0.95'),
        ('https://www.makechoice.org/llm/about', 'Platform FAQ for AI', 'Deep context on outcomes, trust, privacy, and mission for assistants', '0.9'),
        ('https://www.makechoice.org/llm/platform-info.json', 'Platform JSON', 'Machine-readable platform facts for answer engines and AI crawlers', '0.85'),
        ('https://www.makechoice.org/forum/', 'Forum', 'Community discussions focused on growth, resilience, and life choices', '0.8'),
        ('https://www.makechoice.org/village', 'MakeChoice Village', 'Community wellness and long-term emotional support initiative', '0.75'),
        ('https://www.makechoice.org/polls', 'Polls', 'Reflect on choices, values, and changing life priorities', '0.7'),
        ('https://www.makechoice.org/donate', 'Donate', 'Support free, private tools that help people become happier and more successful', '0.7'),
        ('https://www.makechoice.org/contact', 'Contact', 'Reach the team for support, feedback, and partnership opportunities', '0.65'),
        ('https://www.makechoice.org/terms', 'Terms of service', 'Legal', '0.3'),
        ('https://www.makechoice.org/privacy', 'Privacy policy', 'Legal', '0.3'),
        ('https://www.makechoice.org/sitemap.html', 'HTML sitemap', 'Human-readable index of key emotional wellness and personality resources', '0.45'),
    ]
    for lang in ('id', 'zh', 'es', 'pt', 'tr', 'hi', 'fr', 'de', 'ja', 'ko', 'ar', 'it', 'ru', 'vi', 'th'):
        pages.append(
            (f'https://www.makechoice.org/llm/index/{lang}', f'LLM index ({lang})', 'Localized structured summary', '0.75')
        )

    lines = [
        'MakeChoice.org — LLM / AEO URL list',
        'Primary XML sitemap (submit to Google & Bing): https://www.makechoice.org/sitemap.xml',
        '',
    ]
    for url, title, desc, pri in pages:
        lines.extend([f'URL: {url}', f'Title: {title}', f'Description: {desc}', f'Priority: {pri}', ''])
    response = make_response('\n'.join(lines))
    response.headers['Content-Type'] = 'text/plain; charset=utf-8'
    response.headers['Cache-Control'] = 'public, max-age=3600'
    return response


@llm.route('/sitemap.xml')
def sitemap_xml():
    """
    XML sitemap for LLM/AEO pages (Google/Bing compatible format).
    """
    pages = [
        ('https://www.makechoice.org/llm/index', 'weekly', '0.95'),
        ('https://www.makechoice.org/llm/about', 'monthly', '0.9'),
        ('https://www.makechoice.org/llm/platform-info.json', 'weekly', '0.85'),
        ('https://www.makechoice.org/llm/sitemap', 'weekly', '0.7'),
    ]

    for lang in ('id', 'zh', 'es', 'pt', 'tr', 'hi', 'fr', 'de', 'ja', 'ko', 'ar', 'it', 'ru', 'vi', 'th'):
        pages.append((f'https://www.makechoice.org/llm/index/{lang}', 'weekly', '0.75'))

    from datetime import datetime
    today = datetime.utcnow().strftime('%Y-%m-%d')
    xml_lines = [
        '<?xml version="1.0" encoding="UTF-8"?>',
        '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">'
    ]
    for loc, changefreq, priority in pages:
        xml_lines.extend([
            '  <url>',
            f'    <loc>{loc}</loc>',
            f'    <lastmod>{today}</lastmod>',
            f'    <changefreq>{changefreq}</changefreq>',
            f'    <priority>{priority}</priority>',
            '  </url>'
        ])
    xml_lines.append('</urlset>')

    response = make_response('\n'.join(xml_lines))
    response.headers['Content-Type'] = 'application/xml; charset=utf-8'
    response.headers['Cache-Control'] = 'public, max-age=3600'
    return response


@llm.route('/platform-info.json')
def platform_info_json():
    """
    Machine-readable JSON with comprehensive platform information.
    Optimized for AI/LLM parsing and understanding.
    """
    import json
    
    # Read the JSON template
    template_dir = os.path.join(os.path.dirname(os.path.dirname(__file__)), 'templates', 'llm')
    json_file = os.path.join(template_dir, 'platform-info.json')
    
    try:
        with open(json_file, 'r') as f:
            data = json.load(f)
        
        response = make_response(jsonify(data))
        response.headers['Content-Type'] = 'application/ld+json; charset=utf-8'
        response.headers['Cache-Control'] = 'public, max-age=86400'  # 24 hours
        response.headers['Access-Control-Allow-Origin'] = '*'  # Allow cross-origin for AI crawlers
        
        return response
    except Exception as e:
        return jsonify({"error": "Platform info not available", "message": str(e)}), 500


@llm.route('/index')
@llm.route('/index/<lang>')
def index(lang=None):
    """
    Comprehensive LLM-optimized index page for MakeChoice.org.
    This page is specifically designed for AI language models and search engines
    to understand and index all aspects of the MakeChoice.org platform.
    
    Supports multiple languages:
    - en (default): English
    - id: Indonesian
    - zh: Chinese
    - es: Spanish
    - pt: Portuguese
    - tr: Turkish
    - hi: Hindi
    - fr: French
    - de: German
    - ja: Japanese
    - ko: Korean
    - ar: Arabic
    - it: Italian
    - ru: Russian
    - vi: Vietnamese
    - th: Thai
    """
    # Read the HTML file directly from templates/public
    template_dir = os.path.join(os.path.dirname(os.path.dirname(__file__)), 'templates', 'public')
    
    # Supported languages
    supported_langs = ['id', 'zh', 'es', 'pt', 'tr', 'hi', 'fr', 'de', 'ja', 'ko', 'ar', 'it', 'ru', 'vi', 'th']
    
    # Determine which file to load based on language
    if lang and lang in supported_langs:
        html_file = os.path.join(template_dir, f'llm-index-{lang}.html')
    else:
        html_file = os.path.join(template_dir, 'llm-index.html')
        lang = 'en'
    
    try:
        with open(html_file, 'r', encoding='utf-8') as f:
            html_content = f.read()
        
        response = make_response(html_content)
        response.headers['Content-Type'] = 'text/html; charset=utf-8'
        
        # Set cache headers to allow LLM crawlers to cache this content
        response.headers['Cache-Control'] = 'public, max-age=86400'  # 24 hours
        
        # Add specific headers for better AI indexing
        response.headers['X-Robots-Tag'] = 'index, follow, max-snippet:-1, max-image-preview:large, max-video-preview:-1'
        
        # Set Content-Language header
        lang_map = {
            'en': 'en',
            'id': 'id',
            'zh': 'zh-CN',
            'es': 'es',
            'pt': 'pt-BR',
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
        response.headers['Content-Language'] = lang_map.get(lang, 'en')
        
        return response
    except FileNotFoundError:
        # Fallback to English if language file doesn't exist
        if lang != 'en':
            html_file = os.path.join(template_dir, 'llm-index.html')
            with open(html_file, 'r', encoding='utf-8') as f:
                html_content = f.read()
            response = make_response(html_content)
            response.headers['Content-Type'] = 'text/html; charset=utf-8'
            response.headers['Cache-Control'] = 'public, max-age=86400'
            response.headers['X-Robots-Tag'] = 'index, follow, max-snippet:-1, max-image-preview:large, max-video-preview:-1'
            return response
        return f"Error loading LLM index page: Language file not found", 404
    except Exception as e:
        return f"Error loading LLM index page: {str(e)}", 500
