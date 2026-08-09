#!/usr/bin/env python3
"""
Dynamic Ad Message Generator for MakeChoice.org
Creates diverse ad messages based on site content and features
"""

import random
from datetime import datetime

# Site content and features
SITE_FEATURES = {
    "personality_test": [
        "Free personality test",
        "Advanced personality assessment",
        "Accurate personality quiz",
        "World's most accurate personality test",
        "16 personality types analysis"
    ],
    "career": [
        "Career guidance",
        "Career compatibility tool",
        "Find your perfect career path",
        "Career planning assistance",
        "Job matching based on personality"
    ],
    "relationships": [
        "Relationship compatibility",
        "Family compatibility tool",
        "Better communication in relationships",
        "Understand your partner better",
        "Build stronger relationships"
    ],
    "mental_health": [
        "Mental health support",
        "Choice Rx - 152 issues, 500+ solutions",
        "Depression and anxiety support",
        "Stress management tools",
        "Emotional wellness resources"
    ],
    "privacy": [
        "100% private - no tracking",
        "No Google or Facebook tracking",
        "Anonymous and confidential",
        "Your data stays private",
        "No registration required"
    ],
    "free": [
        "100% free forever",
        "Completely free - no hidden costs",
        "Free for everyone",
        "No payment required",
        "Free access to all features"
    ],
    "impact": [
        "15,000+ youth helped monthly",
        "1.2M+ people improved their lives",
        "Preventing crises before they happen",
        "Saving lives through early intervention",
        "Empowering thousands daily"
    ],
    "mission": [
        "Make better choices",
        "My Choice = My Future",
        "Empower yourself",
        "Build a better future",
        "Transform your life"
    ]
}

# Ad angles/templates
AD_TEMPLATES = [
    {
        "type": "problem_solution",
        "templates": [
            "Struggling with {problem}? {solution} - {benefit}. {cta}",
            "Tired of {problem}? Discover {solution}. {benefit}. {cta}",
            "{problem}? We have the answer. {solution} - {benefit}. {cta}"
        ],
        "problems": [
            "career confusion",
            "relationship issues",
            "mental health challenges",
            "not knowing yourself",
            "making wrong choices",
            "feeling lost",
            "anxiety and stress"
        ]
    },
    {
        "type": "benefit_focused",
        "templates": [
            "{benefit} with {feature}. {additional_benefit}. {cta}",
            "Get {benefit} through {feature}. {additional_benefit}. {cta}",
            "{benefit} is just one click away. {feature} - {additional_benefit}. {cta}"
        ]
    },
    {
        "type": "statistics_driven",
        "templates": [
            "{stat} use our {feature} to {benefit}. Join them! {cta}",
            "{stat} - that's how many people we've helped. {feature} - {benefit}. {cta}",
            "Join {stat} who found {benefit} through {feature}. {cta}"
        ]
    },
    {
        "type": "emotional_appeal",
        "templates": [
            "Your future depends on the choices you make. {feature} helps you make the right ones. {cta}",
            "Don't let {problem} hold you back. {solution} - {benefit}. {cta}",
            "You deserve {benefit}. {feature} makes it possible. {cta}"
        ]
    },
    {
        "type": "comparison",
        "templates": [
            "Unlike {competitor}, we offer {feature} - {benefit}. {cta}",
            "Better than {competitor}: {feature} - {benefit}. {cta}",
            "Why choose us? {feature} - {benefit}. {cta}"
        ],
        "competitors": [
            "16Personalities",
            "Myers-Briggs MBTI",
            "Truity",
            "other personality tests",
            "paid assessments"
        ]
    },
    {
        "type": "urgency",
        "templates": [
            "Start your journey today. {feature} - {benefit}. {cta}",
            "Don't wait - {feature} now and {benefit}. {cta}",
            "Transform your life today. {feature} - {benefit}. {cta}"
        ]
    }
]

# Call-to-action variations
CTAS = [
    "👉 Start free at www.makechoice.org",
    "👉 Get started: www.makechoice.org",
    "👉 Try it free: www.makechoice.org",
    "👉 Begin your journey: www.makechoice.org",
    "👉 Discover yourself: www.makechoice.org",
    "👉 Take the test: www.makechoice.org",
    "👉 Join thousands: www.makechoice.org",
    "👉 Start now: www.makechoice.org"
]

# Hashtag pools
HASHTAGS = {
    "general": ["#MakeChoice", "#PersonalityTest", "#FreeTest", "#SelfDiscovery", "#MentalHealth"],
    "career": ["#CareerGuidance", "#CareerPlanning", "#JobSearch", "#CareerAdvice"],
    "relationships": ["#RelationshipAdvice", "#Compatibility", "#Love", "#Relationships"],
    "mental_health": ["#MentalHealth", "#AnxietySupport", "#DepressionHelp", "#Wellness"],
    "privacy": ["#Privacy", "#NoTracking", "#Anonymous", "#DataPrivacy"],
    "youth": ["#YouthEmpowerment", "#TeenSupport", "#YoungAdults", "#StudentLife"]
}

def get_random_feature(category=None):
    """Get a random feature from a category or all categories"""
    if category and category in SITE_FEATURES:
        return random.choice(SITE_FEATURES[category])
    all_features = []
    for features in SITE_FEATURES.values():
        all_features.extend(features)
    return random.choice(all_features)

def get_random_benefit():
    """Get a random benefit statement"""
    benefits = [
        "discover your true self",
        "make better decisions",
        "improve your relationships",
        "find your perfect career",
        "reduce stress and anxiety",
        "build confidence",
        "understand yourself better",
        "transform your life",
        "achieve your goals",
        "live a happier life",
        "build stronger connections",
        "navigate life's challenges",
        "prevent problems before they start",
        "make informed choices"
    ]
    return random.choice(benefits)

def get_hashtags(category=None, count=5):
    """Get relevant hashtags"""
    selected = []
    if category and category in HASHTAGS:
        selected.extend(HASHTAGS[category])
    selected.extend(HASHTAGS["general"])
    random.shuffle(selected)
    return " ".join(selected[:count])

def generate_ad_message(template_type=None, category=None):
    """Generate a dynamic ad message"""
    if template_type:
        template_group = next((t for t in AD_TEMPLATES if t["type"] == template_type), None)
    else:
        template_group = random.choice(AD_TEMPLATES)
    
    if not template_group:
        template_group = AD_TEMPLATES[0]
    
    template = random.choice(template_group["templates"])
    feature = get_random_feature(category)
    benefit = get_random_benefit()
    cta = random.choice(CTAS)
    
    # Fill in the template
    message = template.format(
        feature=feature,
        benefit=benefit,
        additional_benefit=get_random_benefit(),
        solution=feature,
        problem=random.choice(template_group.get("problems", ["challenges"])),
        stat=random.choice(["15,000+ monthly", "1.2M+ people", "Thousands", "Over 1 million"]),
        competitor=random.choice(template_group.get("competitors", ["others"])),
        cta=cta
    )
    
    # Add hashtags
    hashtags = get_hashtags(category)
    message += f"\n\n{hashtags}"
    
    return {
        "message": message,
        "type": template_group["type"],
        "category": category or "general",
        "feature": feature,
        "benefit": benefit,
        "hashtags": hashtags,
        "cta": cta
    }

def generate_multiple_ads(count=10, template_type=None, category=None):
    """Generate multiple ad variations"""
    ads = []
    for i in range(count):
        ad = generate_ad_message(template_type, category)
        ad["id"] = i + 1
        ads.append(ad)
    return ads

def generate_platform_specific_ads():
    """Generate platform-specific ad messages"""
    platforms = {
        "twitter": {
            "max_length": 280,
            "count": 5
        },
        "facebook": {
            "max_length": 500,
            "count": 5
        },
        "linkedin": {
            "max_length": 3000,
            "count": 5
        },
        "instagram": {
            "max_length": 2200,
            "count": 5
        }
    }
    
    results = {}
    for platform, config in platforms.items():
        ads = []
        for _ in range(config["count"]):
            ad = generate_ad_message()
            # Truncate if needed
            if len(ad["message"]) > config["max_length"]:
                # Keep CTA and hashtags, truncate main message
                main_msg = ad["message"].split("\n\n")[0]
                hashtags = ad["hashtags"]
                cta = ad["cta"]
                max_main = config["max_length"] - len(hashtags) - len(cta) - 10
                if len(main_msg) > max_main:
                    main_msg = main_msg[:max_main-3] + "..."
                ad["message"] = f"{main_msg}\n\n{cta}\n\n{hashtags}"
            ads.append(ad)
        results[platform] = ads
    
    return results

if __name__ == "__main__":
    print("=" * 80)
    print("DYNAMIC AD MESSAGE GENERATOR - MakeChoice.org")
    print("=" * 80)
    print()
    
    # Generate general ads
    print("📢 GENERAL AD MESSAGES (10 variations):")
    print("-" * 80)
    general_ads = generate_multiple_ads(10)
    for i, ad in enumerate(general_ads, 1):
        print(f"\n[{i}] Type: {ad['type'].upper()} | Category: {ad['category']}")
        print(f"Feature: {ad['feature']}")
        print(f"Benefit: {ad['benefit']}")
        print(f"\n{ad['message']}")
        print()
    
    # Generate category-specific ads
    print("\n" + "=" * 80)
    print("📢 CATEGORY-SPECIFIC ADS:")
    print("=" * 80)
    
    categories = ["career", "relationships", "mental_health", "privacy"]
    for category in categories:
        print(f"\n--- {category.upper().replace('_', ' ')} ADS ---")
        ads = generate_multiple_ads(3, category=category)
        for i, ad in enumerate(ads, 1):
            print(f"\n[{i}] {ad['message']}")
    
    # Generate platform-specific ads
    print("\n" + "=" * 80)
    print("📢 PLATFORM-SPECIFIC ADS:")
    print("=" * 80)
    
    platform_ads = generate_platform_specific_ads()
    for platform, ads in platform_ads.items():
        print(f"\n--- {platform.upper()} ADS ---")
        for i, ad in enumerate(ads, 1):
            print(f"\n[{i}] ({len(ad['message'])} chars)")
            print(ad['message'])
    
    # Save to file
    output_file = f"/var/www/cof/generated_ads_{datetime.now().strftime('%Y%m%d_%H%M%S')}.txt"
    with open(output_file, 'w') as f:
        f.write("DYNAMIC AD MESSAGES GENERATED FOR MakeChoice.org\n")
        f.write("=" * 80 + "\n\n")
        f.write(f"Generated: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n\n")
        
        f.write("GENERAL ADS:\n")
        f.write("-" * 80 + "\n")
        for ad in general_ads:
            f.write(f"\n[{ad['id']}] Type: {ad['type']} | Category: {ad['category']}\n")
            f.write(f"Feature: {ad['feature']}\n")
            f.write(f"Benefit: {ad['benefit']}\n")
            f.write(f"\n{ad['message']}\n")
            f.write("\n" + "-" * 80 + "\n")
        
        f.write("\n\nPLATFORM-SPECIFIC ADS:\n")
        f.write("=" * 80 + "\n")
        for platform, ads in platform_ads.items():
            f.write(f"\n--- {platform.upper()} ---\n")
            for i, ad in enumerate(ads, 1):
                f.write(f"\n[{i}] ({len(ad['message'])} chars)\n")
                f.write(f"{ad['message']}\n")
                f.write("\n" + "-" * 40 + "\n")
    
    print(f"\n✅ Generated ads saved to: {output_file}")
    print(f"📊 Total ads generated: {len(general_ads) + sum(len(ads) for ads in platform_ads.values())}")
