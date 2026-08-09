"""
Utility function to generate career compatibility records based on personality type.
This extracts career data from the personality view definitions.
"""
from cof.models.model import compatibility_career
from cof.models import db
from datetime import datetime
import logging


# Career mapping by personality code - extracted from personality.py view
CAREER_MAPPING = {
    'INTJ': ['Scientist', 'Mathematician', 'Engineer', 'Dentist', 'Doctor', 'Teacher', 'Judge', 'Lawyer'],
    'INTP': ['Engineer', 'Lawyer', 'Scientist', 'Psychologist', 'Inventor', 'Psychiatrist', 'Journalist'],
    'ENTJ': ['Executive', 'Manager', 'Entrepreneur', 'Judge', 'Lawyer', 'Business Analyst', 'Consultant'],
    'ENTP': ['Engineer', 'Lawyer', 'Scientist', 'Psychologist', 'Inventor', 'Psychiatrist', 'Journalist'],
    'INFJ': ['Counselor', 'Teacher', 'Psychologist', 'Social worker', 'Human resources manager', 'Sales representative', 'Manager'],
    'INFP': ['Artist', 'Counselor', 'Graphic Designer', 'Librarian', 'Psychologist', 'Physical Therapist', 'Social Worker', 'Writer'],
    'ENFJ': ['Counselor', 'Teacher', 'Psychologist', 'Social worker', 'Human resources manager', 'Sales representative', 'Manager'],
    'ENFP': ['Psychologist', 'Journalist', 'Actor', 'TV Anchor/Reporter', 'Nutritionist', 'Nurse', 'Social Worker', 'Politician', 'Counselor'],
    'ISTJ': ['Police officer', 'Military', 'Judge', 'Politician', 'Teacher', 'School administrator', 'Accountant', 'Manager'],
    'ISFJ': ['Childcare', 'Nursing', 'Teaching', 'Social work', 'Counseling', 'Physician', 'Receptionist', 'Bookkeeper', 'Office manager'],
    'ESTJ': ['Police officer', 'Military', 'Judge', 'Politician', 'Teacher', 'School administrator', 'Manager', 'Executive'],
    'ESFJ': ['Teacher', 'Counselor', 'Social worker', 'Nurse', 'Administrator', 'Manager', 'Sales representative'],
    'ISTP': ['Mechanic', 'Engineer', 'Pilot', 'Athlete', 'Police officer', 'Firefighter', 'Carpenter', 'Electrician'],
    'ISFP': ['Artist', 'Composer or musician', 'Chef', 'Designer', 'Forest ranger', 'Nurse', 'Naturalist', 'Pediatrician', 'Psychologist', 'Social worker', 'Teacher', 'Veterinarian'],
    'ESTP': ['Sales agent', 'Marketer', 'Entrepreneur', 'Police officers', 'Detectives', 'Computer support technician', 'Paramedic'],
    'ESFP': ['Artist', 'Actor', 'Counselor', 'Social worker', 'Athletic coach', 'Child care provider', 'Musician', 'Psychologist', 'Human resources specialist', 'Fashion designer'],
}


def generate_career_compatibility(member_id, personality_code, test_result_id=None, update_existing=True):
    """
    Generate or update career compatibility records for a user based on their personality type.
    When a user takes a new test, this updates their career recommendations.
    
    Args:
        member_id: The member ID
        personality_code: The personality code (e.g., 'ENFP', 'INTJ')
        test_result_id: Deprecated - kept for backward compatibility but not used
        update_existing: If True, replace all existing careers with new ones. If False, only generate if none exist.
    
    Returns:
        int: Number of career records created/updated
    """
    # Get careers for this personality type
    careers = CAREER_MAPPING.get(personality_code.upper())
    if not careers:
        return 0  # No mapping found for this personality type
    
    # Check if records already exist for this member
    if not update_existing:
        existing = db.session.query(compatibility_career).filter_by(
            member_id=member_id
        ).count()
        if existing > 0:
            return 0  # Already has records, don't duplicate
    
    # If updating, delete existing records first (since personality may have changed)
    if update_existing:
        try:
            db.session.query(compatibility_career).filter_by(member_id=member_id).delete()
        except Exception as e:
            db.session.rollback()
            logging.error(f"Error deleting existing careers for member {member_id}: {e}")
    
    # Insert new career records with proper ranking
    created_count = 0
    for rank, career in enumerate(careers, start=1):
        try:
            career_record = compatibility_career(
                member_id=member_id,
                career=career,
                career_rank=rank
            )
            db.session.add(career_record)
            created_count += 1
        except Exception as e:
            # Handle duplicate key errors (in case of race condition)
            db.session.rollback()
            # Try to delete and re-add
            try:
                existing = db.session.query(compatibility_career).filter_by(
                    member_id=member_id, 
                    career=career,
                    career_rank=rank
                ).first()
                if existing:
                    db.session.delete(existing)
                db.session.add(career_record)
                created_count += 1
            except Exception as e2:
                logging.error(f"Error handling duplicate career {career} for member {member_id}: {e2}")
                continue
    
    try:
        db.session.commit()
        return created_count
    except Exception as e:
        db.session.rollback()
        logging.error(f"Error committing career records for member {member_id}: {e}")
        return 0
