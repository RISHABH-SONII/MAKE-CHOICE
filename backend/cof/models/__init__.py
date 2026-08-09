from datetime import datetime, timedelta

import base64
import sqlalchemy
from .model import *
from .base import db
from flask_migrate import Migrate, migrate

migrate = Migrate()

def init_app(app):
    db.init_app(app)
    migrate.init_app(app, db=db)


def init_data():
    db.create_all()

    if len(db.session.query(Member).all()) == 0:
        # Init users
        admin = Admin(email='admin@test.com', password='1234', name='test', date_of_birth=datetime.now(), avatar_name='test', avatar_image='avatars-10.png', gender=Gender.other,
                      role=MemberRole.admin, active_status=ActiveStatus.ACTIVATED, employee_position=EmployeePosition.admin, address='testaddress', phone='98767765')
        db.session.add(admin)
        db.session.commit()
        normal_customer = NormalCustomer(email='normal@test.com', password='1234', name='test', date_of_birth=datetime.now(), avatar_name='test',
                                         avatar_image='avatars-11.png', gender=Gender.other, role=MemberRole.customer, active_status=ActiveStatus.ACTIVATED, type=CustomerType.normal)
        db.session.add(normal_customer)
        db.session.commit()
        company = Company(name='test company')
        db.session.add(company)
        db.session.commit()
        company_customer = CompanyCustomer(email='company@test.com', password='1234', name='test', date_of_birth=datetime.now(), avatar_name='test', avatar_image='avatars-12.png', gender=Gender.other,
                                           role=MemberRole.customer, active_status=ActiveStatus.ACTIVATED, type=CustomerType.company, company=company)
        db.session.add(company_customer)
        db.session.commit()
        company_manager_customer = CompanyCustomer(email='companymanager@test.com', password='1234', name='test', date_of_birth=datetime.now(), avatar_name='test', avatar_image='avatars-13.png',
                                                   gender=Gender.other, role=MemberRole.customer, active_status=ActiveStatus.ACTIVATED, type=CustomerType.company, company=company)
        db.session.add(company_manager_customer)

        # Board of advisors
        board_of_advisors = [	{
            "name": "Stephanie Hood",
            "position": "Education Director",
                    "about_me": "",
                    "email": "smhood868@gmail.com",
                    "is_active": "2",
                    "link_linkedin": "",
                    "link_twitter": "",
                    "link_facebook": "",
                    "merits": "",
                    "mobile": "",
                    "address": "",
                    "tenure_till": "2022-10-09",
                    "email_show": False,
                    "advisor_photo": "advisor-1.jpg"
        },
            {
            "name": "Cindy Patton",
            "position": "Financial Consultant",
                    "about_me": "Fintech expert, Mananging quickbooks",
                    "email": "cindy@hotmail.com",
                    "is_active": "2",
                    "link_linkedin": "",
                    "link_twitter": '',
                    "link_facebook": '',
                    "merits": '',
                    "mobile": '',
                    "address": '',
                    "tenure_till": '',
                    "email_show": False,
                    "advisor_photo": "advisor-3.jpg"
        },
            {
            "name": "Puneet Goyal",
            "position": "Board Advisor",
                    "about_me": "Business Leader, Technology Services",
                    "email": "puneet@gmail.com",
                    "is_active": "2",
                    "link_linkedin": "",
                    "link_twitter": "",
                    "link_facebook": "",
                    "merits": "",
                    "mobile": "",
                    "address": "",
                    "tenure_till": "2022-09-22",
                    "email_show": False,
                    "advisor_photo": "advisor-4.jpg"
        },
            {
            "name": "Prashant Gupta",
            "position": "Director Artificial Intelligence",
                    "about_me": "Helping create algorithms to make world a better living place",
                    "email": "prashant2100@yahoo.com",
                    "is_active": "2",
                    "link_linkedin": "https://www.linkedin.com/in/prmail/",
                    "link_twitter": "",
                    "link_facebook": "",
                    "merits": '',
                    "mobile": "",
                    "address": "",
                    "tenure_till": "2022-10-20",
                    "email_show": False,
                    "advisor_photo": "advisor-5.jpg"
        },
            {
            "name": "Alex Wilson",
            "position": "Analytics Manager",
                    "about_me": "Analytics",
                    "email": "alex@hotmail.com",
                    "is_active": "2",
                    "link_linkedin": "",
                    "link_twitter": "",
                    "link_facebook": "",
                    "merits": '',
                    "mobile": "",
                    "address": "",
                    "tenure_till": "2022-10-20",
                    "email_show": False,
                    "advisor_photo": "advisor-6.jpg"
        }]
        for advisor in board_of_advisors:
            advi = Advisor(email=advisor.get('email'), password='1234', name=advisor.get('name'), avatar_name=advisor.get('name'), avatar_image=advisor.get('advisor_photo'), active_status=ActiveStatus.ACTIVATED, gender=Gender.other, employee_position=EmployeePosition.advisor,
                           address=advisor.get('address'), phone=advisor.get('mobile'), description=advisor.get('about_me'), linkedin_link=advisor.get('link_linkedin'), facebook_link=advisor.get('link_facebook'), twitter_link=advisor.get('link_twitter'), show_contact=advisor.get('email_show'), advisor_position=advisor.get('position'), date_of_birth=datetime.now())
            db.session.add(advi)

    if len(db.session.query(TestQuestion).all()) == 0:
        # Init questions
        questions = [{"q": "At a party do you", "a": "Interact with many, including strangers", "b": "Interact with a few, known to you"},
                     {"q": "Are you more", "a": "Realistic than speculative",
                      "b": "Speculative than realistic"},
                     {"q": "Is it worse to", "a": "Have your head in the clouds",
                      "b": "Be in a rut"},
                     {"q": "Are you more impressed by",
                      "a": "Principles ", "b": "Emotions"},
                     {"q": "Are more drawn toward the",
                      "a": "Convincing", "b": "Touching"},
                     {"q": "Do you prefer to work",
                      "a": "To deadlines", "b": "Just whenever"},
                     {"q": "Do you tend to choose", "a": "Rather carefully",
                      "b": "Somewhat impulsively"},
                     {"q": "At parties do you", "a": "Stay late, with increasing energy",
                      "b": "Leave early with decreased energy"},
                     {"q": "Are you more attracted to",
                      "a": "Sensible people", "b": "Imaginative people"},
                     {"q": "Are you more interested in",
                      "a": "What is actual", "b": "What is possible"},
                     {"q": "In judging others are you more swayed",
                      "a": "Laws than circumstances", "b": "Circumstances than laws"},
                     {"q": "In approaching others is your inclination to be somewhat ",
                      "a": "Objective", "b": "Personal"},
                     {"q": "Are you more", "a": "Punctual", "b": "Leisurely"},
                     {"q": "Does it bother you more having things",
                      "a": "Incomplete", "b": "Completed"},
                     {"q": "In your social groups do you",
                      "a": "Keep abreast of others happenings", "b": "Get behind on the news"},
                     {"q": "In doing ordinary things are you more likely to",
                      "a": "Do it the usual way", "b": "Do it your own way"},
                     {"q": "Writers should", "a": "Say what they mean and mean what they say",
                      "b": "Express things more by use of analogy"},
                     {"q": "Which appeals to you more", "a": "Consistency of thought",
                      "b": "Harmonious human relationships"},
                     {"q": "Are you more comfortable in making",
                      "a": "Logical judgments", "b": "Value judgments"},
                     {"q": "Do you want things", "a": "Settled and decided",
                      "b": "Unsettled and undecided"},
                     {"q": "Would you say you are more",
                      "a": "Serious and determined", "b": "Easy-going"},
                     {"q": "In phoning do you ", "a": "Rarely question that it will all be said",
                      "b": "Rehearse what youll say"},
                     {"q": "Facts", "a": "Speak for themselves",
                      "b": "Illustrate principles"},
                     {"q": "Are visionaries", "a": "somewhat annoying",
                      "b": "rather fascinating"},
                     {"q": "Are you more often", "a": "a cool-headed person",
                      "b": "a warm-hearted person"},
                     {"q": "Is it worse to be", "a": "unjust", "b": "merciless"},
                     {"q": "Should one usually let events occur",
                      "a": "by careful selection and choice", "b": "randomly and by chance"},
                     {"q": "Do you feel better about", "a": "having purchased",
                      "b": "having the option to buy"},
                     {"q": "In company do you", "a": "initiate conversation",
                      "b": "wait to be approached"},
                     {"q": "Common sense is", "a": "rarely questionable",
                      "b": "frequently questionable"},
                     {"q": "Children often do not", "a": "make themselves useful enough",
                      "b": "exercise their fantasy enough"},
                     {"q": "In making decisions do you feel more comfortable with",
                      "a": "standards", "b": "feelings"},
                     {"q": "Are you more", "a": "firm than gentle",
                      "b": "gentle than firm"},
                     {"q": "Which is more admirable", "a": "the ability to organize and be methodical",
                      "b": "the ability to adapt and make do"},
                     {"q": "Do you put more value on",
                      "a": "infinite", "b": "open-minded"},
                     {"q": "Does new and non-routine interaction with others",
                      "a": "stimulate and energize you", "b": "tax your reserves"},
                     {"q": "Are you more frequently", "a": "a practical sort of person",
                      "b": "a fanciful sort of person"},
                     {"q": "Are you more likely to",
                      "a": "see how others are useful", "b": "see how others see"},
                     {"q": "Which is more satisfying", "a": "to discuss an issue thoroughly",
                      "b": "to arrive at agreement on an issue"},
                     {"q": "Which rules you more",
                         "a": "your head", "b": "your heart"},
                     {"q": "Are you more comfortable with work that is",
                      "a": "contracted", "b": "done on a casual basis"},
                     {"q": "Do you tend to look for",
                      "a": "the orderly", "b": "whatever turns up"},
                     {"q": "Do you prefer", "a": "many friends with brief contact",
                      "b": "a few friends with more lengthy contact"},
                     {"q": "Do you go more by", "a": "facts", "b": "principles"},
                     {"q": "Are you more interested in",
                      "a": "production and distribution", "b": "design and research"},
                     {"q": "Which is more of a compliment", "a": "There is a very logical person",
                      "b": "There is a very sentimental person."},
                     {"q": "Do you value in yourself more that you are",
                      "a": "unwavering", "b": "devoted"},
                     {"q": "Do you more often prefer the", "a": "final and unalterable statement",
                      "b": "tentative and preliminary statement"},
                     {"q": "Are you more comfortable",
                      "a": "after a decision", "b": "before a decision"},
                     {"q": "Do you", "a": "speak easily and at length with strangers",
                      "b": "find little to say to strangers"},
                     {"q": "Are you more likely to trust your",
                      "a": "experience", "b": "hunch"},
                     {"q": "Do you feel", "a": "more practical than ingenious",
                      "b": "more ingenious than practical"},
                     {"q": "Which person is more to be complimented  one of",
                      "a": "clear reason", "b": "strong feeling"},
                     {"q": "Are you inclined more to be",
                      "a": "fair-minded", "b": "sympathetic"},
                     {"q": "Is it preferable mostly to",
                      "a": "make sure things are arranged", "b": "just let things happen"},
                     {"q": "In relationships should most things be",
                      "a": "re-negotiable", "b": "random and circumstantial"},
                     {"q": "When the phone rings do you", "a": "hasten to get to it first",
                      "b": "hope someone else will answer"},
                     {"q": "Do you prize more in yourself",
                      "a": "a strong sense of reality", "b": "a vivid imagination"},
                     {"q": "Are you drawn more to",
                      "a": "fundamentals", "b": "overtones"},
                     {"q": "Which seems the greater error",
                      "a": "to be too passionate", "b": "to be too objective"},
                     {"q": "Do you see yourself as basically",
                      "a": "hard-headed", "b": "soft-hearted"},
                     {"q": "Which situation appeals to you more",
                      "a": "the structured and scheduled", "b": "the unstructured and unscheduled"},
                     {"q": "Are you a person that is more",
                      "a": "routinized than whimsical", "b": "whimsical than routinized"},
                     {"q": "Are you more inclined to be",
                      "a": "easy to approach", "b": "somewhat reserved"},
                     {"q": "In writings do you prefer",
                      "a": "the more literal", "b": "the more figurative"},
                     {"q": "Is it harder for you to",
                      "a": "identify with others", "b": "utilize others"},
                     {"q": "Which do you wish more for yourself",
                      "a": "clarity of reason", "b": "strength of compassion"},
                     {"q": "Which is the greater fault",
                      "a": "being indiscriminate", "b": "being critical"},
                     {"q": "Do you prefer the", "a": "planned event",
                      "b": "unplanned event"},
                     {"q": "Do you tend to be more", "a": "deliberate than spontaneous",
                      "b": "spontaneous than deliberate"}
                     ]
        for question in questions:
            que = TestQuestion(
                question=question["q"], answer_a=question["a"], answer_b=question["b"])
            db.session.add(que)

    if len(db.session.query(PersonalityCategory).all()) == 0:
        # Personality Category
        personality_categories = ['Analyst', 'Diplomats', 'Sentinels', 'Explorers']
        for cat in personality_categories:
            c = PersonalityCategory(name=cat)
            db.session.add(c)

    if len(db.session.query(Personality).all()) == 0:
        # Personality
        personalities = [
            {
                'code': 'INTJ',
                'name': 'ARCHITECT',
                'cat': 'Analyst'
            },
            {
                'code': 'INTP',
                'name': 'LOGICIAN',
                'cat': 'Analyst'
            },
            {
                'code': 'ENTJ',
                'name': 'COMMANDER',
                'cat': 'Analyst'
            },
            {
                'code': 'ENTP',
                'name': 'DEBATER',
                'cat': 'Analyst'
            },
            {
                'code': 'INFJ',
                'name': 'ADVOCATE',
                'cat': 'Diplomats'
            },
            {
                'code': 'INFP',
                'name': 'MEDIATOR',
                'cat': 'Diplomats'
            },
            {
                'code': 'ENFJ',
                'name': 'PROTAGONIST',
                'cat': 'Diplomats'
            },
            {
                'code': 'ENFP',
                'name': 'CAMPAIGNER',
                'cat': 'Diplomats'
            },
            {
                'code': 'ISTJ',
                'name': 'LOGISTICIAN',
                'cat': 'Sentinels'
            },
            {
                'code': 'ISFJ',
                'name': 'DEFENDER',
                'cat': 'Sentinels'
            },
            {
                'code': 'ESTJ',
                'name': 'EXECUTIVE',
                'cat': 'Sentinels'
            },
            {
                'code': 'ESFJ',
                'name': 'CONSUL',
                'cat': 'Sentinels'
            },
            {
                'code': 'ISFP',
                'name': 'ADVENTURER',
                'cat': 'Explorers'
            },
            {
                'code': 'ESFP',
                'name': 'ENTERTAINER',
                'cat': 'Explorers'
            },
            {
                'code': 'ISTP',
                'name': 'VIRTUOSO',
                'cat': 'Explorers'
            },
            {
                'code': 'ESTP',
                'name': 'ENTREPRENEUR',
                'cat': 'Explorers'
            },
        ]
        for personality in personalities:
            cat = db.session.query(PersonalityCategory).filter(
                PersonalityCategory.name == personality.get('cat')).first()
            if cat is not None:
                perso = Personality(
                    code=personality.get('code'), name=personality.get('name'), category=cat)
                db.session.add(perso)

    if len(db.session.query(Reaction).all()) == 0:
        # Init Reactions
        reactions = [{'name': 'like'}, {'name': 'dislike'}]
        for reaction in reactions:
            react = Reaction(name=reaction.get('name'))
            db.session.add(react)

    if len(db.session.query(Issue).all()) == 0:
        # Init Issues
        issues = [
            {
                "issue_id": "IPI-001",
                "issue_name": "Anger"
            },
            {
                "issue_id": "IPI-002",
                "issue_name": "stress"
            },
            {
                "issue_id": "IPI-003",
                "issue_name": "Loneliness"
            },
            {
                "issue_id": "IPI-004",
                "issue_name": "Depression"
            },
            {
                "issue_id": "IPI-006",
                "issue_name": "Anxiety and panic attacks"
            },
            {
                "issue_id": "IPI-010",
                "issue_name": "self-doubt"
            },
            {
                "issue_id": "IRI-001",
                "issue_name": "Parental Issues"
            },
            {
                "issue_id": "IRI-002",
                "issue_name": "Social Interaction Issues"
            },
            {
                "issue_id": "IRI-003",
                "issue_name": "Friendship Issues"
            },
            {
                "issue_id": "IRI-004",
                "issue_name": "Family Life Issues"
            },
            {
                "issue_id": "IRI-005",
                "issue_name": "Romantic Life Issues"
            },
            {
                "issue_id": "IRI-006",
                "issue_name": "Career Issues"
            },
            {
                "issue_id": "SI-001",
                "issue_name": "Discrimination‎"
            },
            {
                "issue_id": "SI-002",
                "issue_name": "Feminism‎"
            },
            {
                "issue_id": "CI-001",
                "issue_name": "Torture‎d"
            },
            {
                "issue_id": "CI-002",
                "issue_name": "Security‎"
            },
            {
                "issue_id": "CI-004",
                "issue_name": "Trauma"
            },
            {
                "issue_id": "CI-005",
                "issue_name": "Migration‎"
            },
            {
                "issue_id": "CI-006",
                "issue_name": "Dispute & Conflicts"
            },
            {
                "issue_id": "HI-001",
                "issue_name": "Drug addiction"
            },
            {
                "issue_id": "HI-002",
                "issue_name": "Drug withdrawal"
            },
            {
                "issue_id": "HI-003",
                "issue_name": "Substance Abuse"
            },
            {
                "issue_id": "PHI-001",
                "issue_name": "Diseases"
            },
            {
                "issue_id": "PHI-002",
                "issue_name": "Cancer & other terminal diseases"
            },
            {
                "issue_id": "PHI-003",
                "issue_name": "Organ Lose like eyes,ears, etc"
            },
            {
                "issue_id": "PHI-004",
                "issue_name": "Abortion‎"
            },
            {
                "issue_id": "PHI-005",
                "issue_name": "Infertility"
            },
            {
                "issue_id": "PHI-006",
                "issue_name": "Differentially Abled"
            },
            {
                "issue_id": "MI-001",
                "issue_name": "Eating Disorder"
            },
            {
                "issue_id": "MI-003",
                "issue_name": "Suicidal feelings"
            },
            {
                "issue_id": "MI-004",
                "issue_name": "Phobias"
            },
            {
                "issue_id": "MI-006",
                "issue_name": "Hypomania and mania"
            },
            {
                "issue_id": "MI-007",
                "issue_name": "Paranoia"
            },
            {
                "issue_id": "MI-008",
                "issue_name": "Psychosis"
            },
            {
                "issue_id": "MI-010",
                "issue_name": "Tardive dyskinesia"
            },
            {
                "issue_id": "MI-011",
                "issue_name": "Bipolar disorder"
            },
            {
                "issue_id": "MI-012",
                "issue_name": "Hoarding Disorder"
            },
            {
                "issue_id": "MI-013",
                "issue_name": "Schizoaffective disorder"
            },
            {
                "issue_id": "MI-014",
                "issue_name": "Dissociation and dissociative disorders"
            },
            {
                "issue_id": "MI-015",
                "issue_name": "Postnatal depression & perinatal mental health"
            },
            {
                "issue_id": "MI-016",
                "issue_name": "Body dysmorphic disorder (BDD)"
            },
            {
                "issue_id": "MI-017",
                "issue_name": "Borderline personality disorder (BPD)"
            },
            {
                "issue_id": "MI-018",
                "issue_name": "Obsessive-compulsive disorder (OCD)"
            },
            {
                "issue_id": "MI-019",
                "issue_name": "Post-traumatic stress disorder (PTSD)"
            },
            {
                "issue_id": "MI-020",
                "issue_name": "Premenstrual dysphoric disorder (PMDD)"
            },
            {
                "issue_id": "MI-021",
                "issue_name": "Seasonal affective disorder (SAD)"
            },
            {
                "issue_id": "MI-022",
                "issue_name": "Attention deficit disorder (ADD)"
            },
            {
                "issue_id": "MI-023",
                "issue_name": "ADHD (Hyper-Impulsive/Combined)"
            },
            {
                "issue_id": "MI-027",
                "issue_name": "aspergers syndrome"
            },
            {
                "issue_id": "MI-028",
                "issue_name": "Autism"
            },
            {
                "issue_id": "MI-029",
                "issue_name": "Schizoid"
            },
            {
                "issue_id": "MI-030",
                "issue_name": "Schizotypal"
            },
            {
                "issue_id": "IPI-012",
                "issue_name": "grief"
            },
            {
                "issue_id": "IPI-008",
                "issue_name": "Low Self-esteem"
            },
            {
                "issue_id": "IPI-007",
                "issue_name": "overthinking"
            },
            {
                "issue_id": "IPI-005",
                "issue_name": "addiction"
            },
            {
                "issue_id": "MI-002",
                "issue_name": "sleep disorder"
            },
            {
                "issue_id": "MI-024",
                "issue_name": "narcissistic personality disorder(NPD)"
            },
            {
                "issue_id": "MI-025",
                "issue_name": "Antisocial personality disorder(ASPD)"
            },
            {
                "issue_id": "MI-031",
                "issue_name": "Avoidant & Dependent Personality Disorder (AVPD)"
            },
            {
                "issue_id": "MI-032",
                "issue_name": "Social anxiety disorder(SAD)"
            },
            {
                "issue_id": "MI-033",
                "issue_name": "Pyromaniac Impulse Disorder(PID)"
            },
            {
                "issue_id": "MI-034",
                "issue_name": "Histrionic personality disorder(HPD)"
            },
            {
                "issue_id": "CI-003",
                "issue_name": "sexually Assaulted"
            },
            {
                "issue_id": "CI-007",
                "issue_name": "Accidents"
            }
        ]
        for issue in issues:
            iss = Issue(id=issue.get('issue_id'), name=issue.get('issue_name'))
            db.session.add(iss)

    if len(db.session.query(Symptom).all()) == 0:
        # Init Symptoms
        symptoms = [
            {
                "issue_id": "IPI-001",
                "symptom_id": "SYM-0001",
                            "symptom_list": "social isolation,tension,increased blood pressure,increased heart rate,tingling sensation,irritability,frustration,rage,feeling overwhelmed"
            },
            {
                "issue_id": "IPI-003",
                "symptom_id": "SYM-0007",
                            "symptom_list": "social isolation,a sense of helplessness/uselessness/hopelessness,Negative thoughts,lack of self-confidence,fear of lose,Inability to connect with others"
            },
            {
                "issue_id": "IPI-004",
                "symptom_id": "SYM-0004",
                            "symptom_list": "social isolation,a sense of helplessness/uselessness/hopelessness,social isolation,tension,increased blood pressure,increased heart rate,tingling sensation,irritability,frustration,rage,feeling overwhelmed,social isolation,social isolation,a sense of helplessness/uselessness/hopelessness,Negative thoughts,lack of self-confidence,fear of lose,Inability to connect with others,Sadness,shock,numbness,feeling empty,loss of motivation,Loss of interest,irritability,loss of energy"
            },
            {
                "issue_id": "IPI-005",
                "symptom_id": "SYM-0011",
                            "symptom_list": "Addiction,repeatedly doing same thing without control,decreased socialization,ignoring risk factors"
            },
            {
                "issue_id": "IPI-006",
                "symptom_id": "SYM-0005",
                            "symptom_list": "a sense of helplessness/uselessness/hopelessness,tension,Negative thoughts,Apprehension,confusion,palpitations,difficulty breathing"
            },
            {
                "issue_id": "IPI-007",
                "symptom_id": "SYM-0008",
                            "symptom_list": "tension,worries about health,worries about finances,worries about future,worries about career"
            },
            {
                "issue_id": "IPI-008",
                "symptom_id": "SYM-0010",
                            "symptom_list": "trust issue,emotional imbalance/instability,a sense of helplessness/uselessness/hopelessness,tension,Negative thoughts,Apprehension,confusion,palpitations,difficulty breathing,Unable to trust your own opinion,Always overthinking,Afraid to take challenges,being worried you wouldn’t overcome them,Hard on yourself but lenient with others"
            },
            {
                "issue_id": "IPI-010",
                "symptom_id": "SYM-0006",
                            "symptom_list": "Negative thoughts,lack of self-confidence,fear of lose"
            },
            {
                "issue_id": "IPI-012",
                "symptom_id": "SYM-0003",
                            "symptom_list": "social isolation,social isolation,a sense of helplessness/uselessness/hopelessness,Negative thoughts,lack of self-confidence,fear of lose,Inability to connect with others,Sadness,shock,numbness"
            },
            {
                "issue_id": "CI-001",
                "symptom_id": "SYM-0036",
                            "symptom_list": "A victim of recent trauma,Torture‎d"
            },
            {
                "issue_id": "CI-002",
                "symptom_id": "SYM-0037",
                            "symptom_list": "A victim of recent trauma,Security‎"
            },
            {
                "issue_id": "CI-003",
                "symptom_id": "SYM-0038",
                            "symptom_list": "A victim of recent trauma,sexually Assaulted"
            },
            {
                "issue_id": "CI-004",
                "symptom_id": "SYM-0039",
                            "symptom_list": "A victim of recent trauma,Trauma"
            },
            {
                "issue_id": "CI-005",
                "symptom_id": "SYM-0040",
                            "symptom_list": "A victim of recent trauma,Migration‎"
            },
            {
                "issue_id": "CI-006",
                "symptom_id": "SYM-0041",
                            "symptom_list": "A victim of recent trauma,Dispute & Conflicts"
            },
            {
                "issue_id": "CI-007",
                "symptom_id": "SYM-0042",
                            "symptom_list": "A victim of recent trauma,Accidents"
            },
            {
                "issue_id": "IRI-001",
                "symptom_id": "SYM-0043",
                            "symptom_list": "relationship issue with anyone,Parental Issues"
            },
            {
                "issue_id": "IRI-002",
                "symptom_id": "SYM-0044",
                            "symptom_list": "relationship issue with anyone,Social Interaction Issues"
            },
            {
                "issue_id": "IRI-003",
                "symptom_id": "SYM-0045",
                            "symptom_list": "relationship issue with anyone,Friendship Issues"
            },
            {
                "issue_id": "IRI-004",
                "symptom_id": "SYM-0046",
                            "symptom_list": "relationship issue with anyone,Family Life Issues"
            },
            {
                "issue_id": "IRI-005",
                "symptom_id": "SYM-0047",
                            "symptom_list": "relationship issue with anyone,Romantic Life Issues"
            },
            {
                "issue_id": "IRI-006",
                "symptom_id": "SYM-0048",
                            "symptom_list": "relationship issue with anyone,Career Issues"
            },
            {
                "issue_id": "PHI-001",
                "symptom_id": "SYM-0049",
                            "symptom_list": "Any physical health issue,Diseases"
            },
            {
                "issue_id": "PHI-002",
                "symptom_id": "SYM-0050",
                            "symptom_list": "Any physical health issue,Cancer & other terminal diseases"
            },
            {
                "issue_id": "PHI-003",
                "symptom_id": "SYM-0051",
                            "symptom_list": "Any physical health issue,Organ Lose like eyes,ears,etc"
            },
            {
                "issue_id": "PHI-004",
                "symptom_id": "SYM-0052",
                            "symptom_list": "Any physical health issue,Abortion‎"
            },
            {
                "issue_id": "PHI-005",
                "symptom_id": "SYM-0053",
                            "symptom_list": "Any physical health issue,Infertility"
            },
            {
                "issue_id": "PHI-006",
                "symptom_id": "SYM-0054",
                            "symptom_list": "Any physical health issue,Differentially Abled"
            },
            {
                "issue_id": "HI-001",
                "symptom_id": "SYM-0055",
                            "symptom_list": "Addiction,Drug addiction"
            },
            {
                "issue_id": "HI-002",
                "symptom_id": "SYM-0056",
                            "symptom_list": "Addiction,Drug withdrawal"
            },
            {
                "issue_id": "HI-003",
                "symptom_id": "SYM-0057",
                            "symptom_list": "Addiction,Substance Abuse"
            },
            {
                "issue_id": "MI-001",
                "symptom_id": "SYM-0013",
                            "symptom_list": "Lack of control,very restricted eating patterns,unwillingness to maintain a healthy weight,denial of being seriously underweight"
            },
            {
                "issue_id": "MI-002",
                "symptom_id": "SYM-0012",
                            "symptom_list": "Sleep disturbances,excessive daytime sleepiness,irregular breathing or increased movement during sleep,irregular sleep and wake cycle"
            },
            {
                "issue_id": "MI-003",
                "symptom_id": "SYM-0014",
                            "symptom_list": "a sense of helplessness/uselessness/hopelessness,Negative thoughts,social isolation,a sense of helplessness/uselessness/hopelessness,social isolation,tension,increased blood pressure,increased heart rate,tingling sensation,irritability,frustration,rage,feeling overwhelmed,social isolation,social isolation,a sense of helplessness/uselessness/hopelessness,Negative thoughts,lack of self-confidence,fear of lose,Inability to connect with others,Sadness,shock,numbness,feeling empty,loss of motivation,Loss of interest,irritability,loss of energy,a sense of helplessness/uselessness/hopelessness,tension,Negative thoughts,Apprehension,confusion,palpitations,difficulty breathing,trust issue,emotional imbalance/instability,a sense of helplessness/uselessness/hopelessness,tension,Negative thoughts,Apprehension,confusion,palpitations,difficulty breathing,Unable to trust your own opinion,Always overthinking,Afraid to take challenges,being worried you wouldn’t overcome them,Hard on yourself but lenient with others,Anhedonia (loss of interest in pleasurable activity),thoughts of suicide,thoughts of self-harm"
            },
            {
                "issue_id": "MI-006",
                "symptom_id": "SYM-0015",
                            "symptom_list": "reckless and aggravated behaviour,be easily agitated,feel euphoric,have racing thoughts"
            },
            {
                "issue_id": "MI-008",
                "symptom_id": "SYM-0018",
                            "symptom_list": "reckless and aggravated behaviour,Hearing voices,social isolation,social isolation,a sense of helplessness/uselessness/hopelessness,Negative thoughts,lack of self-confidence,fear of lose,Inability to connect with others,Sadness,shock,numbness,talk to him or herself"
            },
            {
                "issue_id": "MI-010",
                "symptom_id": "SYM-0021",
                            "symptom_list": "Lack of control,Uncontrolled movements in your face,jerky movements that you cannot control"
            },
            {
                "issue_id": "MI-011",
                "symptom_id": "SYM-0019",
                            "symptom_list": "reckless and aggravated behaviour,social isolation,tension,increased blood pressure,increased heart rate,tingling sensation,irritability,frustration,rage,feeling overwhelmed,social isolation,social isolation,a sense of helplessness/uselessness/hopelessness,Negative thoughts,lack of self-confidence,fear of lose,Inability to connect with others,Sadness,shock,numbness,a sense of helplessness/uselessness/hopelessness,Negative thoughts,social isolation,a sense of helplessness/uselessness/hopelessness,social isolation,tension,increased blood pressure,increased heart rate,tingling sensation,irritability,frustration,rage,feeling overwhelmed,social isolation,social isolation,a sense of helplessness/uselessness/hopelessness,Negative thoughts,lack of self-confidence,fear of lose,Inability to connect with others,Sadness,shock,numbness,feeling empty,loss of motivation,Loss of interest,irritability,loss of energy,a sense of helplessness/uselessness/hopelessness,tension,Negative thoughts,Apprehension,confusion,palpitations,difficulty breathing,trust issue,emotional imbalance/instability,a sense of helplessness/uselessness/hopelessness,tension,Negative thoughts,Apprehension,confusion,palpitations,difficulty breathing,Unable to trust your own opinion,Always overthinking,Afraid to take challenges,being worried you wouldn’t overcome them,Hard on yourself but lenient with others,Anhedonia (loss of interest in pleasurable activity),thoughts of suicide,thoughts of self-harm,be easily agitated,feel euphoric,have racing thoughts"
            },
            {
                "issue_id": "MI-012",
                "symptom_id": "SYM-0020",
                            "symptom_list": "Lack of control,Excessively acquiring items that are not needed,Persistent difficulty throwing out or parting with your things,Feeling a need to save these items,Building up of clutter to the point where rooms become unusable"
            },
            {
                "issue_id": "MI-017",
                "symptom_id": "SYM-0022",
                            "symptom_list": "emotional imbalance/instability,relationship issue with anyone,a sense of helplessness/uselessness/hopelessness,insecurity"
            },
            {
                "issue_id": "MI-018",
                "symptom_id": "SYM-0023",
                            "symptom_list": "Negative thoughts,a sense of helplessness/uselessness/hopelessness,tension,Negative thoughts,Apprehension,confusion,palpitations,difficulty breathing,repetitive behaviors that you feel driven to perform"
            },
            {
                "issue_id": "MI-019",
                "symptom_id": "SYM-0024",
                            "symptom_list": "emotional imbalance/instability,Recurrent unwanted distressing memories of the traumatic event,Reliving the traumatic event as if it were happening again (flashbacks),Upsetting dreams or nightmares about the traumatic event"
            },
            {
                "issue_id": "MI-023",
                "symptom_id": "SYM-0025",
                            "symptom_list": "a sense of helplessness/uselessness/hopelessness,social isolation,a sense of helplessness/uselessness/hopelessness,social isolation,tension,increased blood pressure,increased heart rate,tingling sensation,irritability,frustration,rage,feeling overwhelmed,social isolation,social isolation,a sense of helplessness/uselessness/hopelessness,Negative thoughts,lack of self-confidence,fear of lose,Inability to connect with others,Sadness,shock,numbness,feeling empty,loss of motivation,Loss of interest,irritability,loss of energy,social isolation,tension,increased blood pressure,increased heart rate,tingling sensation,irritability,frustration,rage,feeling overwhelmed,a sense of helplessness/uselessness/hopelessness,tension,Negative thoughts,Apprehension,confusion,palpitations,difficulty breathing,limited attention,hyperactivity,absent-mindedness,difficulty focusing,forgetfulness,"
            },
            {
                "issue_id": "MI-024",
                "symptom_id": "SYM-0026",
                            "symptom_list": "emotional imbalance/instability,need for admiration,disregard for others feelings,an inability to handle any criticism,a sense of entitlement,grandiosity,disregard for others feelings,excessive need for admiration,social isolation"
            },
            {
                "issue_id": "MI-025",
                "symptom_id": "SYM-0027",
                            "symptom_list": "social isolation,reckless and aggravated behaviour,Does not respect social norms or laws,Lies,deceives others,uses false identities or nicknames,and uses others for personal gain,Does not make any long-term plans,Does not consider their own safety or the safety of others,Does not follow up on personal or professional responsibilities"
            },
            {
                "issue_id": "MI-027",
                "symptom_id": "SYM-0028",
                            "symptom_list": "social isolation,aggression,compulsive behaviour,fidgeting,impulsivity,repetitive movements,persistent repetition of words or actions,inability to combine muscle movements,poor coordination,tic"
            },
            {
                "issue_id": "MI-028",
                "symptom_id": "SYM-0029",
                            "symptom_list": "inappropriate social interaction,poor eye contact,compulsive behaviour,impulsivity,repetitive movements,self-harm,persistent repetition of words or actions"
            },
            {
                "issue_id": "MI-029",
                "symptom_id": "SYM-0030",
                            "symptom_list": "social isolation,emotional imbalance/instability,relationship issue with anyone,indifferent to praise"
            },
            {
                "issue_id": "MI-030",
                "symptom_id": "SYM-0031",
                            "symptom_list": "Any physical health issue,emotional imbalance/instability,a sense of helplessness/uselessness/hopelessness,tension,Negative thoughts,Apprehension,confusion,palpitations,difficulty breathing,Incorrect interpretation of events,Belief in special powers,Unusual perceptions,Dressing in peculiar ways,Peculiar style of speech"
            },
            {
                "issue_id": "MI-033",
                "symptom_id": "SYM-0034",
                            "symptom_list": "a sense of helplessness/uselessness/hopelessness,Lack of control,an uncontrollable urge to set fires,fascination and attraction to fires and its paraphernalia."
            },
            {
                "issue_id": "MI-034",
                "symptom_id": "SYM-0035",
                            "symptom_list": "a sense of helplessness/uselessness/hopelessness,social isolation,a sense of helplessness/uselessness/hopelessness,social isolation,tension,increased blood pressure,increased heart rate,tingling sensation,irritability,frustration,rage,feeling overwhelmed,social isolation,social isolation,a sense of helplessness/uselessness/hopelessness,Negative thoughts,lack of self-confidence,fear of lose,Inability to connect with others,Sadness,shock,numbness,feeling empty,loss of motivation,Loss of interest,irritability,loss of energy,preoccupation with physical appearance,seeks to be the centre of attention,talks dramatically,considers relationships closer than they are"
            },
            {
                "issue_id": "MI-032",
                "symptom_id": "SYM-0033",
                            "symptom_list": "social isolation,social isolation,a sense of helplessness/uselessness/hopelessness,social isolation,tension,increased blood pressure,increased heart rate,tingling sensation,irritability,frustration,rage,feeling overwhelmed,social isolation,social isolation,a sense of helplessness/uselessness/hopelessness,Negative thoughts,lack of self-confidence,fear of lose,Inability to connect with others,Sadness,shock,numbness,feeling empty,loss of motivation,Loss of interest,irritability,loss of energy,Fear of something/anything,a sense of helplessness/uselessness/hopelessness,tension,Negative thoughts,Apprehension,confusion,palpitations,difficulty breathing,palpitations,sweating"
            },
            {
                "issue_id": "MI-007",
                "symptom_id": "SYM-0016",
                            "symptom_list": "trust issue,Fear of something/anything,social isolation,tension,increased blood pressure,increased heart rate,tingling sensation,irritability,frustration,rage,feeling overwhelmed,intense and irrational mistrust or suspicion,betrayal"
            },
            {
                "issue_id": "MI-031",
                "symptom_id": "SYM-0032",
                            "symptom_list": "social isolation,a sense of helplessness/uselessness/hopelessness,social isolation,a sense of helplessness/uselessness/hopelessness,social isolation,tension,increased blood pressure,increased heart rate,tingling sensation,irritability,frustration,rage,feeling overwhelmed,social isolation,social isolation,a sense of helplessness/uselessness/hopelessness,Negative thoughts,lack of self-confidence,fear of lose,Inability to connect with others,Sadness,shock,numbness,feeling empty,loss of motivation,Loss of interest,irritability,loss of energy,Fear of something/anything,inferiority complex,submissiveness,a need to be taken care of and for constant reassurance,an inability to make decisions,breath in"
            },
            {
                "issue_id": "IPI-002",
                "symptom_id": "SYM-0002",
                            "symptom_list": "Sleep disturbances,tension,Negative thoughts,social isolation,tension,increased blood pressure,increased heart rate,tingling sensation,irritability,frustration,rage,feeling overwhelmed,Increased interpersonal conflicts,Inability to forgive others,Difficulty concentrating or staying focused,Cognitive overload or burnout,Poor judgment and choices,Forgetfulness and poor memory,hatred,unhappy"
            }]
        count_symp = 1
        for symptom in symptoms:
            symp_list = symptom.get('symptom_list').split(',')
            for symp_name in symp_list:
                symp = db.session.query(Symptom).filter(
                    Symptom.name == symp_name).first()
                if symp is None:
                    symp = Symptom(name=symp_name, id='SYM-'+str(count_symp))
                    count_symp += 1
                    db.session.add(symp)
                symp_iss = IssueSymptom(issue_id=symptom.get(
                    'issue_id'), symptom_id=symp.id)
                db.session.add(symp_iss)
                try:
                    db.session.commit()
                except sqlalchemy.exc.IntegrityError:
                    db.session.rollback()
    
    if len(db.session.query(Symptom).all()) == 0:
        # Init Treatments
        treatments = [
            {
                "treatment_details": "Focus on each breath as it moves in and out, and try to spend more time exhaling than inhaling.",
                "treatment_id": "TRT-00001",
                "issue_id": "IPI-001",
                "treatment_name": "Deep, slow breathing"
            },
            {
                "treatment_details": "Try tensing each part of the body for a count of 10, then releasing it.",
                "treatment_id": "TRT-00002",
                "issue_id": "IPI-001",
                "treatment_name": "Easing physical tension"
            },
            {
                "treatment_details": "Meditation is one example of a mindfulness technique, and these can help shift the mind away from anger during triggering situations, especially after consistent practice.",
                "treatment_id": "TRT-00003",
                "issue_id": "IPI-001",
                "treatment_name": "Mindfulness"
            },
            {
                "treatment_details": "Physical activity is a great way to use up excess adrenalin. A brisk run or walk or combat sports, such as boxing or martial arts, can be useful outlets for aggressive or confrontational feelings.",
                "treatment_id": "TRT-00004",
                "issue_id": "IPI-001",
                "treatment_name": "Exercise"
            },
            {
                "treatment_details": "It is not always possible to avoid triggers of stress. However, taking note of specific triggers can help a person to develop coping and management strategies, which may involve reducing exposure.",
                "treatment_id": "TRT-00005",
                "issue_id": "IPI-002",
                "treatment_name": "Identifying triggers"
            },
            {
                "treatment_details": "Physical activity increases the body’s production of endorphins, which are chemicals that boost the mood and reduce stress. Exercise can involve walking, cycling, running, working out, or playing sports.",
                "treatment_id": "TRT-00006",
                "issue_id": "IPI-002",
                "treatment_name": "Exercising regularly"
            },
            {
                "treatment_details": "People who practice this form of meditation use breathing and thought techniques to create an awareness of their body and surroundings. Research suggests that mindfulness can have a positive impact on stress, anxiety, and depression.",
                "treatment_id": "TRT-00007",
                "issue_id": "IPI-002",
                "treatment_name": "Trying mindfulness"
            },
            {
                "treatment_details": "Getting too little sleep or sleep of poor quality can contribute to stress. Try to get at least 7 hours every night, and set regular times for going to sleep and waking up. Avoid caffeine, eating, and intense physical activity in the hours before bed.",
                "treatment_id": "TRT-00008",
                "issue_id": "IPI-002",
                "treatment_name": "Improving sleep quality"
            },
            {
                "treatment_details": "Distraction techniques, such as dancing to energetic music, taking a relaxing shower, or building, fixing, writing, or drawing, can provide distance from the issue.",
                "treatment_id": "TRT-00009",
                "issue_id": "IPI-001",
                "treatment_name": "Create distractions"
            },
            {
                "treatment_details": "Develop new routines and rituals to celebrate special occasions and reward your new healthy behaviors.",
                "treatment_id": "TRT-00010",
                "issue_id": "IPI-003",
                "treatment_name": "Celebrate"
            },
            {
                "treatment_details": "It takes courage and persistence to overcome your bad habits—but it all starts with you, not someone else. Ask for help, seek some guidance, but take full responsibility for your happiness.",
                "treatment_id": "TRT-00011",
                "issue_id": "IPI-003",
                "treatment_name": "Be brave"
            },
            {
                "treatment_details": "Visualize what you want in the future and watch it materialize. Keep your vision sharp and clear.",
                "treatment_id": "TRT-00012",
                "issue_id": "IPI-003",
                "treatment_name": "Dream big"
            },
            {
                "treatment_details": "This can range from discussing practical solutions and possible causes to educating family members.",
                "treatment_id": "TRT-00013",
                "issue_id": "IPI-004",
                "treatment_name": "Support"
            },
            {
                "treatment_details": "Also known as talking therapy, some options include one-to-one counseling and cognitive behavioral therapy (CBT).",
                "treatment_id": "TRT-00014",
                "issue_id": "IPI-004",
                "treatment_name": "Psychotherapy"
            },
            {
                "treatment_details": "A doctor may prescribe antidepressants.",
                "treatment_id": "TRT-00015",
                "issue_id": "IPI-004",
                "treatment_name": "Drug treatment(Medication)"
            },
            {
                "treatment_details": "Aerobic exercise raises endorphin levels and stimulates the neurotransmitter norepinephrine, which is linked with mood. This may help relieve mild depression.",
                "treatment_id": "TRT-00016",
                "issue_id": "IPI-004",
                "treatment_name": "Exercise"
            },
            {
                "treatment_details": "Learning to manage stress can help limit potential triggers. Organize any upcoming pressures and deadlines, compile lists to make daunting tasks more manageable, and commit to taking time off from study or work.",
                "treatment_id": "TRT-00017",
                "issue_id": "IPI-006",
                "treatment_name": "Stress management"
            },
            {
                "treatment_details": "Simple activities can help soothe the mental and physical signs of anxiety. These techniques include meditation, deep breathing exercises, long baths, resting in the dark, and yoga.",
                "treatment_id": "TRT-00018",
                "issue_id": "IPI-006",
                "treatment_name": "Relaxation techniques"
            },
            {
                "treatment_details": "Talk with familiar people who are supportive, such as a family member or friend. Support group services may also be available in the local area and online.",
                "treatment_id": "TRT-00019",
                "issue_id": "IPI-006",
                "treatment_name": "Support network"
            },
            {
                "treatment_details": "Physical exertion can improve self-image and release chemicals in the brain that trigger positive feelings.",
                "treatment_id": "TRT-00020",
                "issue_id": "IPI-006",
                "treatment_name": "Exercise"
            },
            {
                "treatment_details": "Hope to limit distorted thinking and change the way people react to objects or situations that trigger anxiety.",
                "treatment_id": "TRT-00021",
                "issue_id": "IPI-006",
                "treatment_name": "psychotherapy"
            },
            {
                "treatment_details": "Medicines that might control some of the physical and mental symptoms include antidepressants, benzodiazepines, tricyclics, and beta-blockers.",
                "treatment_id": "TRT-00022",
                "issue_id": "IPI-006",
                "treatment_name": "Drug treatment(Medication)"
            },
            {
                "treatment_details": "Whether you are afraid because you havve failed in the past, or you are fearful of trying or overgeneralizing some other failure, remember that just because things did not work out before does not mean that has to be the outcome every time. Remember, every opportunity is a new beginning, a place to start again.",
                "treatment_id": "TRT-00023",
                "issue_id": "IPI-007",
                "treatment_name": "Change your view of fear"
            },
            {
                "treatment_details": "Give yourself a boundary. Set a timer for five minutes and give yourself that time to think, worry, and analyze. Once the timer goes off, spend 10 minutes with a pen and paper, writing down all the things that are worrying you, stressing you, or giving you anxiety. Let it rip. When the 10 minutes is up, throw the paper out and move on--preferably to something fun.",
                "treatment_id": "TRT-00024",
                "issue_id": "IPI-007",
                "treatment_name": "Put a timer to work"
            },
            {
                "treatment_details": "The fear that grounds overthinking is often based in feeling that you are not good enough--not smart enough or hardworking enough or dedicated enough. Once you have given an effort your best, accept it as such and know that, while success may depend in part on some things you cannot control, you have done what you could do.",
                "treatment_id": "TRT-00025",
                "issue_id": "IPI-007",
                "treatment_name": "Accept your best"
            },
            {
                "treatment_details": "You cannot have a regretful thought and a grateful thought at the same time, so why not spend the time positively? Every morning and every evening, make a list of what you are grateful for. Get a gratitude buddy and exchange lists so you have a witness to the good things that are around you",
                "treatment_id": "TRT-00026",
                "issue_id": "IPI-007",
                "treatment_name": "Be grateful"
            },
            {
                "treatment_details": "Simple things like taking a shower, brushing your hair, wearing clean clothes, eating right, and exercising regularly help you feel better about yourself. Studies also show that making your living space comfortable, clean and attractive also help improve your mood.",
                "treatment_id": "TRT-00027",
                "issue_id": "IPI-008",
                "treatment_name": "Take Care of Yourself"
            },
            {
                "treatment_details": "Donating, volunteering, and helping others that are less fortunate, not only helps take the focus off your own issues, but it also makes you feel good knowing you are helping others. In fact, studies show that doing more things in your life that you can be proud of increases your self-worth, which helps you feel better about your self.",
                "treatment_id": "TRT-00028",
                "issue_id": "IPI-008",
                "treatment_name": "Give Back"
            },
            {
                "treatment_details": "There are also steps that you can take to help cope with fear in day to day life. Such strategies focus on managing the physical, emotional, and behavioral effects of fear. Use stress management techniques such as deep breathing, progressive muscle relaxation, and visualization.",
                "treatment_id": "TRT-00029",
                "issue_id": "IPI-010",
                "treatment_name": "Coping"
            },
            {
                "treatment_details": "Having supportive people in your life can help you manage your feelings of fear.",
                "treatment_id": "TRT-00030",
                "issue_id": "IPI-010",
                "treatment_name": "Get social support"
            },
            {
                "treatment_details": "Flooding based on the premise that your phobia is a learned behavior and you need to unlearn it. With flooding, you are exposed to a vast quantity of the feared object or exposed to a feared situation for a prolonged amount of time in a safe, controlled environment until the fear diminishes. For instance, if you are afraid of planes, you would go on up in one anyway.",
                "treatment_id": "TRT-00031",
                "issue_id": "IPI-010",
                "treatment_name": "Flooding"
            },
            {
                "treatment_details": "While you cannot always prevent certain emotions, being mindful can help you manage them and replace negative thoughts with more helpful ones.",
                "treatment_id": "TRT-00032",
                "issue_id": "IPI-010",
                "treatment_name": "Practice mindfulness"
            },
            {
                "treatment_details": "A number of medications have proven effective depending on which symptoms present. Consult a doctor.",
                "treatment_id": "TRT-00033",
                "issue_id": "MI-002",
                "treatment_name": "Medication"
            },
            {
                "treatment_details": "There are a few measures for improving sleep habits, including adopting a predictable sleep-wake cycle to avoid sleep deprivation and avoiding alcohol.",
                "treatment_id": "TRT-00034",
                "issue_id": "MI-002",
                "treatment_name": "Lifestyle changes"
            },
            {
                "treatment_details": "No matter how bad your situation may seem, know that there are ways of dealing with the issues you face. Many people have experienced suicidal thoughts and survived, only to be very thankful later. There is a good chance that you’re going to live through your suicidal feelings, no matter how much pain you may be experiencing right now. Give yourself the time you need and don’t try to go it alone.",
                "treatment_id": "TRT-00035",
                "issue_id": "MI-003",
                "treatment_name": "Stay hopeful"
            },
            {
                "treatment_details": "You should never try to manage suicidal feelings on your own. Professional help and support from loved ones can make it easier to overcome any challenges that are causing suicidal thoughts. There are also numerous organizations and support groups that can help you cope with suicidal feelings. They may even help you recognize that suicide isn’t the right way to deal with stressful life events.",
                "treatment_id": "TRT-00036",
                "issue_id": "MI-003",
                "treatment_name": "Talk to someone"
            },
            {
                "treatment_details": "Avoiding stimulants that could act as triggers, such as caffeine, sugar, and loud, crowded social scenes / Exercising daily / Getting seven to eight hours of sleep each night / Regularly eating meals",
                "treatment_id": "TRT-00037",
                "issue_id": "MI-006",
                "treatment_name": "lifestyle changes"
            },
            {
                "treatment_details": "Antipsychotics (can reduce hypomania symptoms until lithium or valproic acid take full effect) / Benzodiazepines (anti-anxiety drugs)  / Lithium (a mood stabilizer with antidepressant effects) / Valproic acid (an anticonvulsant)",
                "treatment_id": "TRT-00038",
                "issue_id": "MI-006",
                "treatment_name": "mood stabilizers"
            },
            {
                "treatment_details": "Educate yourself / Keep a mood diary / Stay the treatment course / Ask for support",
                "treatment_id": "TRT-00039",
                "issue_id": "MI-006",
                "treatment_name": "copying with it"
            },
            {
                "treatment_details": "aripiprazole (Abilify) / asenapine (Saphris) / haloperidol / risperidone (Risperdal) / ziprasidone (Geodon)",
                "treatment_id": "TRT-00040",
                "issue_id": "MI-006",
                "treatment_name": "medications"
            },
            {
                "treatment_details": "anti-anxiety drugs or antipsychotic drugs can ease some of the symptoms. However, a person with paranoia may often refuse to take medication because they are afraid it will harm them.",
                "treatment_id": "TRT-00041",
                "issue_id": "MI-007",
                "treatment_name": "Medications"
            },
            {
                "treatment_details": "this can help the person to cope with their symptoms and may improve their ability to function. However, a person with paranoia is unlikely to talk openly and freely to a therapist, so progress can be extremely slow.",
                "treatment_id": "TRT-00042",
                "issue_id": "MI-007",
                "treatment_name": "Therapy"
            },
            {
                "treatment_details": "other treatments aim to improve the person’s ability to function socially. Options may include relaxation therapy, techniques to reduce anxiety, and behaviour modification.",
                "treatment_id": "TRT-00043",
                "issue_id": "MI-007",
                "treatment_name": "Coping skills"
            },
            {
                "treatment_details": "in severe cases, the person may need to stay in hospital until the condition causing paranoia stabilises.",
                "treatment_id": "TRT-00044",
                "issue_id": "MI-007",
                "treatment_name": "Hospital admission"
            },
            {
                "treatment_details": "incorporating more vegetables and fish into your diet, and reducing sugar intake / reducing stress and anxiety by exercising and stretching / creating and sticking to a regular sleeping schedule / drinking less water before bedtime / limiting your caffeine intake, especially in the late afternoon or evening / decreasing tobacco and alcohol use / eating smaller low carbohydrate meals before bedtime / maintaining a healthy weight based on your doctor’s recommendations",
                "treatment_id": "TRT-00045",
                "issue_id": "MI-002",
                "treatment_name": "Healthy Tips"
            },
            {
                "treatment_details": "Stopping or tapering drugs that may be contributing to involuntary repetitive movements can help. In rare cases, botulinum toxin, deep brain stimulation or medication can help.",
                "treatment_id": "TRT-00046",
                "issue_id": "MI-010",
                "treatment_name": "General"
            },
            {
                "treatment_details": "Causes drowsiness, calmness and dulled senses. Some types may become addictive.",
                "treatment_id": "TRT-00047",
                "issue_id": "MI-010",
                "treatment_name": "Sedative"
            },
            {
                "treatment_details": "Often, you will need to start taking medications to balance your moods right away.",
                "treatment_id": "TRT-00048",
                "issue_id": "MI-011",
                "treatment_name": "Medications"
            },
            {
                "treatment_details": "Bipolar disorder requires lifelong treatment with medications, even during periods when you feel better. People who skip maintenance treatment are at high risk of a relapse of symptoms or having minor mood changes turn into full-blown mania or depression.",
                "treatment_id": "TRT-00049",
                "issue_id": "MI-011",
                "treatment_name": "Continued treatment"
            },
            {
                "treatment_details": "Your doctor may recommend a day treatment program. These programs provide the support and counseling you need while you get symptoms under control.",
                "treatment_id": "TRT-00050",
                "issue_id": "MI-011",
                "treatment_name": "Day treatment programs"
            },
            {
                "treatment_details": "If you have problems with alcohol or drugs, youwill also need substance abuse treatment. Otherwise, it can be very difficult to manage bipolar disorder.",
                "treatment_id": "TRT-00051",
                "issue_id": "MI-011",
                "treatment_name": "Substance abuse treatment"
            },
            {
                "treatment_details": "Your doctor may recommend hospitalization if you are behaving dangerously, you feel suicidal or you become detached from reality (psychotic). Getting psychiatric treatment at a hospital can help keep you calm and safe and stabilize your mood, whether you are having a manic or major depressive episode.",
                "treatment_id": "TRT-00052",
                "issue_id": "MI-011",
                "treatment_name": "Hospitalization"
            },
            {
                "treatment_details": "talk therapy — is a fundamental treatment approach for borderline personality disorder.",
                "treatment_id": "TRT-00053",
                "issue_id": "MI-017",
                "treatment_name": "Psychotherapy"
            },
            {
                "treatment_details": "Although no drugs have been approved by the Food and Drug Administration specifically for the treatment of borderline personality disorder, certain medications may help with symptoms or co-occurring problems such as depression, impulsiveness, aggression or anxiety. Medications may include antidepressants, antipsychotics or mood-stabilizing drugs.",
                "treatment_id": "TRT-00054",
                "issue_id": "MI-017",
                "treatment_name": "Medications"
            },
            {
                "treatment_details": "At times, you may need more-intense treatment in a psychiatric hospital or clinic. Hospitalization may also keep you safe from self-injury or address suicidal thoughts or behaviors.",
                "treatment_id": "TRT-00055",
                "issue_id": "MI-017",
                "treatment_name": "Hospitalization"
            },
            {
                "treatment_details": "Learning to manage your emotions, thoughts and behaviors takes time. Most people improve considerably, but you may always struggle with some symptoms of borderline personality disorder. You may experience times when your symptoms are better or worse. But treatment can improve your ability to function and help you feel better about yourself.",
                "treatment_id": "TRT-00056",
                "issue_id": "MI-017",
                "treatment_name": "Recovery takes time"
            },
            {
                "treatment_details": "medications are called antidepressants, they are effective in treating anxiety disorders such as OCD",
                "treatment_id": "TRT-00057",
                "issue_id": "MI-018",
                "treatment_name": "Medication"
            },
            {
                "treatment_details": "The two main types of psychological therapy for OCD are cognitive-behavioral therapy (CBT) and a type of behavioral treatment called exposure and response prevention (ERP) therapy. Over two-thirds of people who complete either form of therapy for OCD notice a substantial decrease in the frequency and severity of their symptoms.",
                "treatment_id": "TRT-00058",
                "issue_id": "MI-018",
                "treatment_name": "Psychological Therapy"
            },
            {
                "treatment_details": "Repetitive transcranial magnetic stimulation, or rTMS, has also received considerable attention as a possible alternative treatment to reduce OCD symptoms. However, to date, the evidence has been mixed with respect to whether rTMS is an effective treatment.",
                "treatment_id": "TRT-00059",
                "issue_id": "MI-018",
                "treatment_name": "Experimental Treatments"
            },
            {
                "treatment_details": "Although treatment for OCD usually entails consulting with a qualified mental health professional, there are a number of OCD self-help strategies that you can start using right now to help you cope with your OCD symptoms.",
                "treatment_id": "TRT-00060",
                "issue_id": "MI-018",
                "treatment_name": "Self-Help Strategies"
            },
            {
                "treatment_details": "Teaching you skills to address your symptoms / Helping you think better about yourself, others and the world / Learning ways to cope if any symptoms arise again / Treating other problems often related to traumatic experiences, such as depression, anxiety, or misuse of alcohol or drugs",
                "treatment_id": "TRT-00061",
                "issue_id": "MI-019",
                "treatment_name": "improve your symptoms"
            },
            {
                "treatment_details": "Several types of psychotherapy, also called talk therapy, may be used to treat children and adults with PTSD",
                "treatment_id": "TRT-00062",
                "issue_id": "MI-019",
                "treatment_name": "Psychotherapy"
            },
            {
                "treatment_details": "Several types of medications can help improve symptoms of PTSD - Antidepressants, Anti-anxiety medications, Prazosin",
                "treatment_id": "TRT-00063",
                "issue_id": "MI-019",
                "treatment_name": "Medications"
            },
            {
                "treatment_details": "The two main types of medications used to treat ADHD are stimulants and nonstimulants. Central nervous system (CNS) stimulants are the most commonly prescribed ADHD medications. These drugs work by increasing the amounts of the brain chemicals dopamine and norepinephrine.",
                "treatment_id": "TRT-00064",
                "issue_id": "MI-023",
                "treatment_name": "ADHD medication"
            },
            {
                "treatment_details": "eat a healthy, balanced diet / get at least 60 minutes of physical activity per day / get plenty of sleep / limit daily screen time from phones, computers, and TV",
                "treatment_id": "TRT-00065",
                "issue_id": "MI-023",
                "treatment_name": "Natural remedies"
            },
            {
                "treatment_details": "The disorder needs to be diagnosed by a professional. Treatment involves talk therapy.",
                "treatment_id": "TRT-00066",
                "issue_id": "MI-024",
                "treatment_name": "Therapy"
            },
            {
                "treatment_details": "Types of therapy include psychotherapy, or talk therapy. With talk therapy, you or your child will discuss how ADHD affects your life and ways to help you manage it. Another therapy type is behavioral therapy.",
                "treatment_id": "TRT-00067",
                "issue_id": "MI-023",
                "treatment_name": "behavioral therapies"
            },
            {
                "treatment_details": "Psychotherapy, also called talk therapy, is sometimes used to treat antisocial personality disorder. Therapy may include, for example, anger and violence management, treatment for alcohol or substance misuse, and treatment for other mental health conditions. But psychotherapy is not always effective, especially if symptoms are severe and the person cannot admit that he or she contributes to serious problems.",
                "treatment_id": "TRT-00068",
                "issue_id": "MI-025",
                "treatment_name": "Psychotherapy"
            },
            {
                "treatment_details": "There are no medications specifically approved by the Food and Drug Administration to treat antisocial personality disorder. Doctors may prescribe medications for conditions sometimes associated with antisocial personality disorder, such as anxiety or depression, or for symptoms of aggression. Certain drugs are usually prescribed cautiously because they have the potential for misuse.",
                "treatment_id": "TRT-00069",
                "issue_id": "MI-025",
                "treatment_name": "Medications"
            },
            {
                "treatment_details": "It can help to express anger in a way that limits harm to others, such as tearing newspaper, crushing ice cubes over a sink, or punching or screaming into a pillow.",
                "treatment_id": "TRT-00070",
                "issue_id": "IPI-001",
                "treatment_name": "Find alternative channels for anger"
            },
            {
                "treatment_details": " These indications can vary, but if a person can recognize their own signals of stress, they will be better able to manage them.",
                "treatment_id": "TRT-00071",
                "issue_id": "IPI-002",
                "treatment_name": "Understanding the signs and symptoms"
            },
            {
                "treatment_details": " They can provide emotional support and the motivation to take action.",
                "treatment_id": "TRT-00072",
                "issue_id": "IPI-002",
                "treatment_name": "Speaking to friends and family"
            },
            {
                "treatment_details": "People talk to people with dogs.",
                "treatment_id": "TRT-00073",
                "issue_id": "IPI-003",
                "treatment_name": "Borrow or adopt a dog and go walking"
            },
            {
                "treatment_details": "They have plenty of wisdom, time, and advice that they can share. By listening, you are also validating them as well as yourself.",
                "treatment_id": "TRT-00074",
                "issue_id": "IPI-003",
                "treatment_name": "Talk to senior citizens"
            },
            {
                "treatment_details": "It may be difficult for you, but don’t give up. Keep going but start with the easiest options first.",
                "treatment_id": "TRT-00075",
                "issue_id": "IPI-003",
                "treatment_name": "Expect it to be challenging"
            },
            {
                "treatment_details": "Perhaps there is some bitterness, resentment, or guilt that you are carrying around. It is time to forgive yourself and others so that you have the best chance possible to connect with yourself and others.",
                "treatment_id": "TRT-00076",
                "issue_id": "IPI-003",
                "treatment_name": "Find out why you feel lonely"
            },
            {
                "treatment_details": "Before you can begin to address or cope with your habit of overthinking, you need to learn to be aware of it when it is happening. Any time you find yourself doubting or feeling stressed or anxious, step back and look at the situation and how you are responding. In that moment of awareness is the seed of the change you want to make.",
                "treatment_id": "TRT-00077",
                "issue_id": "IPI-007",
                "treatment_name": "Awareness is the beginning of change"
            },
            {
                "treatment_details": "Sometimes it is helpful to have a way to distract yourself with happy, positive, healthy alternatives. Things like mediation, dancing, exercise, learning an instrument, knitting, drawing, and painting can distance you from the issues enough to shut down the overanalysis.",
                "treatment_id": "TRT-00078",
                "issue_id": "IPI-007",
                "treatment_name": "Distract yourself into happiness"
            },
            {
                "treatment_details": "It is always easy to make things bigger and more negative than they need to be. The next time you catch yourself making a mountain out of a molehill, ask yourself how much it will matter in five years. Or, for that matter, next month. Just this simple question, changing up the time frame, can help shut down overthinking.",
                "treatment_id": "TRT-00079",
                "issue_id": "IPI-007",
                "treatment_name": "Put things into perspective"
            },
            {
                "treatment_details": "This is a big one. For all of us who are waiting for perfection, we can stop waiting right now. Being ambitious is great but aiming for perfection is unrealistic, impractical, and debilitating. The moment you start thinking \"This needs to be perfect\" is the moment you need to remind yourself, \"Waiting for perfect is never as smart as making progress.\"",
                "treatment_id": "TRT-00080",
                "issue_id": "IPI-007",
                "treatment_name": "Stop waiting for perfection"
            },
            {
                "treatment_details": "No one can predict the future; all we have is now. If you spend the present moment worrying about the future, you are robbing yourself of your time now. Spending time on the future is simply not productive. Spend that time instead on things that give you joy.",
                "treatment_id": "TRT-00081",
                "issue_id": "IPI-007",
                "treatment_name": "Realize you cannot predict the future"
            },
            {
                "treatment_details": "choose to become aware of and acknowledge where you need change and then put forth the effort to improve it. You can even enlist a good friend or relative for support.",
                "treatment_id": "TRT-00082",
                "issue_id": "IPI-008",
                "treatment_name": "Acknowledge Where You Need Change"
            },
            {
                "treatment_details": "Psychotherapists warn that comparisons only lead to a negative self-image, which can lead to poor self-esteem, stress, and anxiety that in turn can ruin your work, relationships, and physical and mental health.",
                "treatment_id": "TRT-00083",
                "issue_id": "IPI-008",
                "treatment_name": "Dont Compare Yourself to Others"
            },
            {
                "treatment_details": "repeat positive affirmations that you want to believe about yourself daily to help get you back on the right track to a time before you had low-self esteem.",
                "treatment_id": "TRT-00084",
                "issue_id": "IPI-008",
                "treatment_name": "Repeat Positive Affirmations"
            },
            {
                "treatment_details": "Speaking about symptoms with a trusted friend, family member, or mental health professional is a significant first step.  Opening up about their experience can also help an individual to identify the source of their distress.",
                "treatment_id": "TRT-00085",
                "issue_id": "IPI-010",
                "treatment_name": "Talk about it"
            },
            {
                "treatment_details": "Identifying with a personality type may help when working to manage symptoms.",
                "treatment_id": "TRT-00086",
                "issue_id": "IPI-010",
                "treatment_name": "Get educated"
            },
            {
                "treatment_details": "Negative thoughts play a big role in the impostor cycle. Challenging those thoughts is a key step toward overcoming symptoms.",
                "treatment_id": "TRT-00087",
                "issue_id": "IPI-010",
                "treatment_name": "Challenge negative thoughts"
            },
            {
                "treatment_details": "With systematic desensitization, you are gradually led through a series of exposure situations. For example, if you have a fear of snakes, you may spend the first session with your therapist talking about snakes. Slowly, over subsequent sessions, your therapist would lead you through looking at pictures of snakes, playing with toy snakes, and eventually handling a live snake.",
                "treatment_id": "TRT-00088",
                "issue_id": "IPI-010",
                "treatment_name": "Systematic Desensitization"
            },
            {
                "treatment_details": "The mind and body are connected. When you feel healthy physically, you’ll be better able to cope emotionally. Combat stress and fatigue by getting enough sleep, eating right, and exercising. Don’t use alcohol or drugs to numb the pain of grief or lift your mood artificially.",
                "treatment_id": "TRT-00089",
                "issue_id": "IPI-012",
                "treatment_name": "Look after your physical health"
            },
            {
                "treatment_details": "Psychotherapy: Cognitive behavioral therapy (CBT) may be used to address thought and behavior patterns that contribute to addictions. Other therapies that might be used including contingency management, family therapy, and group therapy.",
                "treatment_id": "TRT-00090",
                "issue_id": "IPI-005",
                "treatment_name": "behavioral therapy and counseling"
            },
            {
                "treatment_details": "This may include medications to help treat craving and withdrawal symptoms as well as other drugs to treat underlying mental disorders such as anxiety or depression.",
                "treatment_id": "TRT-00091",
                "issue_id": "IPI-005",
                "treatment_name": "medication and drug-based treatment"
            },
            {
                "treatment_details": "In some cases, people may need to be hospitalized in order to treat potentially serious complications while they detox from a substance.",
                "treatment_id": "TRT-00092",
                "issue_id": "IPI-005",
                "treatment_name": "Hospitalization"
            },
            {
                "treatment_details": "In-person and online support groups can be a great resource for education and social support as people learn new ways to cope during recovery.",
                "treatment_id": "TRT-00093",
                "issue_id": "IPI-005",
                "treatment_name": "Support groups and self-help"
            },
            {
                "treatment_details": "Replace them with healthier ones. For example, if you have a rule forbidding all desserts, change it into a less rigid guideline such as, “I won’t eat dessert every day.” You won’t gain weight by enjoying an occasional ice cream or cookie.",
                "treatment_id": "TRT-00094",
                "issue_id": "MI-001",
                "treatment_name": "Let go of rigid eating rules"
            },
            {
                "treatment_details": "The more you restrict food, the more likely it is that you’ll become preoccupied, and even obsessed, with it. So instead of focusing on what you “shouldn’t” eat, focus on nutritious foods that will energize you and make your body strong. Think of food as fuel for your body. Your body knows when the tank is low, so listen to it. Eat when you’re truly hungry, then stop when you’re full.",
                "treatment_id": "TRT-00095",
                "issue_id": "MI-001",
                "treatment_name": "Don’t diet"
            },
            {
                "treatment_details": "You may be used to skipping meals or fasting for long stretches. But when you starve yourself, food becomes all you think about. To avoid this preoccupation, try to eat every three hours. Plan ahead for meals and snacks, and don’t skip!",
                "treatment_id": "TRT-00096",
                "issue_id": "MI-001",
                "treatment_name": "Stick to a regular eating schedule"
            },
            {
                "treatment_details": "If you have an eating disorder, you’ve learned to ignore your body’s hunger and fullness signals. You may not even recognize them anymore. The goal is to get back in touch with these internal cues, so you can eat based on your physiological needs, not your emotions.",
                "treatment_id": "TRT-00097",
                "issue_id": "MI-001",
                "treatment_name": "Learn to listen to your body"
            },
            {
                "treatment_details": "Remember that problems are temporary, but suicide is permanent. Taking your own life is never the right solution to any challenge you may be facing. Give yourself time for the circumstances to change and for the pain to subside. In the meantime, you should take the following steps when you’re having suicidal thoughts.",
                "treatment_id": "TRT-00098",
                "issue_id": "MI-003",
                "treatment_name": "Coping with Suicidal Thoughts"
            },
            {
                "treatment_details": "Some anti-depressant medications can increase the risk of having suicidal thoughts, especially when you first start taking them. You should never stop taking your medications or change your dosage unless your doctor tells you to do so. Your suicidal feelings may become worse if you suddenly stop taking your medications. You may also experience withdrawal symptoms. If you’re experiencing negative side effects from the medication you’re currently taking, speak with your doctor about other options.",
                "treatment_id": "TRT-00099",
                "issue_id": "MI-003",
                "treatment_name": "Take medications as directed"
            },
            {
                "treatment_details": "The older, first generation of antipsychotics are known as typical antipsychotics. They can be a very effective treatment but may have harsher side effects, such as tardive dyskinesia and extrapyramidal side effects.",
                "treatment_id": "TRT-00100",
                "issue_id": "MI-008",
                "treatment_name": "Typical Antipsychotics"
            },
            {
                "treatment_details": "The newer, second-generation antipsychotics are called atypical antipsychotics and tend to have a lower risk for tardive dyskinesia and other movement disorders.",
                "treatment_id": "TRT-00101",
                "issue_id": "MI-008",
                "treatment_name": "Atypical Antipsychotics"
            },
            {
                "treatment_details": "may be useful for dealing with cognitive symptoms of conditions such as schizophrenia and psychotic disorders. Psychotherapy can also be useful when people also have comorbid conditions such as anxiety or mood disorders.",
                "treatment_id": "TRT-00102",
                "issue_id": "MI-008",
                "treatment_name": "Psychotherapy Psychotherapy"
            },
            {
                "treatment_details": "If you are experiencing symptoms of psychosis, it is important to seek help immediately / Find social support / Understand your triggers / Have a plan",
                "treatment_id": "TRT-00103",
                "issue_id": "MI-008",
                "treatment_name": "Coping with it"
            },
            {
                "treatment_details": "It may be tempting to turn to illegal drugs or alcohol during challenging times. However, doing so can make suicidal thoughts worse. It’s critical to avoid these substances when you’re feeling hopeless or thinking about suicide.",
                "treatment_id": "TRT-00104",
                "issue_id": "MI-003",
                "treatment_name": "Avoid drugs and alcohol"
            },
            {
                "treatment_details": "Work with your doctor or therapist to learn about the possible triggers for your suicidal thoughts. This will help you recognize the signs of danger early and decide what steps to take ahead of time. It’s also helpful to tell family members and friends about the warning signs so they know when you may need help.",
                "treatment_id": "TRT-00105",
                "issue_id": "MI-003",
                "treatment_name": "Pay attention to warning signs"
            },
            {
                "treatment_details": "Reduces likelihood of developing or furthering complications related to certain types of psychiatric medications.",
                "treatment_id": "TRT-00106",
                "issue_id": "MI-010",
                "treatment_name": "Discontinue/taper antipsychotic drugs"
            },
            {
                "treatment_details": "It is hard work, and it is normal to have some setbacks over time. But treatment can help you feel better about yourself, improve your motivation and reduce your hoarding.",
                "treatment_id": "TRT-00107",
                "issue_id": "MI-012",
                "treatment_name": "Stick to your treatment plan"
            },
            {
                "treatment_details": "Local resources, professional organizers and loved ones can work with you to make decisions about how best to organize and unclutter your home and to stay safe and healthy. It may take time to get back to a safe home environment, and help is often needed to maintain organization around the home.",
                "treatment_id": "TRT-00108",
                "issue_id": "MI-012",
                "treatment_name": "Accept assistance"
            },
            {
                "treatment_details": "Hoarding can lead to isolation and loneliness, which in turn can lead to more hoarding. If you donot want visitors in your house, try to get out to visit friends and family. Support groups for people with hoarding disorder can let you know that you are not alone and help you learn about your behavior and resources.",
                "treatment_id": "TRT-00109",
                "issue_id": "MI-012",
                "treatment_name": "Reach out to others"
            },
            {
                "treatment_details": "Remind yourself that you donot have to live in chaos and distress — that you deserve better. Focus on your goals and what you stand to gain by reducing clutter in your home.",
                "treatment_id": "TRT-00110",
                "issue_id": "MI-012",
                "treatment_name": "Look out for yourself"
            },
            {
                "treatment_details": "With a professionals help, you can tackle one area at a time. Small wins like this can lead to big wins.",
                "treatment_id": "TRT-00111",
                "issue_id": "MI-012",
                "treatment_name": "Take small steps"
            },
            {
                "treatment_details": "If the number of pets you have has grown beyond your ability to care for them properly, remind yourself that they deserve to live healthy and happy lives — and thats not possible if you cant provide them with proper nutrition, sanitation and veterinary care.",
                "treatment_id": "TRT-00112",
                "issue_id": "MI-012",
                "treatment_name": "Do what is best for your pets"
            },
            {
                "treatment_details": "In groups or one-on-one sessions, therapists teach your child how to interact with others and express themselves in more appropriate ways. Social skills are often best learned by modeling after typical behavior.",
                "treatment_id": "TRT-00113",
                "issue_id": "MI-027",
                "treatment_name": "Social skills training"
            },
            {
                "treatment_details": "This helps improve your kids communication skills. For example, hell learn how to use a normal up-and-down pattern when he speaks rather than a flat tone. He will also get lessons on how to keep up a two-way conversation and understand social cues like hand gestures and eye contact.",
                "treatment_id": "TRT-00114",
                "issue_id": "MI-027",
                "treatment_name": "Speech-language therapy"
            },
            {
                "treatment_details": "It helps your child change his way of thinking, so he can better control his emotions and repetitive behaviors. He will be able to get a handle on things like outbursts, meltdowns, and obsessions.",
                "treatment_id": "TRT-00115",
                "issue_id": "MI-027",
                "treatment_name": "Cognitive behavioral therapy (CBT)"
            },
            {
                "treatment_details": "You will learn many of the same techniques your child is taught so you can work on social skills with him at home. Some families also see a counselor to help them deal with the challenges of living with someone with Aspergers.",
                "treatment_id": "TRT-00116",
                "issue_id": "MI-027",
                "treatment_name": "Parent education and training"
            },
            {
                "treatment_details": "Get rid of any firearms, knives, or dangerous medications if you worry that you might act on suicidal thoughts.",
                "treatment_id": "TRT-00117",
                "issue_id": "MI-003",
                "treatment_name": "Eliminate access to lethal methods of suicide"
            },
            {
                "treatment_details": "If you have possessions piled in your tub or shower, resolve to move them so that you can bathe.",
                "treatment_id": "TRT-00118",
                "issue_id": "MI-012",
                "treatment_name": "Try to keep up personal hygiene and bathing"
            },
            {
                "treatment_details": "If you cant use your stove or reach your refrigerator, you may not be eating properly. Try to clear those areas so that you can prepare nutritious meals.",
                "treatment_id": "TRT-00119",
                "issue_id": "MI-012",
                "treatment_name": "Make sure you are getting proper nutrition"
            },
            {
                "treatment_details": "Make a list of the negative thoughts that might be cycling as a result of anxiety, and write down another list next to it containing positive, believable thoughts to replace them. Creating a mental image of successfully facing and conquering a specific fear can also provide benefits if anxiety symptoms relate to a specific cause, such as in a phobia.",
                "treatment_id": "TRT-00120",
                "issue_id": "IPI-006",
                "treatment_name": "Exercises to replace negative thoughts with positive ones"
            },
            {
                "treatment_details": "Meet like-minded people who share something that you also love. They will make time for you; other people already have full calendars.",
                "treatment_id": "TRT-00121",
                "issue_id": "IPI-003",
                "treatment_name": "Connect through your sports, hobbies, passions or interests"
            },
            {
                "treatment_details": "In many cases, overthinking is caused by a single emotion: fear. When you focus on all the negative things that might happen, it is easy to become paralyzed. Next time you sense that you starting to spiral in that direction, stop. Visualize all the things that can go right and keep those thoughts present and up front.",
                "treatment_id": "TRT-00122",
                "issue_id": "IPI-007",
                "treatment_name": "Donot think of what can go wrong, but what can go right"
            },
            {
                "treatment_details": "to help build your confidence, try surrounding yourself with positive, healthy people who acknowledge and reinforce your positive attributes as well as your contributions and who genuinely support you",
                "treatment_id": "TRT-00123",
                "issue_id": "IPI-008",
                "treatment_name": "Surround Yourself with the Right People"
            },
            {
                "treatment_details": "spend time alone and take time to get to know yourself, which will allow you to discover where you are unique, special, and worthy, which will help you gain a better appreciation of yourself. You can also try making a list of your achievements and strengths to remind yourself of your feats, and then review it whenever you lack self-esteem and need to feel better about yourself.",
                "treatment_id": "TRT-00124",
                "issue_id": "IPI-008",
                "treatment_name": "Get to Know Yourself/Become Your Own Best Friend"
            },
            {
                "treatment_details": "It is also important to celebrate successes and acknowledge which skills contributed to positive outcomes.",
                "treatment_id": "TRT-00125",
                "issue_id": "IPI-010",
                "treatment_name": "Document accomplishments and celebrate successes"
            },
            {
                "treatment_details": "Accepting oneself, flaws and all, is an important part of having healthy self-esteem and self-worth. Nobody is perfect, and mistakes are an inevitable part of life.Learning to accept that things sometimes go wrong can increase resilience and happiness.",
                "treatment_id": "TRT-00126",
                "issue_id": "IPI-010",
                "treatment_name": "Accept that perfectionism is impossible"
            },
            {
                "treatment_details": "Trying to avoid feelings of sadness and loss only prolongs the grieving process. Unresolved grief can also lead to complications such as depression, anxiety, substance abuse, and health problems.",
                "treatment_id": "TRT-00127",
                "issue_id": "IPI-012",
                "treatment_name": "Face your feelings. You have to acknowledge the pain"
            },
            {
                "treatment_details": "Be prepared for an emotional wallop, and know that it’s completely normal. If you’re sharing a holiday or lifecycle event with other relatives, talk to them ahead of time about their expectations and agree on strategies to honor the person you loved.",
                "treatment_id": "TRT-00128",
                "issue_id": "IPI-012",
                "treatment_name": "Plan ahead for grief riggers memories and feelings"
            },
            {
                "treatment_details": "Write about your loss in a journal If you’ve lost a loved one, write a letter saying the things you never got to say; make a scrapbook or photo album celebrating the person’s life; or get involved in a cause or organization that was important to your loved one.",
                "treatment_id": "TRT-00129",
                "issue_id": "IPI-012",
                "treatment_name": "Express your feelings in a tangible or creative way"
            },
            {
                "treatment_details": "There’s comfort in routine and getting back to the activities that bring you joy and connect you closer to others can help you come to terms with your loss and aid the grieving process.",
                "treatment_id": "TRT-00130",
                "issue_id": "IPI-012",
                "treatment_name": "Try to maintain your hobbies and interests"
            },
            {
                "treatment_details": "Your grief is your own, and no one else can tell you when it’s time to “move on” or “get over it.” Let yourself feel whatever you feel without embarrassment or judgment. It’s okay to be angry, to yell at the heavens, to cry or not to cry. It’s also okay to laugh, to find moments of joy, and to let go when you’re ready.",
                "treatment_id": "TRT-00131",
                "issue_id": "IPI-012",
                "treatment_name": "Dont let anyone tell you how to feel, and dont tell yourself how to feel either"
            }
        ]
        for treatment in treatments:
            treat = Symptom(id=treatment.get('treatment_id'), name=treatment.get(
                'treatment_name'), detail=treatment.get('treatment_details'), issue_id=treatment.get('issue_id'))
            db.session.add(treat)

    if len(db.session.query(PollCategory).all()) == 0:
        # Poll Category
        poll_categories = ['Local', 'Health', 'Politics', 'Human rights', 'Economic justice', 'Animals', "Women's right",
                        'Environment', 'Family', 'Criminal justice', 'Entertainment', 'Immigration', 'Food', 'Education', 'Other']
        for category in poll_categories:
            cat = PollCategory(name=category)
            db.session.add(cat)

    if len(db.session.query(PersonalityCategoryAttribute).all()) == 0:
        # Personality Category Data
        personality_category_data = {
            'analyst': {
                'Socially Selective': ['They don’t necessarily care about befriending everyone they meet,', 'they’re good at shutting down unwanted conversations', 'They may seem rude, unapproachable, or antisocial', 'They won’t feel socially fulfilled by spending time with anyone', 'They want to surround themselves with people who really get them'],
                'Thinker, not Robot': ['They are known for their love of rationality', 'aim to make decisions with their heads rather than their hearts', 'Their intuitive personality trait energizes their imaginations', 'These types often love ideas and speculation more than the realities of follow-through', 'They may forget that they actually need to test their ideas in the real world'],
                'Independent Minds': ['They have little patience for following in others’ footsteps', 'They are questioners, reluctant to take anything on faith', 'They tend to hold themselves to high standards, and they often hold the people around them to these high standards as well', 'They tend to care a great deal about learning and professional success'],
                'Problem Solving': ['A core strength of Analysts is their faith in their problem-solving abilities', 'They tend to express the highest intellectual self-confidence', 'They balance their intellectual self-assurance with their innate curiosity, they can find success and even enjoyment in the face of challenges both large and small'],
                'Driven by Curiosity': ['Analysts are innately curious', 'This helps them to ensure that their ideas are workable, rather than just clever', 'They have a strong drive to learn', 'They are also relentless self-improvers', 'They push the boundaries of what’s possible – no matter what anyone else may think', 'They want to find out things for themselves rather than accept received wisdom']
            },
            'diplomats': {
                'Longing for Connection': ['They prioritize being kind and generous, and in general, they’d rather cooperate than compete', 'They aim to understand themselves and others', 'They can use these insights to influence the people around them', 'They are sensitive to other people’s feelings', 'It can almost seem as if their hearts and minds resonate with other people’s emotions'],
                'Striving for Change': ['Diplomats have a deep belief in the ideals of humanism – altruism, compassion, and understanding', 'They are hyper-sensitive to wrongdoing', 'Diplomats are motivated by principles rather than practicality', 'They may have trouble enacting plans that are pragmatic rather than passion-driven', 'They often learn to balance these necessary tasks with the big-picture thinking they enjoy'],
                'A Higher Purpose': ['Diplomats can range from quietly caring to brightly gregarious', 'Their open hearts can make them vulnerable when others are inconsiderate', 'They are passionately inspired by many creative pursuits', 'They care about serving the greater good', 'Activism, spirituality, healing, and volunteering are common interests'],
                'The Need to Belong': ['Relationships – and not just any type of relationship, but rather real, meaningful bonds - matter so much to them', 'A central challenge of their lives is to balance their need for authenticity with their need to belong', 'For Diplomats, an important part of self-development is learning to be real – even if they fear that doing so won’t make them popular'],
                'Time to Leap': ['They can fall into the trap of thinking they’ve leapt when they’re actually still perched at the ledge', 'They have such active mental lives and imaginations', 'Diplomats tend to have a deep intuitive sense of what is right for them', 'They find that by tuning into this wisdom – and honoring it – they can find satisfaction and meaning in their everyday lives, no matter what challenges arise along the way'],
                'To Success': ['Diplomats don’t have their own type of ambition', 'They  want to make a lasting difference in the world – which is no small feat', 'They may feel as if they’re constantly striving toward ideals and expectations that they’ll never meet', 'They consciously compare themselves to others either often or very often', 'By releasing these comparisons, Diplomats can free themselves to do things their own way, in their own time']
            },
            'sentinels': {
                'Character and Competence': ['They feel comfortable with who they are, and they take pride in their good character and their competence', 'They seek order, security, and stability, and they tend to work hard to maintain their way of things', 'Careful and consistent, Sentinel personalities tend to be self-motivated', 'They work hard and aim never to let anyone down, and they expect other people to embrace this same ethic as well'],
                'Due Diligence': ['Sentinels have a core of principles that they bring to their academic and professional pursuit', 'The result is that Sentinels tend to work hard, striving to meet deadlines, and generally get things done', 'Sentinels stand out for their ability to stick with their work until it’s done – even if the work is tedious or rote', 'Productivity is a bit of a superpower – and they get great satisfaction from exercising their ability to get things done'],
                'Guidance and Wisdom': ['Sentinels want to offer stability and wisdom to others', 'Sentinels feel bolstered by having reliable people in their lives, and they make sure they hold up their end of the bargain', 'It can be difficult for Sentinel personalities to accept people who lack their conscientiousness', 'They often serve as engaged and caring mentors to those who wish to grow in that direction'],
                'Steady Progress': ['Sentinels are hardly unimaginative', 'They simply take inspiration from the past rather than the future', 'They remain loyal to established best practices and traditions', 'Sentinel personalities thrive in environments that have clear hierarchies and rules', 'They gain great satisfaction from guiding a well-functioning group'],
                'Love and Care': ['They are more likely fall in love easily', 'Sentinels often show their love in practical ways', 'Sentinels wouldn’t mind being recognized for the ways they help others, but these personalities rarely demand attention', 'They may not be obvious with their feelings, but Sentinels do care and care deeply'],
                'Planning Ahead': ['Sentinels know the value of a well-made plan', 'Sentinels aren’t afraid to think up every contingency that might arise', 'Sentinels can learn to distinguish between when they should stick with their plans and when they’d do well to change course', 'They can press through even the most challenging of circumstances, bringing together determination and adaptability']
            },
            'explorers': {
                'On the Fly': ['They tends to be self-reliant and quick-thinking', 'They don’t mind handling uncertain situations', 'Explorers’ flexibility helps them to adapt to the moment, even if they don’t feel particularly prepared', 'They prefer workability and usefulness to perfection', 'They enjoy learning different tools and techniques, from rotary saws to sheet music to emergency response strategies'],
                'Living for Change': ['Explorers can change their minds with minimal regret or second-guessing', 'They dislike monotony, and they may stray from their obligations in order to try new things', 'They enjoy being free of obligations, where they can indulge themselves or their interests on their own time', 'They design and build their own dream house, but end up procrastinating on simple repairs after a few years'],
                'Social Ingenuity': ['Their spontaneity draws them to appealing strangers and interesting experiences', 'Explorers enjoy being on the leading edge of things', ' Many Explorer personalities enjoy sharing these findings with others, and they take pride in introducing their friends and loved ones to the latest and greatest things', 'The time spent with Explorers is almost never boring or repetitive'],
                'Relationship': ['Explorer personality types have a reputation for constantly being on the move – and some people might wonder whether this restlessness applies to their romantic relationships as well', 'The early phases of a relationship are energizing – full of new experiences and fresh discoveries', 'Explorers are slightly more likely than average to say that intimate relationships have increased their maturity more than anything else'],
                'Doing the Work': ['Explorers are highly spontaneous, connecting with their environment', 'Explorer personalities often find themselves forced to sit through classes that just don’t excite them', 'When they’re working on something they’re passionate about, they can move heaven and earth', 'Explorers’ ability to balance work with fun can help them avoid burnout'],
                'The Power of Risk': ['Explorers say they take risks simply for the fun of it', 'As long as they temper this trait with a degree of self-control, comfort with risk can be one of Explorers’ greatest strengths', 'It can motivate them to open up in their relationships and empower them to seek out new academic and professional opportunities.', 'Explorers can use their own brand of bravery to free themselves from conventionality and create lives that work for them']
            }
        }
        for name in personality_category_data:
            category = db.session.query(PersonalityCategory).filter(
                db.func.lower(PersonalityCategory.name) == name.lower()).first()
            for attr in personality_category_data[name]:
                attribute = PersonalityCategoryAttribute(
                    category_id=category.id, name=attr, details=personality_category_data[name][attr])
                db.session.add(attribute)

    if len(db.session.query(IssuePersonality).all()) == 0:
        # Issue Personality Relationship
        issue_personality = [
            {
                "issue_id": "IPI-007",
                "ratings": 0,
                "type": "INTJ"
            },
            {
                "issue_id": "IPI-002",
                "ratings": 0,
                "type": "INTJ"
            },
            {
                "issue_id": "MI-008",
                "ratings": 0,
                "type": "INTJ"
            },
            {
                "issue_id": "MI-028",
                "ratings": 0,
                "type": "INTJ"
            },
            {
                "issue_id": "MI-027",
                "ratings": 0,
                "type": "INTJ"
            },
            {
                "issue_id": "MI-029",
                "ratings": 0,
                "type": "INTJ"
            },
            {
                "issue_id": "MI-011",
                "ratings": 0,
                "type": "INTJ"
            },
            {
                "issue_id": "MI-006",
                "ratings": 0,
                "type": "INTJ"
            },
            {
                "issue_id": "HI-001",
                "ratings": 0,
                "type": "INTJ"
            },
            {
                "issue_id": "IPI-006",
                "ratings": 0,
                "type": "INTJ"
            },
            {
                "issue_id": "IPI-004",
                "ratings": 0,
                "type": "INTJ"
            },
            {
                "issue_id": "MI-001",
                "ratings": 0,
                "type": "INTJ"
            },
            {
                "issue_id": "MI-018",
                "ratings": 0,
                "type": "INTJ"
            },
            {
                "issue_id": "MI-030",
                "ratings": 0,
                "type": "INTJ"
            },
            {
                "issue_id": "MI-024",
                "ratings": 0,
                "type": "INTJ"
            },
            {
                "issue_id": "MI-017",
                "ratings": 0,
                "type": "INTP"
            },
            {
                "issue_id": "CI-004",
                "ratings": 0,
                "type": "INTP"
            },
            {
                "issue_id": "MI-028",
                "ratings": 0,
                "type": "INTP"
            },
            {
                "issue_id": "MI-019",
                "ratings": 0,
                "type": "INTP"
            },
            {
                "issue_id": "MI-023",
                "ratings": 0,
                "type": "INTP"
            },
            {
                "issue_id": "IPI-006",
                "ratings": 0,
                "type": "INTP"
            },
            {
                "issue_id": "IPI-004",
                "ratings": 0,
                "type": "INTP"
            },
            {
                "issue_id": "MI-011",
                "ratings": 0,
                "type": "INTP"
            },
            {
                "issue_id": "MI-027",
                "ratings": 0,
                "type": "INTP"
            },
            {
                "issue_id": "HI-003",
                "ratings": 0,
                "type": "INTP"
            },
            {
                "issue_id": "MI-029",
                "ratings": 0,
                "type": "INTP"
            },
            {
                "issue_id": "MI-030",
                "ratings": 0,
                "type": "INTP"
            },
            {
                "issue_id": "MI-031",
                "ratings": 0,
                "type": "INTP"
            },
            {
                "issue_id": "IPI-008",
                "ratings": 0,
                "type": "ENTJ"
            },
            {
                "issue_id": "IPI-004",
                "ratings": 0,
                "type": "ENTJ"
            },
            {
                "issue_id": "MI-024",
                "ratings": 0,
                "type": "ENTJ"
            },
            {
                "issue_id": "MI-025",
                "ratings": 0,
                "type": "ENTJ"
            },
            {
                "issue_id": "MI-018",
                "ratings": 0,
                "type": "ENTP"
            },
            {
                "issue_id": "MI-032",
                "ratings": 0,
                "type": "ENTP"
            },
            {
                "issue_id": "MI-017",
                "ratings": 0,
                "type": "ENTP"
            },
            {
                "issue_id": "IPI-004",
                "ratings": 0,
                "type": "ENTP"
            },
            {
                "issue_id": "MI-023",
                "ratings": 0,
                "type": "ENTP"
            },
            {
                "issue_id": "HI-003",
                "ratings": 0,
                "type": "ENTP"
            },
            {
                "issue_id": "MI-025",
                "ratings": 0,
                "type": "ENTP"
            },
            {
                "issue_id": "MI-027",
                "ratings": 0,
                "type": "INFJ"
            },
            {
                "issue_id": "MI-028",
                "ratings": 0,
                "type": "INFJ"
            },
            {
                "issue_id": "MI-018",
                "ratings": 0,
                "type": "INFJ"
            },
            {
                "issue_id": "MI-017",
                "ratings": 0,
                "type": "INFJ"
            },
            {
                "issue_id": "MI-024",
                "ratings": 0,
                "type": "INFJ"
            },
            {
                "issue_id": "CI-004",
                "ratings": 0,
                "type": "INFJ"
            },
            {
                "issue_id": "IPI-002",
                "ratings": 0,
                "type": "INFJ"
            },
            {
                "issue_id": "IPI-006",
                "ratings": 0,
                "type": "INFJ"
            },
            {
                "issue_id": "IPI-012",
                "ratings": 0,
                "type": "INFJ"
            },
            {
                "issue_id": "IPI-001",
                "ratings": 0,
                "type": "INFJ"
            },
            {
                "issue_id": "MI-007",
                "ratings": 0,
                "type": "INFJ"
            },
            {
                "issue_id": "IPI-004",
                "ratings": 0,
                "type": "INFJ"
            },
            {
                "issue_id": "IPI-007",
                "ratings": 0,
                "type": "INFJ"
            },
            {
                "issue_id": "MI-011",
                "ratings": 0,
                "type": "INFJ"
            },
            {
                "issue_id": "MI-027",
                "ratings": 0,
                "type": "INFP"
            },
            {
                "issue_id": "MI-028",
                "ratings": 0,
                "type": "INFP"
            },
            {
                "issue_id": "MI-018",
                "ratings": 0,
                "type": "INFP"
            },
            {
                "issue_id": "MI-017",
                "ratings": 0,
                "type": "INFP"
            },
            {
                "issue_id": "MI-024",
                "ratings": 0,
                "type": "INFP"
            },
            {
                "issue_id": "MI-023",
                "ratings": 0,
                "type": "INFP"
            },
            {
                "issue_id": "IPI-006",
                "ratings": 0,
                "type": "INFP"
            },
            {
                "issue_id": "IPI-004",
                "ratings": 0,
                "type": "INFP"
            },
            {
                "issue_id": "MI-011",
                "ratings": 0,
                "type": "INFP"
            },
            {
                "issue_id": "MI-007",
                "ratings": 0,
                "type": "INFP"
            },
            {
                "issue_id": "MI-031",
                "ratings": 0,
                "type": "INFP"
            },
            {
                "issue_id": "MI-011",
                "ratings": 0,
                "type": "ENFJ"
            },
            {
                "issue_id": "MI-017",
                "ratings": 0,
                "type": "ENFJ"
            },
            {
                "issue_id": "MI-007",
                "ratings": 0,
                "type": "ENFJ"
            },
            {
                "issue_id": "IPI-004",
                "ratings": 0,
                "type": "ENFJ"
            },
            {
                "issue_id": "IPI-010",
                "ratings": 0,
                "type": "ENFJ"
            },
            {
                "issue_id": "IPI-012",
                "ratings": 0,
                "type": "ENFJ"
            },
            {
                "issue_id": "IPI-006",
                "ratings": 0,
                "type": "ENFJ"
            },
            {
                "issue_id": "IPI-007",
                "ratings": 0,
                "type": "ENFP"
            },
            {
                "issue_id": "MI-011",
                "ratings": 0,
                "type": "ENFP"
            },
            {
                "issue_id": "IPI-004",
                "ratings": 0,
                "type": "ENFP"
            },
            {
                "issue_id": "MI-023",
                "ratings": 0,
                "type": "ENFP"
            },
            {
                "issue_id": "MI-027",
                "ratings": 0,
                "type": "ISTJ"
            },
            {
                "issue_id": "MI-018",
                "ratings": 0,
                "type": "ISTJ"
            },
            {
                "issue_id": "MI-017",
                "ratings": 0,
                "type": "ISTJ"
            },
            {
                "issue_id": "MI-024",
                "ratings": 0,
                "type": "ISTJ"
            },
            {
                "issue_id": "MI-029",
                "ratings": 0,
                "type": "ISTJ"
            },
            {
                "issue_id": "MI-028",
                "ratings": 0,
                "type": "ISTJ"
            },
            {
                "issue_id": "MI-027",
                "ratings": 0,
                "type": "ISFJ"
            },
            {
                "issue_id": "MI-028",
                "ratings": 0,
                "type": "ISFJ"
            },
            {
                "issue_id": "MI-018",
                "ratings": 0,
                "type": "ISFJ"
            },
            {
                "issue_id": "MI-017",
                "ratings": 0,
                "type": "ISFJ"
            },
            {
                "issue_id": "MI-024",
                "ratings": 0,
                "type": "ISFJ"
            },
            {
                "issue_id": "IPI-004",
                "ratings": 0,
                "type": "ISFJ"
            },
            {
                "issue_id": "IPI-006",
                "ratings": 0,
                "type": "ISFJ"
            },
            {
                "issue_id": "MI-001",
                "ratings": 0,
                "type": "ISFJ"
            },
            {
                "issue_id": "IPI-010",
                "ratings": 0,
                "type": "ISFJ"
            },
            {
                "issue_id": "MI-031",
                "ratings": 0,
                "type": "ISFJ"
            },
            {
                "issue_id": "MI-024",
                "ratings": 0,
                "type": "ESTJ"
            },
            {
                "issue_id": "IPI-012",
                "ratings": 0,
                "type": "ESTJ"
            },
            {
                "issue_id": "IPI-004",
                "ratings": 0,
                "type": "ESTJ"
            },
            {
                "issue_id": "MI-001",
                "ratings": 0,
                "type": "ESFJ"
            },
            {
                "issue_id": "IPI-010",
                "ratings": 0,
                "type": "ESFJ"
            },
            {
                "issue_id": "MI-027",
                "ratings": 0,
                "type": "ISFP"
            },
            {
                "issue_id": "MI-028",
                "ratings": 0,
                "type": "ISFP"
            },
            {
                "issue_id": "MI-018",
                "ratings": 0,
                "type": "ISFP"
            },
            {
                "issue_id": "MI-017",
                "ratings": 0,
                "type": "ISFP"
            },
            {
                "issue_id": "MI-024",
                "ratings": 0,
                "type": "ISFP"
            },
            {
                "issue_id": "IPI-006",
                "ratings": 0,
                "type": "ISFP"
            },
            {
                "issue_id": "IPI-004",
                "ratings": 0,
                "type": "ISFP"
            },
            {
                "issue_id": "MI-001",
                "ratings": 0,
                "type": "ISFP"
            },
            {
                "issue_id": "IPI-010",
                "ratings": 0,
                "type": "ISFP"
            },
            {
                "issue_id": "MI-023",
                "ratings": 0,
                "type": "ESFP"
            },
            {
                "issue_id": "MI-011",
                "ratings": 0,
                "type": "ESFP"
            },
            {
                "issue_id": "MI-001",
                "ratings": 0,
                "type": "ESFP"
            },
            {
                "issue_id": "IPI-010",
                "ratings": 0,
                "type": "ESFP"
            },
            {
                "issue_id": "HI-003",
                "ratings": 0,
                "type": "ESFP"
            },
            {
                "issue_id": "MI-017",
                "ratings": 0,
                "type": "ESFP"
            },
            {
                "issue_id": "MI-034",
                "ratings": 0,
                "type": "ESFP"
            },
            {
                "issue_id": "MI-023",
                "ratings": 0,
                "type": "ISTP"
            },
            {
                "issue_id": "IPI-004",
                "ratings": 0,
                "type": "ISTP"
            },
            {
                "issue_id": "MI-011",
                "ratings": 0,
                "type": "ISTP"
            },
            {
                "issue_id": "MI-001",
                "ratings": 0,
                "type": "ISTP"
            },
            {
                "issue_id": "IPI-010",
                "ratings": 0,
                "type": "ISTP"
            },
            {
                "issue_id": "MI-033",
                "ratings": 0,
                "type": "ISTP"
            },
            {
                "issue_id": "HI-003",
                "ratings": 0,
                "type": "ISTP"
            },
            {
                "issue_id": "MI-025",
                "ratings": 0,
                "type": "ISTP"
            },
            {
                "issue_id": "MI-023",
                "ratings": 0,
                "type": "ESTP"
            },
            {
                "issue_id": "MI-011",
                "ratings": 0,
                "type": "ESTP"
            },
            {
                "issue_id": "HI-003",
                "ratings": 0,
                "type": "ESTP"
            },
            {
                "issue_id": "MI-024",
                "ratings": 0,
                "type": "ESTP"
            },
            {
                "issue_id": "MI-025",
                "ratings": 0,
                "type": "ESTP"
            },
            {
                "issue_id": "IRI-003",
                "ratings": 0,
                "type": "INTJ"
            },
            {
                "issue_id": "IRI-005",
                "ratings": 0,
                "type": "INTJ"
            },
            {
                "issue_id": "IRI-005",
                "ratings": 0,
                "type": "INTP"
            },
            {
                "issue_id": "IRI-006",
                "ratings": 0,
                "type": "ENTP"
            },
            {
                "issue_id": "IRI-003",
                "ratings": 0,
                "type": "INFJ"
            },
            {
                "issue_id": "IRI-005",
                "ratings": 0,
                "type": "INFP"
            },
            {
                "issue_id": "IRI-001",
                "ratings": 0,
                "type": "ENFJ"
            },
            {
                "issue_id": "IRI-005",
                "ratings": 0,
                "type": "ISTJ"
            },
            {
                "issue_id": "IRI-001",
                "ratings": 0,
                "type": "ESFP"
            },
            {
                "issue_id": "IRI-006",
                "ratings": 0,
                "type": "ESFP"
            },
            {
                "issue_id": "IRI-005",
                "ratings": 0,
                "type": "ESFP"
            },
            {
                "issue_id": "IRI-003",
                "ratings": 0,
                "type": "ESFP"
            },
            {
                "issue_id": "IRI-005",
                "ratings": 0,
                "type": "ISTP"
            },
            {
                "issue_id": "IRI-005",
                "ratings": 0,
                "type": "ESTP"
            },
            {
                "issue_id": "IRI-003",
                "ratings": 0,
                "type": "ISTP"
            },
        ]
        for item in issue_personality:
            personality = db.session.query(Personality).filter(
                Personality.code == item.get('type')).first()
            if personality is not None:
                new_item = IssuePersonality(issue_id=item.get(
                    'issue_id'), personality_id=personality.id)
                db.session.add(new_item)

    if len(db.session.query(GoodLink).all()) == 0:
        # Good Links
        good_links = [		{
            "url": "https://medium.com/@infinite_innova/how-one-choice-made-life-different-72856d348e58",
            "caption": "How one choice made life different?",
            "no": 1,
            "active": 1,
            "thumbnail": "img-7.jpg"
        },
            {
            "url": "https://medium.com/@infinite_innova/scientifically-creating-happy-and-successful-people-c99b865c5bfb ",
            "caption": "Scientifically creating happy and successful people",
            "no": 2,
            "active": 1,
            "thumbnail": "img-1.jpg"
        },
            {
            "url": "https://youtu.be/fC6QKjkhaZo ",
            "caption": "You are product of your choices",
            "no": 3,
            "active": 1,
            "thumbnail": "img-2.jpg"
        },
            {
            "url": "https://www.youtube.com/watch?v=ebrvE9KpCik ",
            "caption": "If today was my last day",
            "no": 4,
            "active": 1,
            "thumbnail": "img-3.jpg"
        },
            {
            "url": "http://www.makechoice.org ",
            "caption": "Change your Futures",
            "no": 5,
            "active": 1,
            "thumbnail": "img-4.jpg"
        },
            {
            "url": "https://www.youtube.com/watch?v=64P8CGvSj7M ",
            "caption": "Better Choices - Advice to Teenagers",
            "no": 6,
            "active": 1,
            "thumbnail": "img-5.jpg"
        },
            {
            "url": "https://www.youtube.com/watch?v=XQnzk334PtA ",
            "caption": " Elon Musk Motivation ",
            "no": 7,
            "active": 1,
            "thumbnail": "img-6.jpg"
        }]
        for good_link in good_links:
            new_link = GoodLink(url=good_link.get('url'), caption=good_link.get(
                'caption'), thumbnail=good_link.get('thumbnail'))
            db.session.add(new_link)

    if len(db.session.query(PersonalityIssueTreatment).all()) == 0:
        # Treatment score
        issue_personalities = db.session.query(IssuePersonality).all()
        for issue_personality in issue_personalities:
            treatments = issue_personality.issue.treatments
            for treatment in treatments:
                new_treatment_score = PersonalityIssueTreatment(
                    issue_id=issue_personality.issue_id, personality_id=issue_personality.personality_id, treatment_id=treatment.id)
                db.session.add(new_treatment_score)

    if len(db.session.query(PersonalityTestResult).all()) == 0:
        db.session.add(PersonalityTestResult(
            customer_id=2, personality_id=1, date_test_taken=datetime.now() - timedelta(60), mood='Happy'))
        db.session.add(PersonalityTestResult(
            customer_id=2, personality_id=2, date_test_taken=datetime.now() - timedelta(30), mood='Happy'))
        db.session.add(PersonalityTestResult(
            customer_id=2, personality_id=1, date_test_taken=datetime.now(), mood='Happy'))

    db.session.commit()
