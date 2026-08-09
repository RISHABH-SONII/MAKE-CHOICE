"""
Utility to generate personalized career commentary using DeepSeek API
Provides human-readable explanations for why careers match users' personalities
Includes caching to reduce API costs
"""

import requests
import logging
import os
import hashlib

# DeepSeek API Configuration
DEEPSEEK_API_KEY = os.environ.get('DEEPSEEK_API_KEY', 'sk-cdcae533d85f46bc8a93e7b429eae28d')
DEEPSEEK_API_URL = "https://api.deepseek.com/v1/chat/completions"


def generate_career_commentary(personality_code, career_name, rank, total_careers):
    """
    Generate personalized commentary explaining why a career is a good fit.
    Uses caching to reduce API costs - checks cache first before making API call.
    
    Args:
        personality_code: The personality type code (e.g., 'ENFP', 'INTJ')
        career_name: Name of the career
        rank: Rank of this career (1 = best match, 2 = second best, etc.)
        total_careers: Total number of career recommendations
    
    Returns:
        str: Human-readable commentary explaining the career match
    """
    # Check cache first
    try:
        from cof.models.model import career_commentary_cache, db
        cached = db.session.query(career_commentary_cache).filter_by(
            personality_code=personality_code.upper(),
            career_name=career_name,
            rank=rank
        ).first()
        
        if cached:
            logging.info(f"Cache hit for {personality_code} - {career_name} (rank {rank})")
            return cached.commentary
    except Exception as e:
        logging.warning(f"Cache lookup failed: {e}")
        # Continue to API call if cache fails
    
    try:
        # Determine rank category for context
        if rank == 1:
            rank_context = "This is your #1 top career match - an exceptional fit for your personality"
        elif rank <= 3:
            rank_context = f"This is ranked #{rank} - one of your top career choices, a very strong match"
        elif rank <= total_careers // 2:
            rank_context = f"Ranked #{rank} - a solid career option that aligns well with your personality"
        else:
            rank_context = f"Ranked #{rank} - a good career option worth exploring based on your personality traits"
        
        system_prompt = """You are a warm, helpful career counselor helping someone understand why specific careers match their personality.
Write in a friendly, conversational tone that feels like advice from a trusted mentor.

Your goal: Help them understand WHY this career fits and what makes it a good match.

Guidelines:
- Write 2-3 sentences (50-80 words)
- Be specific about traits that align with this career (e.g. detail-oriented, creative, people-focused) but NEVER mention personality type codes like ISTJ, ENFP, INTJ, etc.
- Use natural, conversational language
- Avoid generic statements - be concrete
- Sound encouraging and supportive
- Don't use bullet points or numbered lists
- Write like you're explaining to a friend over coffee
- CRITICAL: Do not include or reference any 4-letter personality codes (MBTI, etc.) in your response."""
        
        user_prompt = f"""Context: We use personality type {personality_code} internally to match careers, but you must NOT mention it.
Career: {career_name}
Rank: {rank_context} (out of {total_careers} total recommendations)

Write a brief, warm explanation of why this career is a good match. Focus on traits and how they connect to success in this field. Keep it encouraging and practical. Do not mention any personality type codes."""
        
        headers = {
            "Content-Type": "application/json",
            "Authorization": f"Bearer {DEEPSEEK_API_KEY}"
        }
        
        payload = {
            "model": "deepseek-chat",
            "messages": [
                {"role": "system", "content": system_prompt},
                {"role": "user", "content": user_prompt}
            ],
            "temperature": 0.7,
            "max_tokens": 200
        }
        
        response = requests.post(DEEPSEEK_API_URL, headers=headers, json=payload, timeout=10)
        response.raise_for_status()
        result = response.json()
        
        commentary = result['choices'][0]['message']['content'].strip()
        
        # Cache the result for future use
        try:
            from cof.models.model import career_commentary_cache, db
            cache_entry = career_commentary_cache(
                personality_code=personality_code.upper(),
                career_name=career_name,
                rank=rank,
                commentary=commentary
            )
            db.session.merge(cache_entry)  # Use merge to handle duplicates
            db.session.commit()
            logging.info(f"Cached commentary for {personality_code} - {career_name} (rank {rank})")
        except Exception as e:
            logging.warning(f"Failed to cache commentary: {e}")
            db.session.rollback()
            # Don't fail if caching fails, just return the commentary
        
        return commentary
        
    except Exception as e:
        logging.error(f"Error generating career commentary for {career_name}: {e}")
        # Fallback to a simple template-based commentary
        return generate_fallback_commentary(personality_code, career_name, rank, total_careers)


def generate_fallback_commentary(personality_code, career_name, rank, total_careers):
    """
    Generate a simple fallback commentary if API call fails.
    Does not mention personality type code.
    """
    if rank == 1:
        return f"As your top-ranked career match, {career_name} aligns exceptionally well with your natural strengths. This field typically values the qualities you bring to the table, making it an ideal path to explore."
    elif rank <= 3:
        return f"Ranked #{rank} among your recommendations, {career_name} represents a strong career match. Your natural abilities and preferences align well with what this profession typically requires."
    else:
        return f"{career_name} is ranked #{rank} in your career recommendations. While not your top match, it's still a viable option that could leverage your strengths."


def generate_career_summary(personality_code, careers_list):
    """
    Generate an overall summary explaining the career recommendations.
    Uses caching to reduce API costs - checks cache first before making API call.
    
    Args:
        personality_code: The personality type code
        careers_list: List of career names in rank order
    
    Returns:
        str: Summary commentary about the career recommendations
    """
    # Create hash of careers list for cache key
    careers_str = ','.join(sorted(careers_list))  # Sort for consistency
    careers_hash = hashlib.md5(careers_str.encode()).hexdigest()
    
    # Check cache first
    try:
        from cof.models.model import career_summary_cache, db
        cached = db.session.query(career_summary_cache).filter_by(
            personality_code=personality_code.upper(),
            careers_hash=careers_hash
        ).first()
        
        if cached:
            logging.info(f"Cache hit for summary {personality_code} - {len(careers_list)} careers")
            return cached.summary
    except Exception as e:
        logging.warning(f"Cache lookup failed for summary: {e}")
        # Continue to API call if cache fails
    
    try:
        system_prompt = """You are a warm, encouraging career counselor providing an overview of career recommendations.
Write 3-4 sentences that help someone understand their career options in a friendly, supportive way.

Guidelines:
- Highlight that these careers match their strengths and preferences
- Be encouraging and positive
- Use natural, conversational language
- Don't be overly formal or use bullet points
- CRITICAL: Do not mention or use any 4-letter personality type codes (e.g. ISTJ, ENFP, INTJ) in your response."""
        
        user_prompt = f"""Context: We use personality type {personality_code} internally only. Do NOT mention it.
Top Career Recommendations: {', '.join(careers_list[:5])} (and {len(careers_list) - 5} more)

Write a brief, encouraging overview explaining that these careers are recommended based on their unique strengths and preferences. Help them understand that these options align with who they are. Do not mention any personality type codes."""
        
        headers = {
            "Content-Type": "application/json",
            "Authorization": f"Bearer {DEEPSEEK_API_KEY}"
        }
        
        payload = {
            "model": "deepseek-chat",
            "messages": [
                {"role": "system", "content": system_prompt},
                {"role": "user", "content": user_prompt}
            ],
            "temperature": 0.7,
            "max_tokens": 250
        }
        
        response = requests.post(DEEPSEEK_API_URL, headers=headers, json=payload, timeout=10)
        response.raise_for_status()
        result = response.json()
        
        summary = result['choices'][0]['message']['content'].strip()
        
        # Cache the result for future use
        try:
            from cof.models.model import career_summary_cache, db
            cache_entry = career_summary_cache(
                personality_code=personality_code.upper(),
                careers_hash=careers_hash,
                summary=summary
            )
            db.session.merge(cache_entry)  # Use merge to handle duplicates
            db.session.commit()
            logging.info(f"Cached summary for {personality_code} - {len(careers_list)} careers")
        except Exception as e:
            logging.warning(f"Failed to cache summary: {e}")
            db.session.rollback()
            # Don't fail if caching fails, just return the summary
        
        return summary
        
    except Exception as e:
        logging.error(f"Error generating career summary: {e}")
        return f"We've identified {len(careers_list)} career paths that align with your natural strengths and preferences. These recommendations are ranked from best match to explore, helping you find a career that truly fits who you are."
