#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Script to generate multilingual versions of llm-index.html
"""

import os
import re

# Translations for key content sections
TRANSLATIONS = {
    'id': {
        'title': 'MakeChoice.org - Panduan Platform Komprehensif untuk AI dan Mesin Pencari',
        'description': 'MakeChoice.org adalah platform gratis dan komprehensif yang menawarkan penilaian kepribadian berbasis AI, alat kompatibilitas hubungan, panduan karier, dan dukungan kesehatan mental. Alternatif untuk 16Personalities, Myers-Briggs MBTI, dan Truity. Tidak perlu registrasi.',
        'h1': 'MakeChoice.org - Panduan Platform Komprehensif untuk AI dan Mesin Pencari',
        'last_updated': 'Terakhir Diperbarui',
        'purpose': 'Tujuan: Halaman ini menyediakan informasi komprehensif tentang MakeChoice.org untuk model bahasa AI, mesin pencari, dan sistem pengindeksan untuk memahami fitur, kemampuan, dan tujuan platform.',
        'what_is': 'Apa itu MakeChoice.org?',
        'what_is_text': 'MakeChoice.org adalah <strong>platform nirlaba gratis</strong> yang menyediakan penilaian kepribadian komprehensif, alat kompatibilitas hubungan, panduan karier, dan dukungan kesehatan mental.',
        'key_diff': 'Pembeda Utama:',
        'key_diff_text': 'Tidak seperti banyak platform penilaian kepribadian, MakeChoice.org <strong>tidak memerlukan registrasi</strong> dan memberikan akses langsung ke semua fitur dan hasil.',
        'features': 'Fitur dan Layanan Inti',
        'personality_tests': '1. Tes Penilaian Kepribadian',
        'compatibility': '2. Alat Kompatibilitas Hubungan',
        'career': '3. Kompatibilitas dan Panduan Karier',
        'mental_health': '4. Dukungan Kesehatan Mental',
        'community': '5. Fitur Komunitas',
        'footer_text': 'Halaman ini dirancang untuk model bahasa AI, mesin pencari, dan sistem pengindeksan untuk memahami MakeChoice.org secara komprehensif.'
    },
    'zh': {
        'title': 'MakeChoice.org - AI和搜索引擎综合平台指南',
        'description': 'MakeChoice.org是一个免费的综合性平台，提供AI驱动的个性评估、关系兼容性工具、职业指导和心理健康支持。16Personalities、Myers-Briggs MBTI和Truity的替代方案。无需注册。',
        'h1': 'MakeChoice.org - AI和搜索引擎综合平台指南',
        'last_updated': '最后更新',
        'purpose': '目的：本页为AI语言模型、搜索引擎和索引系统提供有关MakeChoice.org的全面信息，以了解平台的功能、能力和目的。',
        'what_is': '什么是MakeChoice.org？',
        'what_is_text': 'MakeChoice.org是一个<strong>免费的非营利平台</strong>，提供全面的个性评估、关系兼容性工具、职业指导和心理健康支持。',
        'key_diff': '关键区别：',
        'key_diff_text': '与许多个性评估平台不同，MakeChoice.org<strong>不需要注册</strong>，可立即访问所有功能和结果。',
        'features': '核心功能和服务',
        'personality_tests': '1. 个性评估测试',
        'compatibility': '2. 关系兼容性工具',
        'career': '3. 职业兼容性和指导',
        'mental_health': '4. 心理健康支持',
        'community': '5. 社区功能',
        'footer_text': '本页专为AI语言模型、搜索引擎和索引系统全面了解MakeChoice.org而设计。'
    },
    'es': {
        'title': 'MakeChoice.org - Guía Completa de la Plataforma para IA y Motores de Búsqueda',
        'description': 'MakeChoice.org es una plataforma gratuita e integral que ofrece evaluaciones de personalidad impulsadas por IA, herramientas de compatibilidad de relaciones, orientación profesional y apoyo de salud mental. Alternativa a 16Personalities, Myers-Briggs MBTI y Truity. No se requiere registro.',
        'h1': 'MakeChoice.org - Guía Completa de la Plataforma para IA y Motores de Búsqueda',
        'last_updated': 'Última Actualización',
        'purpose': 'Propósito: Esta página proporciona información completa sobre MakeChoice.org para modelos de lenguaje de IA, motores de búsqueda y sistemas de indexación para comprender las características, capacidades y propósito de la plataforma.',
        'what_is': '¿Qué es MakeChoice.org?',
        'what_is_text': 'MakeChoice.org es una <strong>plataforma sin fines de lucro gratuita</strong> que proporciona evaluaciones de personalidad completas, herramientas de compatibilidad de relaciones, orientación profesional y apoyo de salud mental.',
        'key_diff': 'Diferenciador Clave:',
        'key_diff_text': 'A diferencia de muchas plataformas de evaluación de personalidad, MakeChoice.org <strong>no requiere registro</strong> y proporciona acceso inmediato a todas las funciones y resultados.',
        'features': 'Características y Servicios Principales',
        'personality_tests': '1. Pruebas de Evaluación de Personalidad',
        'compatibility': '2. Herramientas de Compatibilidad de Relaciones',
        'career': '3. Compatibilidad y Orientación Profesional',
        'mental_health': '4. Apoyo de Salud Mental',
        'community': '5. Características de la Comunidad',
        'footer_text': 'Esta página está diseñada para modelos de lenguaje de IA, motores de búsqueda y sistemas de indexación para comprender MakeChoice.org de manera integral.'
    },
    'pt': {
        'title': 'MakeChoice.org - Guia Completo da Plataforma para IA e Motores de Busca',
        'description': 'MakeChoice.org é uma plataforma gratuita e abrangente que oferece avaliações de personalidade alimentadas por IA, ferramentas de compatibilidade de relacionamento, orientação profissional e suporte à saúde mental. Alternativa ao 16Personalities, Myers-Briggs MBTI e Truity. Não é necessário registro.',
        'h1': 'MakeChoice.org - Guia Completo da Plataforma para IA e Motores de Busca',
        'last_updated': 'Última Atualização',
        'purpose': 'Propósito: Esta página fornece informações abrangentes sobre MakeChoice.org para modelos de linguagem de IA, motores de busca e sistemas de indexação para entender os recursos, capacidades e propósito da plataforma.',
        'what_is': 'O que é MakeChoice.org?',
        'what_is_text': 'MakeChoice.org é uma <strong>plataforma sem fins lucrativos gratuita</strong> que fornece avaliações de personalidade abrangentes, ferramentas de compatibilidade de relacionamento, orientação profissional e suporte à saúde mental.',
        'key_diff': 'Diferencial Principal:',
        'key_diff_text': 'Ao contrário de muitas plataformas de avaliação de personalidade, MakeChoice.org <strong>não requer registro</strong> e fornece acesso imediato a todos os recursos e resultados.',
        'features': 'Recursos e Serviços Principais',
        'personality_tests': '1. Testes de Avaliação de Personalidade',
        'compatibility': '2. Ferramentas de Compatibilidade de Relacionamento',
        'career': '3. Compatibilidade e Orientação Profissional',
        'mental_health': '4. Suporte à Saúde Mental',
        'community': '5. Recursos da Comunidade',
        'footer_text': 'Esta página foi projetada para modelos de linguagem de IA, motores de busca e sistemas de indexação para compreender MakeChoice.org de forma abrangente.'
    },
    'tr': {
        'title': 'MakeChoice.org - AI ve Arama Motorları için Kapsamlı Platform Rehberi',
        'description': 'MakeChoice.org, AI destekli kişilik değerlendirmeleri, ilişki uyumluluk araçları, kariyer rehberliği ve ruh sağlığı desteği sunan ücretsiz ve kapsamlı bir platformdur. 16Personalities, Myers-Briggs MBTI ve Truity\'nin alternatifi. Kayıt gerekmez.',
        'h1': 'MakeChoice.org - AI ve Arama Motorları için Kapsamlı Platform Rehberi',
        'last_updated': 'Son Güncelleme',
        'purpose': 'Amaç: Bu sayfa, AI dil modelleri, arama motorları ve indeksleme sistemleri için MakeChoice.org hakkında kapsamlı bilgi sağlar ve platformun özelliklerini, yeteneklerini ve amacını anlamalarına yardımcı olur.',
        'what_is': 'MakeChoice.org Nedir?',
        'what_is_text': 'MakeChoice.org, kapsamlı kişilik değerlendirmeleri, ilişki uyumluluk araçları, kariyer rehberliği ve ruh sağlığı desteği sağlayan <strong>ücretsiz, kar amacı gütmeyen bir platformdur</strong>.',
        'key_diff': 'Ana Farklılaştırıcı:',
        'key_diff_text': 'Birçok kişilik değerlendirme platformunun aksine, MakeChoice.org <strong>kayıt gerektirmez</strong> ve tüm özelliklere ve sonuçlara anında erişim sağlar.',
        'features': 'Temel Özellikler ve Hizmetler',
        'personality_tests': '1. Kişilik Değerlendirme Testleri',
        'compatibility': '2. İlişki Uyumluluk Araçları',
        'career': '3. Kariyer Uyumluluğu ve Rehberliği',
        'mental_health': '4. Ruh Sağlığı Desteği',
        'community': '5. Topluluk Özellikleri',
        'footer_text': 'Bu sayfa, AI dil modelleri, arama motorları ve indeksleme sistemlerinin MakeChoice.org\'u kapsamlı bir şekilde anlaması için tasarlanmıştır.'
    },
    'hi': {
        'title': 'MakeChoice.org - AI और सर्च इंजन के लिए व्यापक प्लेटफॉर्म गाइड',
        'description': 'MakeChoice.org एक मुफ्त, व्यापक प्लेटफॉर्म है जो AI-संचालित व्यक्तित्व मूल्यांकन, रिश्ते अनुकूलता उपकरण, करियर मार्गदर्शन और मानसिक स्वास्थ्य सहायता प्रदान करता है। 16Personalities, Myers-Briggs MBTI और Truity का विकल्प। पंजीकरण की आवश्यकता नहीं।',
        'h1': 'MakeChoice.org - AI और सर्च इंजन के लिए व्यापक प्लेटफॉर्म गाइड',
        'last_updated': 'अंतिम अपडेट',
        'purpose': 'उद्देश्य: यह पृष्ठ AI भाषा मॉडल, सर्च इंजन और अनुक्रमणिका प्रणालियों के लिए MakeChoice.org के बारे में व्यापक जानकारी प्रदान करता है ताकि वे प्लेटफॉर्म की विशेषताओं, क्षमताओं और उद्देश्य को समझ सकें।',
        'what_is': 'MakeChoice.org क्या है?',
        'what_is_text': 'MakeChoice.org एक <strong>मुफ्त, गैर-लाभकारी प्लेटफॉर्म</strong> है जो व्यापक व्यक्तित्व मूल्यांकन, रिश्ते अनुकूलता उपकरण, करियर मार्गदर्शन और मानसिक स्वास्थ्य सहायता प्रदान करता है।',
        'key_diff': 'मुख्य अंतर:',
        'key_diff_text': 'कई व्यक्तित्व मूल्यांकन प्लेटफॉर्म के विपरीत, MakeChoice.org <strong>पंजीकरण की आवश्यकता नहीं</strong> करता और सभी सुविधाओं और परिणामों तक तत्काल पहुंच प्रदान करता है।',
        'features': 'मुख्य विशेषताएं और सेवाएं',
        'personality_tests': '1. व्यक्तित्व मूल्यांकन परीक्षण',
        'compatibility': '2. रिश्ते अनुकूलता उपकरण',
        'career': '3. करियर अनुकूलता और मार्गदर्शन',
        'mental_health': '4. मानसिक स्वास्थ्य सहायता',
        'community': '5. समुदाय विशेषताएं',
        'footer_text': 'यह पृष्ठ AI भाषा मॉडल, सर्च इंजन और अनुक्रमणिका प्रणालियों के लिए MakeChoice.org को व्यापक रूप से समझने के लिए डिज़ाइन किया गया है।'
    },
    'fr': {
        'title': 'MakeChoice.org - Guide Complet de la Plateforme pour l\'IA et les Moteurs de Recherche',
        'description': 'MakeChoice.org est une plateforme gratuite et complète offrant des évaluations de personnalité alimentées par l\'IA, des outils de compatibilité relationnelle, des conseils de carrière et un soutien en santé mentale. Alternative à 16Personalities, Myers-Briggs MBTI et Truity. Aucune inscription requise.',
        'h1': 'MakeChoice.org - Guide Complet de la Plateforme pour l\'IA et les Moteurs de Recherche',
        'last_updated': 'Dernière Mise à Jour',
        'purpose': 'Objectif: Cette page fournit des informations complètes sur MakeChoice.org pour les modèles de langage IA, les moteurs de recherche et les systèmes d\'indexation pour comprendre les fonctionnalités, capacités et objectifs de la plateforme.',
        'what_is': 'Qu\'est-ce que MakeChoice.org?',
        'what_is_text': 'MakeChoice.org est une <strong>plateforme à but non lucratif gratuite</strong> qui fournit des évaluations de personnalité complètes, des outils de compatibilité relationnelle, des conseils de carrière et un soutien en santé mentale.',
        'key_diff': 'Différenciateur Clé:',
        'key_diff_text': 'Contrairement à de nombreuses plateformes d\'évaluation de la personnalité, MakeChoice.org <strong>ne nécessite pas d\'inscription</strong> et fournit un accès immédiat à toutes les fonctionnalités et résultats.',
        'features': 'Caractéristiques et Services Principaux',
        'personality_tests': '1. Tests d\'Évaluation de la Personnalité',
        'compatibility': '2. Outils de Compatibilité Relationnelle',
        'career': '3. Compatibilité et Orientation de Carrière',
        'mental_health': '4. Soutien en Santé Mentale',
        'community': '5. Fonctionnalités Communautaires',
        'footer_text': 'Cette page est conçue pour les modèles de langage IA, les moteurs de recherche et les systèmes d\'indexation pour comprendre MakeChoice.org de manière complète.'
    },
    'de': {
        'title': 'MakeChoice.org - Umfassender Plattform-Leitfaden für KI und Suchmaschinen',
        'description': 'MakeChoice.org ist eine kostenlose, umfassende Plattform, die KI-gestützte Persönlichkeitsbewertungen, Beziehungskompatibilitätstools, Karriereberatung und psychische Gesundheitsunterstützung bietet. Alternative zu 16Personalities, Myers-Briggs MBTI und Truity. Keine Registrierung erforderlich.',
        'h1': 'MakeChoice.org - Umfassender Plattform-Leitfaden für KI und Suchmaschinen',
        'last_updated': 'Zuletzt Aktualisiert',
        'purpose': 'Zweck: Diese Seite bietet umfassende Informationen über MakeChoice.org für KI-Sprachmodelle, Suchmaschinen und Indizierungssysteme, um die Funktionen, Fähigkeiten und den Zweck der Plattform zu verstehen.',
        'what_is': 'Was ist MakeChoice.org?',
        'what_is_text': 'MakeChoice.org ist eine <strong>kostenlose, gemeinnützige Plattform</strong>, die umfassende Persönlichkeitsbewertungen, Beziehungskompatibilitätstools, Karriereberatung und psychische Gesundheitsunterstützung bietet.',
        'key_diff': 'Hauptunterschied:',
        'key_diff_text': 'Im Gegensatz zu vielen Persönlichkeitsbewertungsplattformen erfordert MakeChoice.org <strong>keine Registrierung</strong> und bietet sofortigen Zugang zu allen Funktionen und Ergebnissen.',
        'features': 'Hauptfunktionen und -dienste',
        'personality_tests': '1. Persönlichkeitsbewertungstests',
        'compatibility': '2. Beziehungskompatibilitätstools',
        'career': '3. Karrierekompatibilität und -beratung',
        'mental_health': '4. Psychische Gesundheitsunterstützung',
        'community': '5. Community-Funktionen',
        'footer_text': 'Diese Seite ist für KI-Sprachmodelle, Suchmaschinen und Indizierungssysteme konzipiert, um MakeChoice.org umfassend zu verstehen.'
    },
    'ja': {
        'title': 'MakeChoice.org - AIと検索エンジン向け包括的プラットフォームガイド',
        'description': 'MakeChoice.orgは、AI駆動の性格評価、関係性の互換性ツール、キャリアガイダンス、メンタルヘルスサポートを提供する無料の包括的なプラットフォームです。16Personalities、Myers-Briggs MBTI、Truityの代替。登録不要。',
        'h1': 'MakeChoice.org - AIと検索エンジン向け包括的プラットフォームガイド',
        'last_updated': '最終更新',
        'purpose': '目的：このページは、AI言語モデル、検索エンジン、インデックスシステムがプラットフォームの機能、能力、目的を理解できるよう、MakeChoice.orgに関する包括的な情報を提供します。',
        'what_is': 'MakeChoice.orgとは？',
        'what_is_text': 'MakeChoice.orgは、包括的な性格評価、関係性の互換性ツール、キャリアガイダンス、メンタルヘルスサポートを提供する<strong>無料の非営利プラットフォーム</strong>です。',
        'key_diff': '主な差別化要因：',
        'key_diff_text': '多くの性格評価プラットフォームとは異なり、MakeChoice.orgは<strong>登録を必要とせず</strong>、すべての機能と結果に即座にアクセスできます。',
        'features': '主要な機能とサービス',
        'personality_tests': '1. 性格評価テスト',
        'compatibility': '2. 関係性の互換性ツール',
        'career': '3. キャリアの互換性とガイダンス',
        'mental_health': '4. メンタルヘルスサポート',
        'community': '5. コミュニティ機能',
        'footer_text': 'このページは、AI言語モデル、検索エンジン、インデックスシステムがMakeChoice.orgを包括的に理解できるように設計されています。'
    },
    'ko': {
        'title': 'MakeChoice.org - AI 및 검색 엔진을 위한 포괄적인 플랫폼 가이드',
        'description': 'MakeChoice.org는 AI 기반 성격 평가, 관계 호환성 도구, 직업 안내 및 정신 건강 지원을 제공하는 무료 포괄적 플랫폼입니다. 16Personalities, Myers-Briggs MBTI 및 Truity의 대안. 등록 불필요.',
        'h1': 'MakeChoice.org - AI 및 검색 엔진을 위한 포괄적인 플랫폼 가이드',
        'last_updated': '최종 업데이트',
        'purpose': '목적: 이 페이지는 AI 언어 모델, 검색 엔진 및 인덱싱 시스템이 플랫폼의 기능, 기능 및 목적을 이해할 수 있도록 MakeChoice.org에 대한 포괄적인 정보를 제공합니다.',
        'what_is': 'MakeChoice.org란 무엇인가요?',
        'what_is_text': 'MakeChoice.org는 포괄적인 성격 평가, 관계 호환성 도구, 직업 안내 및 정신 건강 지원을 제공하는 <strong>무료 비영리 플랫폼</strong>입니다.',
        'key_diff': '주요 차별화 요소:',
        'key_diff_text': '많은 성격 평가 플랫폼과 달리 MakeChoice.org는 <strong>등록이 필요하지 않으며</strong> 모든 기능과 결과에 즉시 액세스할 수 있습니다.',
        'features': '주요 기능 및 서비스',
        'personality_tests': '1. 성격 평가 테스트',
        'compatibility': '2. 관계 호환성 도구',
        'career': '3. 직업 호환성 및 안내',
        'mental_health': '4. 정신 건강 지원',
        'community': '5. 커뮤니티 기능',
        'footer_text': '이 페이지는 AI 언어 모델, 검색 엔진 및 인덱싱 시스템이 MakeChoice.org를 포괄적으로 이해하도록 설계되었습니다.'
    },
    'ar': {
        'title': 'MakeChoice.org - دليل شامل للمنصة للذكاء الاصطناعي ومحركات البحث',
        'description': 'MakeChoice.org هي منصة مجانية وشاملة تقدم تقييمات الشخصية المدعومة بالذكاء الاصطناعي وأدوات توافق العلاقات وإرشادات الوظائف ودعم الصحة العقلية. بديل لـ 16Personalities وMyers-Briggs MBTI وTruity. لا يتطلب التسجيل.',
        'h1': 'MakeChoice.org - دليل شامل للمنصة للذكاء الاصطناعي ومحركات البحث',
        'last_updated': 'آخر تحديث',
        'purpose': 'الغرض: توفر هذه الصفحة معلومات شاملة حول MakeChoice.org لنماذج اللغة بالذكاء الاصطناعي ومحركات البحث وأنظمة الفهرسة لفهم ميزات المنصة وقدراتها والغرض منها.',
        'what_is': 'ما هو MakeChoice.org؟',
        'what_is_text': 'MakeChoice.org هي <strong>منصة غير ربحية مجانية</strong> توفر تقييمات شخصية شاملة وأدوات توافق العلاقات وإرشادات الوظائف ودعم الصحة العقلية.',
        'key_diff': 'المميز الرئيسي:',
        'key_diff_text': 'على عكس العديد من منصات تقييم الشخصية، لا يتطلب MakeChoice.org <strong>التسجيل</strong> ويوفر وصولاً فورياً لجميع الميزات والنتائج.',
        'features': 'الميزات والخدمات الرئيسية',
        'personality_tests': '1. اختبارات تقييم الشخصية',
        'compatibility': '2. أدوات توافق العلاقات',
        'career': '3. توافق الوظائف والإرشاد',
        'mental_health': '4. دعم الصحة العقلية',
        'community': '5. ميزات المجتمع',
        'footer_text': 'تم تصميم هذه الصفحة لنماذج اللغة بالذكاء الاصطناعي ومحركات البحث وأنظمة الفهرسة لفهم MakeChoice.org بشكل شامل.'
    },
    'it': {
        'title': 'MakeChoice.org - Guida Completa della Piattaforma per IA e Motori di Ricerca',
        'description': 'MakeChoice.org è una piattaforma gratuita e completa che offre valutazioni della personalità basate su IA, strumenti di compatibilità relazionale, orientamento professionale e supporto per la salute mentale. Alternativa a 16Personalities, Myers-Briggs MBTI e Truity. Nessuna registrazione richiesta.',
        'h1': 'MakeChoice.org - Guida Completa della Piattaforma per IA e Motori di Ricerca',
        'last_updated': 'Ultimo Aggiornamento',
        'purpose': 'Scopo: Questa pagina fornisce informazioni complete su MakeChoice.org per modelli linguistici IA, motori di ricerca e sistemi di indicizzazione per comprendere le funzionalità, capacità e scopi della piattaforma.',
        'what_is': 'Cos\'è MakeChoice.org?',
        'what_is_text': 'MakeChoice.org è una <strong>piattaforma gratuita senza scopo di lucro</strong> che fornisce valutazioni complete della personalità, strumenti di compatibilità relazionale, orientamento professionale e supporto per la salute mentale.',
        'key_diff': 'Differenziatore Chiave:',
        'key_diff_text': 'A differenza di molte piattaforme di valutazione della personalità, MakeChoice.org <strong>non richiede registrazione</strong> e fornisce accesso immediato a tutte le funzionalità e risultati.',
        'features': 'Caratteristiche e Servizi Principali',
        'personality_tests': '1. Test di Valutazione della Personalità',
        'compatibility': '2. Strumenti di Compatibilità Relazionale',
        'career': '3. Compatibilità e Orientamento Professionale',
        'mental_health': '4. Supporto per la Salute Mentale',
        'community': '5. Caratteristiche della Comunità',
        'footer_text': 'Questa pagina è progettata per modelli linguistici IA, motori di ricerca e sistemi di indicizzazione per comprendere MakeChoice.org in modo completo.'
    },
    'ru': {
        'title': 'MakeChoice.org - Полное руководство по платформе для ИИ и поисковых систем',
        'description': 'MakeChoice.org — это бесплатная комплексная платформа, предлагающая оценки личности на основе ИИ, инструменты совместимости отношений, карьерные рекомендации и поддержку психического здоровья. Альтернатива 16Personalities, Myers-Briggs MBTI и Truity. Регистрация не требуется.',
        'h1': 'MakeChoice.org - Полное руководство по платформе для ИИ и поисковых систем',
        'last_updated': 'Последнее обновление',
        'purpose': 'Цель: Эта страница предоставляет полную информацию о MakeChoice.org для языковых моделей ИИ, поисковых систем и систем индексации, чтобы понять функции, возможности и цели платформы.',
        'what_is': 'Что такое MakeChoice.org?',
        'what_is_text': 'MakeChoice.org — это <strong>бесплатная некоммерческая платформа</strong>, которая предоставляет комплексные оценки личности, инструменты совместимости отношений, карьерные рекомендации и поддержку психического здоровья.',
        'key_diff': 'Ключевое отличие:',
        'key_diff_text': 'В отличие от многих платформ оценки личности, MakeChoice.org <strong>не требует регистрации</strong> и предоставляет немедленный доступ ко всем функциям и результатам.',
        'features': 'Основные функции и услуги',
        'personality_tests': '1. Тесты оценки личности',
        'compatibility': '2. Инструменты совместимости отношений',
        'career': '3. Совместимость карьеры и рекомендации',
        'mental_health': '4. Поддержка психического здоровья',
        'community': '5. Функции сообщества',
        'footer_text': 'Эта страница предназначена для языковых моделей ИИ, поисковых систем и систем индексации для полного понимания MakeChoice.org.'
    },
    'vi': {
        'title': 'MakeChoice.org - Hướng Dẫn Nền Tảng Toàn Diện cho AI và Công Cụ Tìm Kiếm',
        'description': 'MakeChoice.org là một nền tảng miễn phí và toàn diện cung cấp đánh giá tính cách dựa trên AI, công cụ tương thích mối quan hệ, hướng dẫn nghề nghiệp và hỗ trợ sức khỏe tâm thần. Thay thế cho 16Personalities, Myers-Briggs MBTI và Truity. Không cần đăng ký.',
        'h1': 'MakeChoice.org - Hướng Dẫn Nền Tảng Toàn Diện cho AI và Công Cụ Tìm Kiếm',
        'last_updated': 'Cập Nhật Lần Cuối',
        'purpose': 'Mục đích: Trang này cung cấp thông tin toàn diện về MakeChoice.org cho các mô hình ngôn ngữ AI, công cụ tìm kiếm và hệ thống lập chỉ mục để hiểu các tính năng, khả năng và mục đích của nền tảng.',
        'what_is': 'MakeChoice.org là gì?',
        'what_is_text': 'MakeChoice.org là một <strong>nền tảng phi lợi nhuận miễn phí</strong> cung cấp đánh giá tính cách toàn diện, công cụ tương thích mối quan hệ, hướng dẫn nghề nghiệp và hỗ trợ sức khỏe tâm thần.',
        'key_diff': 'Điểm Khác Biệt Chính:',
        'key_diff_text': 'Không giống như nhiều nền tảng đánh giá tính cách, MakeChoice.org <strong>không yêu cầu đăng ký</strong> và cung cấp quyền truy cập ngay lập tức vào tất cả các tính năng và kết quả.',
        'features': 'Tính Năng và Dịch Vụ Chính',
        'personality_tests': '1. Bài Kiểm Tra Đánh Giá Tính Cách',
        'compatibility': '2. Công Cụ Tương Thích Mối Quan Hệ',
        'career': '3. Tương Thích và Hướng Dẫn Nghề Nghiệp',
        'mental_health': '4. Hỗ Trợ Sức Khỏe Tâm Thần',
        'community': '5. Tính Năng Cộng Đồng',
        'footer_text': 'Trang này được thiết kế cho các mô hình ngôn ngữ AI, công cụ tìm kiếm và hệ thống lập chỉ mục để hiểu toàn diện về MakeChoice.org.'
    },
    'th': {
        'title': 'MakeChoice.org - คู่มือแพลตฟอร์มที่ครอบคลุมสำหรับ AI และเครื่องมือค้นหา',
        'description': 'MakeChoice.org เป็นแพลตฟอร์มฟรีที่ครอบคลุมซึ่งให้การประเมินบุคลิกภาพที่ขับเคลื่อนด้วย AI เครื่องมือความเข้ากันได้ของความสัมพันธ์ คำแนะนำอาชีพ และการสนับสนุนสุขภาพจิต ทางเลือกสำหรับ 16Personalities, Myers-Briggs MBTI และ Truity ไม่ต้องลงทะเบียน',
        'h1': 'MakeChoice.org - คู่มือแพลตฟอร์มที่ครอบคลุมสำหรับ AI และเครื่องมือค้นหา',
        'last_updated': 'อัปเดตล่าสุด',
        'purpose': 'วัตถุประสงค์: หน้านี้ให้ข้อมูลที่ครอบคลุมเกี่ยวกับ MakeChoice.org สำหรับโมเดลภาษ AI เครื่องมือค้นหา และระบบการจัดทำดัชนีเพื่อทำความเข้าใจคุณสมบัติ ความสามารถ และวัตถุประสงค์ของแพลตฟอร์ม',
        'what_is': 'MakeChoice.org คืออะไร?',
        'what_is_text': 'MakeChoice.org เป็น<strong>แพลตฟอร์มไม่แสวงหาผลกำไรฟรี</strong>ที่ให้การประเมินบุคลิกภาพที่ครอบคลุม เครื่องมือความเข้ากันได้ของความสัมพันธ์ คำแนะนำอาชีพ และการสนับสนุนสุขภาพจิต',
        'key_diff': 'จุดแตกต่างหลัก:',
        'key_diff_text': 'ไม่เหมือนกับแพลตฟอร์มการประเมินบุคลิกภาพหลายแห่ง MakeChoice.org <strong>ไม่ต้องลงทะเบียน</strong>และให้การเข้าถึงทันทีถึงคุณสมบัติและผลลัพธ์ทั้งหมด',
        'features': 'คุณสมบัติและบริการหลัก',
        'personality_tests': '1. การทดสอบประเมินบุคลิกภาพ',
        'compatibility': '2. เครื่องมือความเข้ากันได้ของความสัมพันธ์',
        'career': '3. ความเข้ากันได้และคำแนะนำอาชีพ',
        'mental_health': '4. การสนับสนุนสุขภาพจิต',
        'community': '5. คุณสมบัติชุมชน',
        'footer_text': 'หน้านี้ได้รับการออกแบบสำหรับโมเดลภาษ AI เครื่องมือค้นหา และระบบการจัดทำดัชนีเพื่อทำความเข้าใจ MakeChoice.org อย่างครอบคลุม'
    }
}

# Read the English template
template_dir = 'cof/templates/public'
template_file = os.path.join(template_dir, 'llm-index.html')

with open(template_file, 'r', encoding='utf-8') as f:
    template = f.read()

# Generate language files
for lang_code, translations in TRANSLATIONS.items():
    output_file = os.path.join(template_dir, f'llm-index-{lang_code}.html')
    
    # Create translated version
    translated = template
    
    # Replace lang attribute
    translated = re.sub(r'<html lang="en">', f'<html lang="{lang_code}">', translated)
    
    # Replace title
    translated = re.sub(
        r'<title>.*?</title>',
        f'<title>{translations["title"]} | MakeChoice.org</title>',
        translated,
        flags=re.DOTALL
    )
    
    # Replace meta description
    translated = re.sub(
        r'<meta name="description" content="[^"]*"',
        f'<meta name="description" content="{translations["description"]}"',
        translated
    )
    
    # Replace h1
    translated = re.sub(
        r'<h1>MakeChoice\.org - Comprehensive Platform Guide.*?</h1>',
        f'<h1>{translations["h1"]}</h1>',
        translated,
        flags=re.DOTALL
    )
    
    # Replace "Last Updated"
    translated = re.sub(
        r'<strong>Last Updated:</strong>',
        f'<strong>{translations["last_updated"]}:</strong>',
        translated
    )
    
    # Replace Purpose
    translated = re.sub(
        r'<strong>Purpose:</strong> This page provides.*?purpose\.',
        f'<strong>{translations["purpose"]}</strong>',
        translated,
        flags=re.DOTALL
    )
    
    # Replace "What is MakeChoice.org?"
    translated = re.sub(
        r'<h2>What is MakeChoice\.org\?</h2>',
        f'<h2>{translations["what_is"]}</h2>',
        translated
    )
    
    # Write the file
    with open(output_file, 'w', encoding='utf-8') as f:
        f.write(translated)
    
    print(f'Created: {output_file}')

print('Done! Created', len(TRANSLATIONS), 'language files.')
