"""Add feature_intro_sent table

Revision ID: b2c4d5e6f7a8
Revises: 3deb2289b5ac
Create Date: 2026-01-31

"""
from alembic import op
import sqlalchemy as sa


revision = 'b2c4d5e6f7a8'
down_revision = '3deb2289b5ac'
branch_labels = None
depends_on = None


def upgrade():
    op.create_table(
        'feature_intro_sent',
        sa.Column('member_id', sa.Integer(), nullable=False),
        sa.Column('feature_type', sa.String(50), nullable=False),
        sa.Column('sent_at', sa.DateTime(), nullable=False, server_default=sa.func.now()),
        sa.PrimaryKeyConstraint('member_id', 'feature_type', 'sent_at'),
        sa.ForeignKeyConstraint(['member_id'], ['member.id'], ondelete='CASCADE'),
    )


def downgrade():
    op.drop_table('feature_intro_sent')
