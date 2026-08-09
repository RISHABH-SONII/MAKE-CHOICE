from flask.json import jsonify
from cof.models.model import *
from flask import Blueprint, request, abort
from cof.models import db
from .auth import login_required
from flask.json import jsonify 



personality_api = Blueprint('personality_api', __name__, url_prefix='/api/personality')





@personality_api.route('/category/<string:personality_name>', methods=['GET'])
@login_required
def display_personality(current_user, personality_name):
    # personality = db.session.query(Personality).outerjoin(PersonalityCategory).filter(
    #     db.func.lower(PersonalityCategory.name) == category_name.lower(), db.func.lower(Personality.name) == personality_name.lower()).first()
    if personality_name is None:
        abort(404)
    personality_name = personality_name.lower()
    data = {}
    if personality_name == 'architect':
        data = {"type": 'INTJ',
                "Characteristics": ['Serious and Reserved ', 'Analytical and Logical ', 'Has the ability to foresee logical outcomes ', 'Competitive and strives for self-improvement ', 'Curious and hungry for knowledge and understanding ', 'Perfectionists with high standards of themselves and others ', 'Critical thinker Self-assured and confident ', 'Loves intellectual conversations ', 'Great leadership skills ', 'Prefers structure over chaos'],
                "Strength": ['Enjoys theoretical and abstract concepts', 'High expectations', 'Good at listening', 'Takes criticism well', 'Self-confident and hard-working'],
                "Weakness": ['Can be overly analytical and judgmental', 'Very perfectionistic', 'Dislikes talking about emotions', 'Sometimes seems callous or insensitive'],
               
                }
    elif personality_name == 'logician':
        data = {"type": 'INTP',
                "Characteristics": ['Ingenious and intellectual ', 'Independent ', 'Loves to discuss the theory of everything ', 'Not very sociable ', 'Candid and straightforward ', 'Curious and logical thinker ', 'Rarely interested in tradition ', 'Unconventional and non-traditional ', 'Avoids emotional situations ', 'Prefers partners as intelligent as they are'],
                "Strength": ['Logical and objective', 'Abstract thinker', 'Independent', 'Loyal & affectionate with loved ones'],
                "Weakness": ['Difficult to get to know', 'Can be insensitive', 'Prone to self-doubt', 'Struggles to follow rules', 'Has trouble expressing feelings'],
                
                }
    elif personality_name == 'commander':
        data = {"type": 'ENTJ',
                "Characteristics": ['Hardworking and career-focused ', 'Natural leader and manager ', 'Organized and efficient ', 'Focused on process improvement ', 'Goal oriented ', 'Outspoken ', 'Great public speaker: Eloquent and articulate ', 'Witty and energetic ', 'Ambitious and success driven ', 'Workaholic ', 'Gives value to power and influence'],
                "Strength": ['Strong leadership skills', 'Self-assured', 'Well-organized', 'Good at making decisions', 'Assertive and outspoken', 'Strong communication skills'],
                "Weakness": ['Impatient', 'Stubborn', 'Insensitive', 'Aggressive', 'Intolerant'],
                
                }
    elif personality_name == 'debater':
        data = {"type": 'ENTP',
                "Characteristics": ['Full of new ideas ', 'Intellectually creative and resourceful ', 'Enjoys debating issues ', 'Seeks challenging problems to solve ', 'Sees the “Big Picture” and may neglect details ', 'Loves concepts better than implementation ', 'Outspoken and assertive ', 'Enjoyable and stimulating company ', 'Enthusiastic ', 'Welcomes and promotes change ', 'Effective communicators'],
                "Strength": ['Innovative', 'Creative', 'Great conversationalist', 'Enjoys debating', 'Values knowledge'],
                "Weakness": ['Can be argumentative', 'Dislikes routines and schedules', 'Does not like to be controlled', 'Unfocused', 'Insensitive'],
               
                }

    elif personality_name == 'advocate':
        data = {"type": 'INFJ',
                "Characteristics": ['Highly intuitive and empathetic ', 'Sensitive but reserved', 'A private person ', 'Very Idealistic ', 'Positive and determined ', 'Wants a meaningful life ', 'Prefers deep relationships to casual acquaintances ', 'Avid listener ', 'Perceptive of others ', 'Feels deeply: Reflective ', 'Complex ', 'Hard to get close to: Only shares with people they trust'],
                "Strength": ['Sensitive to the needs of others', 'Reserved', 'Highly creative and artistic', 'Focused on the future', 'Values close, deep relationships', 'Enjoys thinking about the meaning of life', 'Idealistic'],
                "Weakness": ['Can be overly sensitive', 'Sometimes difficult to get to know', 'Can have overly high expectations', 'Stubborn', 'Dislikes confrontation'],
                
                }
    elif personality_name == 'mediator':
        data = {"type": 'INFP',
                "Characteristics": ['Strong core values and beliefs ', 'Accepting and non-judgemental ', 'Reflective and spiritual ', 'Creative and imaginative ', 'Open-minded and curious ', 'Believes that we each must take our own path ', 'Explores values and ideas their way ', 'Does not conform to tradition, decides what’s right by themselves ', 'Unconventional and offbeat ', 'Empathetic and seeks to understand themselves and other people ', 'Will react to a violation of their beliefs ', 'Hates it when people insist that there is only one way to do things ', 'Prefers interesting ideas to practicalities ', 'Loves any form of self-expression'],
                "Strength": ['Loyal and devoted', 'Sensitive to feelings', 'Caring and interested in others', 'Works well alone', 'Values close relationships'],
                "Weakness": ['Can be overly idealistic', 'Tends to take everything personally', 'Difficult to get to know', 'Sometimes loses sight of the little things', 'Overlooks details'],
                
                }
    elif personality_name == 'protagonist':
        data = {"type": 'ENFJ',
                "Characteristics": ['Outstanding people skills ', 'Charismatic and popular ', 'Sees everything from a human angle ', 'Interested in serving others ', 'Sensitive and empathetic ', 'Can effectively connect with others ', 'Eloquent and expressive ', 'Intuitive and supportive ', 'Warm and compassionate ', 'A source of affirmation and support ', 'Loves harmonious relationships and avoids conflict'],
                "Strength": ['Outgoing and warm-hearted', 'Empathetic', 'Wide social circle', 'Encouraging', 'Organized'],
                "Weakness": ['Approval-seeking', 'Overly sensitive', 'Indecisive', 'Self-sacrificing'],
                
                }
    elif personality_name == 'campaigner':
        data = {"type": 'ENFP',
                "Characteristics": ['Warm and People Centered ', 'A Dreamer ', 'Possesses the Gift of Gab ', 'Does not enjoy tasks ', 'Strong intuition but poor judgement ', 'Finds happiness in freedom ', 'Works best with people and ideas ', 'Impulsive and enthusiastic'],
                "Strength": ['Warm and enthusiastic', 'Empathetic and caring', 'Strong people skills', 'Strong communication skills', 'Fun and spontaneous', 'Highly creative'],
                "Weakness": ['Needs approval from others', 'Disorganized', 'Tends to get stressed out easily', 'Can be overly emotional', 'Overthinks', 'Struggles to follow rules'],
                 
                }

    elif personality_name == 'logistician':
        data = {"type": 'ISTJ', 
                "Characteristics": ['Steady and reliable ', 'Conventional / plays by the rules ', 'Meticulous and detailed ', 'Persistent and hardworking ', 'Focused on security and peaceful living ', 'Supports establishments and traditions ', 'Prefers proven facts to ideas and abstracts or unproven theories ', 'Steady and loyal partner ', 'Good provider/homemaker'],
                "Strength": ['Detail-oriented', 'Realistic', 'Present-focused', 'Observant', 'Logical and practical', 'Orderly and organized'],
                "Weakness": ['Judgmental', 'Subjective', 'Tends to blame others', 'Insensitive'],
                 
                }
    elif personality_name == 'defender':
        data = {"type": 'ISFJ',
                "Characteristics": ['Helpful and supportive ', 'Conservative and reserved ', 'Humble and non-abrasive ', 'Feels responsible for other’s problems and pains ', 'Values service above self ', 'A caregiver ', 'Gentle and comforting ', 'Feels secure in traditions and customs'],
                "Strength": ['Reliable', 'Practical', 'Sensitive', 'Eye for detail'],
                "Weakness": ['Dislikes abstract concepts', 'Avoids confrontation', 'Dislikes change', 'Neglects own needs'],
                 
                }
    elif personality_name == 'executive':
        data = {"type": 'ESTJ', 
                "Characteristics": ['Traditional and conservative ', 'Conventional', 'Law abiding ', 'Follows rules and meets standards ', 'Skilled in managing people and situations ', 'Organized and efficient ', 'Loves structure and order ', 'Commanding: Born Leader'],
                "Strength": ['Practical and realistic', 'Dependable', 'Self-confident', 'Hard-working', 'Traditional', 'Strong leadership skills'],
                "Weakness": ['Insensitive', 'Inflexible', 'Not good at expressing feelings', 'Argumentative', 'Bossy'],
                
                }
    elif personality_name == 'consul':
        data = {"type": 'ESFJ',
                "Characteristics": ['Loves to be around people ', 'Brings out the best in others ', 'Empathetic and sympathetic ', 'Popular/ People feel good around them ', 'Dependable ', 'Values security and stability ', 'Warm hearted and energetic ', 'Very giving ', 'Has well-defined ideas of how things should be ', 'Possesses an external value system which depends on their environment ', 'Demands structure and organization ', 'Traditional and respects laws an authority'],
                "Strength": ['Kind and loyal', 'Outgoing', 'Organized', 'Practical and dependable', 'Enjoys helping others'],
                "Weakness": ['Needy', 'Approval-seeking', 'Sensitive to criticism'],
                
                }

    elif personality_name == 'adventurer':
        data = {"type": 'ISFP',
                "Characteristics": ['Artistic and Sensual ', 'Appreciates and seeks beauty ', 'Non-assertive, quiet presence ', 'Supportive and responsive ', 'Experiences the moment ', 'Good with their hands / decorating ', 'Accommodating and non-abrasive ', 'Easy-going and kind ', 'Shies away from conflict and criticism'],
                "Strength": ['Very aware of their environment', 'Practical', 'Enjoys hands-on learning', 'Loyal to values and beliefs'],
                "Weakness": ['Dislikes abstract, theoretical information', 'Reserved and quiet', 'Strong need for personal space', 'Dislikes arguments and conflict'],
                
                }
    elif personality_name == 'entertainer':
        data = {"type": 'ESFP', 
                "Characteristics": ['Entertaining and Engaging ', 'Loves to have FUN ', 'Sensualist, loves beautiful things ', 'Talkative ', 'Highly enthusiastic about life ', 'Practical and level headed ', 'Friendly and popular ', 'People oriented ', 'Welcomes new experiences and environments'],
                "Strength": ['Optimistic and gregarious', 'Enjoys people and socializing', 'Focused on the present, spontaneous', 'Practical'],
                "Weakness": ['Dislikes abstract theories', 'Becomes bored easily', 'Does not plan ahead', 'Impulsive'],
                
                }
    elif personality_name == 'virtuoso':
        data = {"type": 'ISTP',
                "Characteristics": ['Focused on accomplishing tasks efficiently and skilfully', 'Artistic', 'Likes technology', 'Introverts', 'Authoritarian and forceful at influencing people'],
                "Strength": ['Logical', 'Learns by experience', 'Action-oriented', 'Realistic and practical', 'Enjoys new things', 'Self-confident and easy-going'],
                "Weakness": ['Difficult to get to know', 'Insensitive', 'Grows bored easily', 'Risk-taker', 'Does not like commitment'],
                
                }
    elif personality_name == 'entrepreneur':
        data = {"type":'ESTP',
                "Characteristics": ['Energetic and active ', 'Avoids emotional or serious talks ', 'Hedonistic and flirtatious ', 'Loves to be fun and silly ', 'Speaks freely and can be blunt ', 'Athletic and highly coordinated ', 'Loves to take risks ', 'Adventurous ', 'Focused on the moment'],
                "Strength": ['Gregarious, funny, and energetic', 'Influential and persuasive', 'Action-oriented', 'Adaptable and resourceful', 'Observant'],
                "Weakness": ['Impulsive', 'Competitive', 'Dramatic at times', 'Easily bored', 'Insensitive'],
                
                }
   
        
    if data:
        return jsonify({
            # "personality": personality.name,
            # "category": category_name,
            "type": data["type"],
            "Characteristics": data["Characteristics"],
            "strengths": data["Strength"],
            "weaknesses": data["Weakness"],
        })
    else: 
        return jsonify({"message": "personality not found please add valid personality_name"}), 404
