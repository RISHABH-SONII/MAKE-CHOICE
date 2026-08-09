"""empty message

Revision ID: 65eb7b218a68
Revises: 39e6521d06ae
Create Date: 2021-03-12 05:18:53.917239

"""
from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision = '65eb7b218a68'
down_revision = '39e6521d06ae'
branch_labels = None
depends_on = None


def upgrade():
    op.add_column('symptom', sa.Column('is_approved', sa.Boolean(), nullable=True))
    op.execute('UPDATE symptom SET is_approved = TRUE')
    op.alter_column('symptom', sa.Column('is_approved', nullable=False))
    pass


def downgrade():
    op.drop_column('symptom', 'is_approved')
    pass
