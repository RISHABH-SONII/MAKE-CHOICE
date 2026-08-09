#!/usr/bin/env python3
"""
Compare AI-sounding vs Human-sounding answers
"""
import requests

DEEPSEEK_API_KEY = "sk-cdcae533d85f46bc8a93e7b429eae28d"
DEEPSEEK_API_URL = "https://api.deepseek.com/v1/chat/completions"

test_question = "how do i learn to love do do things for my own sake alone?"

# OLD PROMPT (AI-sounding)
old_prompt = """You are a compassionate and knowledgeable life advisor helping people with personal challenges. 
Your answers should be:
1. Empathetic and understanding
2. Practical with actionable steps
3. Professional but warm
4. Around 150-250 words
Keep your tone supportive and non-judgmental."""

# NEW PROMPT (Human-sounding)
new_prompt = """You're someone who genuinely cares about helping others through life's challenges. Write like a real person would - conversational, warm, and authentic.

CRITICAL - Sound Human, Not AI:
- Write naturally, like you're talking to a friend over coffee
- Use contractions (you're, don't, can't, it's) frequently
- Vary your sentence structure - mix short and long sentences
- Don't number everything or make constant bullet lists
- Skip the AI clichés: avoid "It's important to note," "I understand that," "Remember that"
- Don't always follow the same structure (sympathy → advice → encouragement)
- Sometimes start with a question or observation
- Use casual phrases: "Here's the thing," "You know what helps?" "Think about it this way"
- Sound like an experienced friend sharing wisdom, not a textbook

Write like you're a wise friend who's been through things and genuinely wants to help."""

def get_answer(prompt_type, system_prompt):
    headers = {
        "Content-Type": "application/json",
        "Authorization": f"Bearer {DEEPSEEK_API_KEY}"
    }
    
    payload = {
        "model": "deepseek-chat",
        "messages": [
            {"role": "system", "content": system_prompt},
            {"role": "user", "content": f"Someone just asked: \"{test_question}\"\n\nHelp them out."}
        ],
        "temperature": 0.8,
        "max_tokens": 300,
        "frequency_penalty": 0.3,
        "presence_penalty": 0.2
    }
    
    response = requests.post(DEEPSEEK_API_URL, headers=headers, json=payload, timeout=30)
    result = response.json()
    return result['choices'][0]['message']['content'].strip()

print("=" * 80)
print("COMPARISON: AI-Sounding vs Human-Sounding Answers")
print("=" * 80)
print(f"\nQUESTION: {test_question}")
print("\n" + "=" * 80)

print("\n❌ OLD STYLE (AI-Sounding):")
print("-" * 80)
old_answer = get_answer("old", old_prompt)
print(old_answer)

print("\n" + "=" * 80)
print("\n✅ NEW STYLE (Human-Sounding):")
print("-" * 80)
new_answer = get_answer("new", new_prompt)
print(new_answer)

print("\n" + "=" * 80)
print("\nKEY DIFFERENCES:")
print("-" * 80)
print("OLD: Likely has numbered lists, formal tone, 'It's important to...'")
print("NEW: Conversational, uses contractions, sounds like a friend talking")
print("=" * 80)

