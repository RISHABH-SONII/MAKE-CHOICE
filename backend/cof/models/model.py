from datetime import datetime
import geocoder
import enum

from flask_login import UserMixin

from sqlalchemy.orm import backref
from sqlalchemy.dialects import postgresql
from .base import db


# Enumerators


class Gender(enum.Enum):
    male = 'MALE'
    female = 'FEMALE'
    other = 'OTHER'

    def get_gender_by_name(gender_name):
        '''
        Get gender by name. Return None if there is no valid gender
        '''
        for gen in Gender:
            if gen.name == gender_name:
                return gen
        return None


class MemberRole(enum.Enum):
    customer = 'CUSTOMER'
    advisor = 'ADVISOR'
    admin = 'ADMIN'
    company = 'COMPANY'

    def get_role_by_name(role_name):
        '''
        Get member role by name. Return None if there is no valid role
        '''
        for role in MemberRole:
            if role.name == role_name:
                return role
        return None


class ActiveStatus(enum.Enum):
    NEW = 1
    ACTIVATED = 2
    BANNED = 3

class CompanyPosition(enum.Enum):
    admin = 1
    employee = 2

# Human Entities


class Member(db.Model, UserMixin):
    __tablename__ = 'member'
    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    email = db.Column(db.String, nullable=False, unique=True)
    password = db.Column(db.String, nullable=False)
    name = db.Column(db.String, nullable=False)
    date_of_birth = db.Column(db.Date, nullable=False)
    avatar_name = db.Column(db.String, nullable=False)
    avatar_image = db.Column(db.String, nullable=False)
    gender = db.Column(db.Enum(Gender), nullable=False)
    role = db.Column(db.Enum(MemberRole), nullable=False,
                     default=MemberRole.customer)
    active_status = db.Column(db.Enum(ActiveStatus),
                              nullable=False, default=ActiveStatus.NEW)
    latitude = db.Column(db.FLOAT(8, 8), nullable=False,
                         default=geocoder.ip('').lat)
    longitude = db.Column(db.FLOAT(
        8, 8), nullable=False, default=geocoder.ip('').lng)
    country = db.Column(db.String, nullable=False,
                        default=geocoder.ip('').country)
    created_at = db.Column(db.DateTime, nullable=False, default=datetime.now)
    can_send_email=db.Column(db.Integer, nullable=False)

    # __mapper_args__ = {
    #     'polymorphic_identity': 'member',
    #     'polymorphic_on': role,
    #     'with_polymorphic': '*'
    # }

    @property
    def role_key(self):
        """Template-safe role name (never raises DetachedInstanceError)."""
        try:
            role = self.role
            return role.name if role is not None else ''
        except Exception:
            return ''

    @property
    def has_test_results(self):
        """Template-safe check for personality results."""
        try:
            results = self.test_results
            return bool(results)
        except Exception:
            return False


class Employee(db.Model):
    __tablename__ = 'employee'
    id = db.Column(db.Integer, db.ForeignKey('member.id'), primary_key=True)
    address = db.Column(db.String, nullable=True)
    phone = db.Column(db.String, nullable=True)



class Advisor(db.Model):
    __tablename__ = 'advisor'
    id = db.Column(db.Integer, db.ForeignKey('member.id'), primary_key=True)
    advisor_position = db.Column(db.String, nullable=False)
    description = db.Column(db.String, nullable=True)
    tenure_till = db.Column(db.DateTime, default=datetime.now, nullable=True)
    linkedin_link = db.Column(db.String, nullable=True)
    facebook_link = db.Column(db.String, nullable=True)
    twitter_link = db.Column(db.String, nullable=True)
    show_contact = db.Column(db.Boolean, nullable=False)
    address = db.Column(db.String, nullable=False)
    phone = db.Column(db.String, nullable=False)
    member = db.relationship('Member', backref=backref('advisor', cascade='save-update, merge, delete, delete-orphan'))
    # __mapper_args__ = {
    #     'polymorphic_identity': MemberRole.advisor,
    # }

    def __init__(self, **kwargs):
        cls_ = type(self)
        for k in kwargs:
            if not hasattr(cls_, k):
                raise TypeError(
                    "%r is an invalid keyword argument for %s" %
                    (k, cls_.__name__))
            setattr(self, k, kwargs[k])
        self.role = MemberRole.advisor


class Admin(db.Model):
    __tablename__ = 'admin'
    id = db.Column(db.Integer, db.ForeignKey('member.id'), primary_key=True)
    __mapper_args__ = {
        'polymorphic_identity': MemberRole.admin,
    }

    def __init__(self, **kwargs):
        cls_ = type(self)
         
        for k in kwargs:
            if not hasattr(cls_, k):
                raise TypeError(
                    "%r is an invalid keyword argument for %s" %
                    (k, cls_.__name__))
            setattr(self, k, kwargs[k])
        self.role = MemberRole.admin


class Customer(Member):
    __tablename__ = 'customer'
    id = db.Column(db.Integer, db.ForeignKey(
        'member.id', ondelete='CASCADE'), primary_key=True)
    __mapper_args__ = {
        'polymorphic_identity': MemberRole.customer,
    }

    


class CompanyCustomer(db.Model):
    __tablename__ = 'company_customer'
    id = db.Column(db.Integer, db.ForeignKey(
        'member.id', ondelete='CASCADE'), primary_key=True)
    position = db.Column(db.Enum(CompanyPosition), nullable=False, default=CompanyPosition.employee)
    company_id = db.Column(db.Integer, db.ForeignKey('company.id'))
    company = db.relationship('Company', backref='employees')
    member = db.relationship('Member', backref='company_customers')
    
    # __mapper_args__ = {
    #     'polymorphic_identity': MemberRole.company,
    # }


# Non-human Entities

class PersonalityCompatibility(db.Model):
    __tablename__ = 'personality_compatibility'
    __table_args__ = (
        db.PrimaryKeyConstraint('code_p1', 'code_p2'),
    )
    code_p1 = db.Column(db.String, nullable=False)
    key_p1 = db.Column(db.Integer, nullable=False)
    code_p2 = db.Column(db.String, nullable=False)
    key_p2 = db.Column(db.String, nullable=False)
    score = db.Column(db.Integer, nullable=False)
    general_c = db.Column(db.String, nullable=False)


class Company(db.Model):
    __tablename__ = 'company'
    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    name = db.Column(db.String, nullable=False, unique=True)
    logo = db.Column(db.String)
    description = db.Column(db.String, nullable=True)


class Issue(db.Model):
    __tablename__ = 'issue'
    id = db.Column(db.String, primary_key=True)
    name = db.Column(db.String, nullable=False)

class Symptom(db.Model):
    __tablename__ = 'symptom'
    id = db.Column(db.String, primary_key=True)
    name = db.Column(db.String, nullable=False)
    approved = db.Column(db.String(1), nullable=False)
    is_approved = db.Column(db.Boolean, nullable=False, default=False)


class Treatment(db.Model):
    __tablename__ = 'treatment'
    id = db.Column(db.String, primary_key=True)
    name = db.Column(db.String, nullable=False)
    detail = db.Column(db.String, nullable=False)


class Personality(db.Model):
    __tablename__ = 'personality'
    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    code = db.Column(db.String, nullable=False, unique=True)
    name = db.Column(db.String, nullable=False)
    description = db.Column(db.String, nullable=True)
    category_id = db.Column(db.Integer, db.ForeignKey('personality_category.id', ondelete='CASCADE'), nullable=False)
    int_ext = db.Column(db.String, nullable=False)
    sen_feel_intu_think = db.Column(db.String, nullable=False)
    compatitbility = db.Column(db.Integer, nullable=False)
    category = db.relationship('PersonalityCategory', backref='personalities')


class PersonalityCategory(db.Model):
    __tablename__ = 'personality_category'
    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    # category_code = db.Column(db.String, nullable=False)
    name = db.Column(db.String, nullable=False)
    description = db.Column(db.String, nullable=True)


class PersonalityCategoryAttribute(db.Model):
    __tablename__ = 'personality_category_attribute'
    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    name = db.Column(db.String, nullable=False)
    details = db.Column(db.ARRAY(db.String), nullable=False)
    category_id = db.Column(db.Integer, db.ForeignKey(
        'personality_category.id', ondelete='CASCADE'), nullable=False)
    category = db.relationship('PersonalityCategory', backref='attributes')


class TestQuestion(db.Model):
    __tablename__ = 'test_question'
    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    question = db.Column(db.String, nullable=False)
    answer_a = db.Column(db.String, nullable=False)
    # answer_a_image = db.Column(db.String, nullable=False)
    answer_b = db.Column(db.String, nullable=False)
    # answer_b_image = db.Column(db.String, nullable=False)

    @property
    def serialize(self):
        return {
            'id': self.id,
            'question': self.question,
            'answer_a': self.answer_a,
            'answer_b': self.answer_b
        }


class Testimony(db.Model):
    __tablename__ = 'testimony'
    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    member_id = db.Column(db.Integer, db.ForeignKey(
        'member.id'), nullable=False)
    content = db.Column(db.String, nullable=False)
    is_shown = db.Column(db.Boolean, nullable=False, default=False)
    created_at = db.Column(db.DateTime, nullable=False, default=datetime.now)
    member = db.relationship('Member', backref='testimonials')


class ForumPost(db.Model):
    __tablename__ = 'forum_post'
    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    content = db.Column(db.Text(), nullable=False)
    member_id = db.Column(db.Integer, db.ForeignKey('member.id'))
    personality_id = db.Column(db.Integer, db.ForeignKey('personality.id'))
    issue_id = db.Column(db.String, db.ForeignKey('issue.id'))
    date_posted = db.Column(db.DateTime, nullable=False, default=datetime.now)
    author = db.relationship('Member', backref='posts')
    personality = db.relationship('Personality', backref='posts')
    issue = db.relationship('Issue', backref='posts')


class Answer(db.Model):
    __tablename__ = 'answer'
    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    content = db.Column(db.Text(), nullable=False)
    post_id = db.Column(db.Integer, db.ForeignKey('forum_post.id'))
    member_id = db.Column(db.Integer, db.ForeignKey('member.id'))
    date_posted = db.Column(db.DateTime, default=datetime.now)
    author = db.relationship('Member', backref='answers')
    post = db.relationship('ForumPost', backref='answers')


class Reaction(db.Model):
    __tablename__ = 'reaction'
    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    name = db.Column(db.String, nullable=False)


class Poll(db.Model):
    __tablename__ = 'poll'
    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    member_id = db.Column(db.Integer, db.ForeignKey('member.id'))
    category_id = db.Column(db.Integer, db.ForeignKey('poll_category.id'))
    title = db.Column(db.String, nullable=False)
    underscore_title = db.Column(db.String, nullable=False)
    description = db.Column(db.Text, nullable=False)
    image = db.Column(db.String, nullable=False)
    choice_a = db.Column(db.String, nullable=False)
    choice_b = db.Column(db.String, nullable=False)
    is_live = db.Column(db.Boolean, nullable=False, default=False)
    created_at = db.Column(db.DateTime, nullable=False, default=datetime.now)
    author = db.relationship('Member', backref='polls')
    category = db.relationship('PollCategory', backref='polls')


class ScholarPoll(db.Model):
    __tablename__ = 'scholarpoll'
    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    member_id = db.Column(db.Integer, db.ForeignKey('member.id'))
    category_id = db.Column(db.Integer, db.ForeignKey('poll_category.id'))
    title = db.Column(db.String, nullable=False)
    underscore_title = db.Column(db.String, nullable=False)
    description = db.Column(db.Text, nullable=False)
    reward = db.Column(db.Text, nullable=False)
    image = db.Column(db.String, nullable=False)
    choice_a = db.Column(db.String, nullable=False)
    choice_b = db.Column(db.String, nullable=False) 
    is_live = db.Column(db.Boolean, nullable=False, default=False)
    created_at = db.Column(db.DateTime, nullable=False, default=datetime.now)
    sponsored_by = db.Column(db.String, nullable=False)
    author = db.relationship('Member', backref='scholarpolls')
    category = db.relationship('PollCategory', backref='scholarpolls')



class PollCategory(db.Model):
    __tablename__ = 'poll_category'
    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    name = db.Column(db.String, nullable=False)


class Vote(db.Model):
    __tablename__ = 'vote'
    member_id = db.Column(db.Integer, db.ForeignKey(
        'member.id'), primary_key=True)
    poll_id = db.Column(db.Integer, db.ForeignKey('poll.id'), primary_key=True)
    personality_id = db.Column(db.Integer, db.ForeignKey(
        'personality.id'), nullable=False)
    choice = db.Column(db.String, nullable=False)
    member = db.relationship('Member', backref=backref('votes', cascade='save-update, merge, delete, delete-orphan'))
    poll = db.relationship('Poll', backref=backref('votes', cascade='save-update, merge, delete, delete-orphan'))
    report = db.Column(db.String, nullable=False)
    same_cat_diffvotes = db.Column(db.Integer, nullable=True)
    same_cat_votes = db.Column(db.Integer, nullable=True)
    same_person = db.Column(db.Integer, nullable=True)
    personality = db.relationship('Personality', backref='votes')
    

class ScholarVote(db.Model):
    __tablename__ = 'scholarvote'
    member_id = db.Column(db.Integer, db.ForeignKey('member.id'), primary_key=True)
    scholarpoll_id = db.Column(db.Integer, db.ForeignKey('scholarpoll.id'), primary_key=True)
    personality_id = db.Column(db.Integer, db.ForeignKey('personality.id'), nullable=False)
    choice = db.Column(db.String, nullable=False)
    reason = db.Column(db.Text, nullable=False)
    member = db.relationship('Member', backref=backref('scholarvotes', cascade='save-update, merge, delete, delete-orphan'))
    scholarpoll = db.relationship('ScholarPoll', backref=backref('scholarvotes', cascade='save-update, merge, delete, delete-orphan'))
    personality = db.relationship('Personality', backref='scholarvotes')
    report = db.Column(db.String, nullable=False)


class GoodLink(db.Model):
    __tablename__ = 'good_link'
    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    url = db.Column(db.String, nullable=False)
    caption = db.Column(db.String, nullable=False)
    thumbnail = db.Column(db.String, nullable=False)


class MemberIp(db.Model):
    member_id = db.Column(db.Integer, db.ForeignKey(
        'member.id', ondelete='CASCADE'), primary_key=True)
    ip = db.Column(postgresql.INET, nullable=False, primary_key=True)
    lastLogin = db.Column(db.DateTime, nullable=False, default=datetime.now)

# Relationship Entities


class IssueSymptom(db.Model):
    __tablename__ = 'issue_symptom'
    issue_id = db.Column(db.String, db.ForeignKey(
        'issue.id', ondelete='CASCADE'), primary_key=True)
    symptom_id = db.Column(db.String, db.ForeignKey(
        'symptom.id', ondelete='CASCADE'), primary_key=True)
    weight = db.Column(db.Float, nullable=False, default=0)
    issue = db.relationship('Issue', backref=backref(
        'symptoms', cascade='save-update, merge, delete, delete-orphan'))
    symptom = db.relationship('Symptom', backref=backref(
        'issues', cascade='save-update, merge, delete, delete-orphan'))


class IssueTreatment(db.Model):
    __tablename__ = 'issue_treatment'
    issue_id = db.Column(db.String, db.ForeignKey(
        'issue.id', ondelete='CASCADE'), primary_key=True)
    treatment_id = db.Column(db.String, db.ForeignKey(
        'treatment.id', ondelete='CASCADE'), primary_key=True)
    issue = db.relationship('Issue', backref=backref(
        'treatments', cascade='save-update, merge, delete, delete-orphan'))
    treatment = db.relationship('Treatment', backref=backref(
        'issues', cascade='save-update, merge, delete, delete-orphan'))


class MemberIssue(db.Model):
    __tablename__ = 'member_issue'
    member_id = db.Column(db.Integer, db.ForeignKey(
        'member.id', ondelete='CASCADE'), primary_key=True)
    issue_id = db.Column(db.String, db.ForeignKey(
        'issue.id', ondelete='CASCADE'), primary_key=True)
    is_solved = db.Column(db.Boolean, nullable=False, default=False)
    date_take = db.Column(db.DateTime, nullable=False, default=datetime.now)
    member = db.relationship('Member', backref=backref('issues', cascade='save-update, merge, delete, delete-orphan'))
    issue = db.relationship('Issue', backref=backref('members', cascade='save-update, merge, delete, delete-orphan'))


class PersonalityIssueTreatment(db.Model):
    __tablename__ = 'personality_issue_treatment'
    personality_id = db.Column(db.Integer, db.ForeignKey(
        'personality.id', ondelete='CASCADE'), primary_key=True)
    issue_id = db.Column(db.String, db.ForeignKey(
        'issue.id', ondelete='CASCADE'), primary_key=True)
    treatment_id = db.Column(db.String, db.ForeignKey(
        'treatment.id', ondelete='CASCADE'), primary_key=True)
    score = db.Column(db.Integer, nullable=False, default=0)
    personality = db.relationship(
        'Personality', backref='issue_treatment_scores')
    issue = db.relationship('Issue', backref=backref('personality_treatment_scores', cascade='save-update, merge, delete, delete-orphan'))
    treatment = db.relationship(
        'Treatment', backref=backref('personality_issue_scores', cascade='save-update, merge, delete, delete-orphan'))


class PersonalityTestResult(db.Model):
    __tablename__ = 'personality_test_result'
    # We should think about make this id String instead
    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    member_id = db.Column(db.Integer, db.ForeignKey('member.id'))
    personality_id = db.Column(db.Integer, db.ForeignKey('personality.id'))
    date_test_taken = db.Column(
        db.DateTime, nullable=False, default=datetime.now)
    mood = db.Column(db.String, nullable=False)
    member = db.relationship('Member', backref=backref('test_results', cascade='save-update, merge, delete, delete-orphan'))
    personality = db.relationship('Personality', backref=backref('members', cascade='save-update, merge, delete, delete-orphan'))


class MemberAnswerReaction(db.Model):
    __tablename__ = 'member_answer_reaction'
    member_id = db.Column(db.Integer, db.ForeignKey(
        'member.id'), primary_key=True)
    answer_id = db.Column(db.Integer, db.ForeignKey(
        'answer.id'), primary_key=True)
    reaction_id = db.Column(db.Integer, db.ForeignKey(
        'reaction.id'), primary_key=True)
    member = db.relationship('Member', backref='reactions')
    answer = db.relationship('Answer', backref='reactions')
    reaction = db.relationship('Reaction', backref='members_answers')

class MemberPollReaction(db.Model):
    __tablename__ = 'member_poll_reaction'
    member_id = db.Column(db.Integer, db.ForeignKey('member.id', ondelete='CASCADE'), primary_key=True)
    poll_id = db.Column(db.Integer, db.ForeignKey('poll.id', ondelete='CASCADE'), primary_key=True)
    reaction_id = db.Column(db.Integer, db.ForeignKey('reaction.id', ondelete='CASCADE'), primary_key=True)
    member = db.relationship('Member', backref=backref('poll_reactions', cascade='save-update, merge, delete, delete-orphan'))
    poll = db.relationship('Poll', backref=backref('member_reactions', cascade='save-update, merge, delete, delete-orphan'))
    reaction = db.relationship('Reaction', backref=backref('members_polls', cascade='save-update, merge, delete, delete-orphan'))


class MemberScholarPollReaction(db.Model):
    __tablename__ = 'member_scholarpoll_reaction'
    member_id = db.Column(db.Integer, db.ForeignKey('member.id', ondelete='CASCADE'), primary_key=True)
    scholarpoll_id = db.Column(db.Integer, db.ForeignKey('scholarpoll.id', ondelete='CASCADE'), primary_key=True)
    reaction_id = db.Column(db.Integer, db.ForeignKey('reaction.id', ondelete='CASCADE'), primary_key=True)
    member = db.relationship('Member', backref=backref('scholarpoll_reactions', cascade='save-update, merge, delete, delete-orphan'))
    scholarpoll = db.relationship('ScholarPoll', backref=backref('scholar_member_reactions', cascade='save-update, merge, delete, delete-orphan'))
    reaction = db.relationship('Reaction', backref=backref('members_scholarpolls', cascade='save-update, merge, delete, delete-orphan'))


class IssuePersonality(db.Model):
    __tablename__ = 'issue_personality'
    issue_id = db.Column(db.String, db.ForeignKey(
        'issue.id', ondelete='CASCADE'), primary_key=True)
    personality_id = db.Column(db.Integer, db.ForeignKey(
        'personality.id', ondelete='CASCADE'), primary_key=True)
    rate = db.Column(db.Float, default=0, nullable=False)
    issue = db.relationship('Issue', backref=backref('personalities', cascade='save-update, merge, delete, delete-orphan'))
    personality = db.relationship('Personality', backref=backref('issues', cascade='save-update, merge, delete, delete-orphan'))


class Winner(db.Model):
    __tablename__ = 'winner'
    member_id = db.Column(db.Integer, db.ForeignKey('member.id'), primary_key=True)
    scholarpoll_id = db.Column(db.Integer, db.ForeignKey('scholarpoll.id'), primary_key=True)
    date_take = db.Column(db.DateTime, nullable=False, default=datetime.now)
    member = db.relationship('Member', backref=backref('scholar_members', cascade='save-update, merge, delete, delete-orphan'))
    scholarpoll = db.relationship('ScholarPoll', backref=backref('scholar_winners', cascade='save-update, merge, delete, delete-orphan'))

class company_test_results_highchart(db.Model):
    __tablename__ = 'company_test_results_highchart'
    __table_args__ = (
        db.PrimaryKeyConstraint('person_1','person_2','company_id','month_year'),
    )
    person_1 = db.Column(db.String, nullable=False)
    person_2 = db.Column(db.String, nullable=False)
    code_1 = db.Column(db.String, nullable=False)
    code_2 = db.Column(db.String, nullable=False)
    company_id = db.Column(db.Integer, nullable=False)
    score = db.Column(db.Integer, nullable=False)
    compatibility_color = db.Column(db.String, nullable=False)
    month_year= db.Column(db.String, nullable=False)

class events_organizations(db.Model):
    __tablename__ = 'events_organizations'
    __table_args__ = (
        db.PrimaryKeyConstraint('name','mission','contact'),
    )
    name = db.Column(db.String, nullable=False)
    mission = db.Column(db.String, nullable=False)
    contact = db.Column(db.String, nullable=False)

class personality_share_results_with(db.Model):
     __tablename__ = 'personality_share_results_with'
     __table_args__ = (
         db.PrimaryKeyConstraint('member_1_id','member_2_id','approved_by_2'),
     )
     member_1_id = db.Column(db.Integer, nullable=False)
     member_2_id = db.Column(db.Integer, nullable=False)
     approved_by_2 = db.Column(db.Integer, nullable=False)
     request_send_on = db.Column(db.Date, nullable=False , default=datetime.now)


class compatibility_test_results_highchart(db.Model):
    __tablename__ = 'compatibility_test_results_highchart'
    __table_args__ = (
        db.PrimaryKeyConstraint('person_1','person_2','month_year'),
    )
    person_1 = db.Column(db.String, nullable=False)
    person_2 = db.Column(db.String, nullable=False)
    code_1 = db.Column(db.String, nullable=False)
    code_2 = db.Column(db.String, nullable=False)
    score = db.Column(db.Integer, nullable=False)
    compatibility_color = db.Column(db.String, nullable=False)
    month_year= db.Column(db.String, nullable=False)

class compatibility_career(db.Model):
    __tablename__ = 'compatibility_career'
    __table_args__ = (
        db.PrimaryKeyConstraint('member_id','career','career_rank'),
    )
    member_id = db.Column(db.Integer, nullable=False)
    career = db.Column(db.String, nullable=False)
    career_rank = db.Column(db.Integer, nullable=False)

class career_commentary_cache(db.Model):
    __tablename__ = 'career_commentary_cache'
    __table_args__ = (
        db.PrimaryKeyConstraint('personality_code', 'career_name', 'rank'),
    )
    personality_code = db.Column(db.String, nullable=False)
    career_name = db.Column(db.String, nullable=False)
    rank = db.Column(db.Integer, nullable=False)
    commentary = db.Column(db.Text, nullable=False)
    created_at = db.Column(db.DateTime, nullable=False, default=datetime.now)
    updated_at = db.Column(db.DateTime, nullable=False, default=datetime.now, onupdate=datetime.now)

class career_summary_cache(db.Model):
    __tablename__ = 'career_summary_cache'
    __table_args__ = (
        db.PrimaryKeyConstraint('personality_code', 'careers_hash'),
    )
    personality_code = db.Column(db.String, nullable=False)
    careers_hash = db.Column(db.String, nullable=False)  # Hash of careers list for uniqueness
    summary = db.Column(db.Text, nullable=False)
    created_at = db.Column(db.DateTime, nullable=False, default=datetime.now)
    updated_at = db.Column(db.DateTime, nullable=False, default=datetime.now, onupdate=datetime.now)

class company_join_approval(db.Model):
    __tablename__ = 'company_join_approval'
    __table_args__ = (
        db.PrimaryKeyConstraint('member_id','company_id','approval_status'),
    )
    member_id = db.Column(db.Integer, nullable=False)
    company_id = db.Column(db.Integer, nullable=False)
    approval_status = db.Column(db.Integer, nullable=False)
    applied_on = db.Column(db.Date, nullable=False , default=datetime.now) 
    approved_on = db.Column(db.Date, nullable=False )
    approved_by = db.Column(db.String, nullable=False)

class list_of_other_good_websites(db.Model):
    __tablename__ = 'list_of_other_good_websites'
    __table_args__ = (
        db.PrimaryKeyConstraint('name_of_site','specality','link'),
    )
    name_of_site = db.Column(db.String, nullable=False)
    specality = db.Column(db.String, nullable=False)
    link = db.Column(db.String, nullable=False)

class donors_hall_of_fame(db.Model):
    __tablename__ = 'donors_hall_of_fame'
    __table_args__ = (
        db.PrimaryKeyConstraint('name_of_donor','donated_on'),
    )
    name_of_donor = db.Column(db.String, nullable=False)
    about_me = db.Column(db.String, nullable=False)
    donation = db.Column(db.Integer, nullable=False)
    donated_on = db.Column(db.DateTime, nullable=False,default=datetime.now)

class email_send_to(db.Model):
    __tablename__ = 'email_send_to'
    __table_args__ = (
        db.PrimaryKeyConstraint('member_id','sent_for','send_on'),
    )
    member_id = db.Column(db.Integer, nullable=False)
    sent_for = db.Column(db.String, nullable=False)
    send_on = db.Column(db.DateTime, nullable=False,default=datetime.now)

class feature_intro_sent(db.Model):
    """Tracks feature introduction emails sent. Max 1 per person every 2 months (any feature type)."""
    __tablename__ = 'feature_intro_sent'
    __table_args__ = (
        db.PrimaryKeyConstraint('member_id', 'feature_type', 'sent_at'),
    )
    member_id = db.Column(db.Integer, nullable=False)
    feature_type = db.Column(db.String(50), nullable=False)  # 'compatibility' | 'career'
    sent_at = db.Column(db.DateTime, nullable=False, default=datetime.now)

'''   
class Report:
    __tablename__ = 'report'
    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    member_id = db.Column(db.Integer, db.ForeignKey('member.id'), primary_key=True)
    poll_id = db.Column(db.Integer, db.ForeignKey('poll.id', ondelete='CASCADE'), primary_key=True)
    personality_id = db.Column(db.Integer, db.ForeignKey('personality.id', ondelete='CASCADE'), primary_key=True)
    report_detail = db.Column(db.String, nullable=False)
'''

