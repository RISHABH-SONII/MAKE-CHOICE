from flask import Blueprint, request, jsonify
from cof.models import personality_share_results_with, Member, db
from cof.mail_management import send_mail
from cof.utils.email_templates import compatibility_accepted_email
from .auth import login_required

friend_invites_action_api = Blueprint('friend_invites_api', __name__, url_prefix='/api')

@friend_invites_action_api.route('/invites/action', methods=['POST'])
@login_required
def action_invite(current_user):
    """
    Approve or reject a pending compatibility invite.
    id: member_1_id (the inviter's ID) - get this from GET /api/home/pendingRequests/<user_id>
    action: "APPROVE" or "REJECT"
    """
    data = request.get_json(silent=True)
    if data is None:
        return jsonify({'error': 'Invalid or missing JSON body'}), 400

    invite_id = data.get('id')
    action = data.get('action')

    if invite_id is None or not action:
        return jsonify({'error': 'id and action are required'}), 400

    try:
        invite_id = int(invite_id)
    except (TypeError, ValueError):
        return jsonify({'error': 'id must be a valid integer (inviter\'s member_id)'}), 400

    action = str(action).strip().upper()

    # Fetch PENDING invite: member_1 sent, member_2 (current_user) received
    invite = personality_share_results_with.query.filter_by(
        member_1_id=invite_id,
        member_2_id=current_user.id,
        approved_by_2=0  # Pending only
    ).first()

    if not invite:
        return jsonify({'error': 'Invite not found or already processed'}), 404

    if action == 'APPROVE':
        invite.approved_by_2 = 1
        db.session.commit()

        # Notify inviter by email
        mem1 = Member.query.get(invite_id)
        if mem1:
            mail_body, mail_html = compatibility_accepted_email(mem1.name, current_user.name)
            send_mail(
                subject='Changing Our Futures - Account UPDATE',
                sender='admin@makechoice.org',
                recipients=[mem1.email],
                mail_body=mail_body,
                mail_html=mail_html
            )
        return jsonify({'message': 'Invite approved'}), 200

    elif action == 'REJECT':
        db.session.delete(invite)
        db.session.commit()
        return jsonify({'message': 'Invite rejected'}), 200

    else:
        return jsonify({'error': 'Invalid action. Use APPROVE or REJECT'}), 400