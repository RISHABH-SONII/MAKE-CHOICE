<?php
/**
 * MakeChoice / COF email catalog for the marketing dashboard CX journey.
 * Mirrors cof/utils/email_templates.py EMAIL_PREVIEW_REGISTRY plus cron campaigns.
 */

if (!function_exists('getMakechoiceEmailCatalog')) {
    /**
     * @return list<array<string, mixed>>
     */
    function getMakechoiceEmailCatalog(): array
    {
        return [
            [
                'id' => 'account_confirmation',
                'title' => 'Account confirmation / activation',
                'type' => 'welcome',
                'category' => 'transactional',
                'to' => 'New registrant after signup',
                'when' => 'On registration (and resend-activation)',
                'subject' => 'Changing Our Futures - Account Confirmation Link',
                'source' => 'cof/views/auth.py + cof/apis/auth.py → account_confirmation_email',
                'preview' => true,
            ],
            [
                'id' => 'activation_reminder',
                'title' => 'Activation reminder (unactivated accounts)',
                'type' => 'welcome',
                'category' => 'manual',
                'to' => 'Members still in ActiveStatus.NEW',
                'when' => 'Manual script (not cron) — send_activation_reminders.py',
                'subject' => 'Changing Our Futures - Account Activation Reminder',
                'source' => 'cof/send_activation_reminders.py',
                'preview' => true,
            ],
            [
                'id' => 'team_join_approved',
                'title' => 'Team join approved',
                'type' => 'welcome',
                'category' => 'transactional',
                'to' => 'Member approved onto a team',
                'when' => 'Corporate admin approves join request',
                'subject' => 'Changing Our Futures - Account UPDATE',
                'source' => 'cof/views/corporate_admin.py → team_join_approved_email',
                'preview' => true,
            ],
            [
                'id' => 'first_quiz_nudge',
                'title' => 'First personality quiz nudge',
                'type' => 'trial',
                'category' => 'automated',
                'to' => 'Activated members who never took the quiz',
                'when' => 'Cron cof_first_quiz_nudge (daily)',
                'subject' => 'Your next step on MakeChoice — take the free personality quiz',
                'source' => 'cof/first_quiz_nudge_sender.py',
                'cron_id' => 'cof_first_quiz_nudge',
                'snapshot_campaign' => 'first_quiz_nudge',
                'schedule' => '0 11 * * *',
                'preview' => true,
            ],
            [
                'id' => 'donation_receipt',
                'title' => 'Donation receipt',
                'type' => 'billing',
                'category' => 'webhook',
                'to' => 'Donor (CC prmail2100@gmail.com)',
                'when' => 'Stripe donation webhook success',
                'subject' => 'Thank You for Your ${amount} Donation to Changing Our Futures',
                'source' => 'cof/views/home.py → donate_webhook → send_donation_receipt',
                'preview' => true,
            ],
            [
                'id' => 'weekly_digest',
                'title' => 'Weekly content digest',
                'type' => 'newsletter',
                'category' => 'automated',
                'to' => 'Activated members (can_send_email)',
                'when' => 'Cron cof_weekly_digest (Sundays)',
                'subject' => 'Week of {date} — MakeChoice digest',
                'source' => 'cof/weekly_digest_sender.py',
                'cron_id' => 'cof_weekly_digest',
                'snapshot_campaign' => 'weekly_digest',
                'schedule' => '0 10 * * 0',
                'preview' => true,
            ],
            [
                'id' => 'quiz_reminder',
                'title' => 'Personality test reminder',
                'type' => 'reengage',
                'category' => 'automated',
                'to' => 'Members with stale/old quiz (can_send_email)',
                'when' => 'Cron cof_test_reminders (4× daily)',
                'subject' => 'Changing Our Futures - Quiz UPDATE',
                'source' => 'cof/test_reminder_sender.py',
                'cron_id' => 'cof_test_reminders',
                'snapshot_campaign' => 'test_reminders',
                'schedule' => '0 6,12,18,22 * * *',
                'preview' => true,
            ],
            [
                'id' => 'feature_compatibility',
                'title' => 'Compatibility feature intro',
                'type' => 'reengage',
                'category' => 'automated',
                'to' => 'Tested users who never tried compatibility invites',
                'when' => 'Cron cof_feature_intros (daily)',
                'subject' => 'See how you connect with family and friends – MakeChoice.org',
                'source' => 'cof/feature_intro_sender.py → send_compatibility_intro',
                'cron_id' => 'cof_feature_intros',
                'snapshot_campaign' => 'feature_intro_compatibility',
                'schedule' => '0 10 * * *',
                'preview' => true,
            ],
            [
                'id' => 'feature_career',
                'title' => 'Career feature intro',
                'type' => 'reengage',
                'category' => 'automated',
                'to' => 'Tested users eligible for career report intro',
                'when' => 'Cron cof_feature_intros (daily)',
                'subject' => 'Your personality-based career report – MakeChoice.org',
                'source' => 'cof/feature_intro_sender.py → send_career_intro',
                'cron_id' => 'cof_feature_intros',
                'snapshot_campaign' => 'feature_intro_career',
                'schedule' => '0 10 * * *',
                'preview' => true,
            ],
            [
                'id' => 'issue_followup',
                'title' => 'Issue follow-up check-in',
                'type' => 'reengage',
                'category' => 'automated',
                'to' => 'Members with unsolved issues (≈15-day cadence)',
                'when' => 'In-app APScheduler (daily) while Flask app runs',
                'subject' => 'Quick check-in on your concern',
                'source' => 'cof/views/followup_email.py',
                'preview' => true,
            ],
            [
                'id' => 'password_reset',
                'title' => 'Password reset',
                'type' => 'support',
                'category' => 'transactional',
                'to' => 'User requesting password reset',
                'when' => 'Forgot-password flow',
                'subject' => 'Changing Our Futures - Account Password Change Link',
                'source' => 'cof/views/auth.py + cof/apis/auth.py → password_reset_email',
                'preview' => true,
            ],
            [
                'id' => 'contact_form',
                'title' => 'Contact form → admin',
                'type' => 'support',
                'category' => 'transactional',
                'to' => 'admin@makechoice.org',
                'when' => 'Public contact form submission',
                'subject' => '(User-provided subject)',
                'source' => 'cof/views/home.py + cof/apis/home.py → contact_form_email',
                'preview' => true,
            ],
            [
                'id' => 'forum_answer',
                'title' => 'Forum question answered',
                'type' => 'support',
                'category' => 'automated',
                'to' => 'Forum question author (can_send_email)',
                'when' => 'Cron cof_forum_assistant after AI answer',
                'subject' => 'Your Question Has Been Answered - MakeChoice.org',
                'source' => 'cof/ai_forum_assistant.py → send_notification_email',
                'cron_id' => 'cof_forum_assistant',
                'schedule' => '0 */6 * * *',
                'preview' => true,
            ],
            [
                'id' => 'compatibility_invite',
                'title' => 'Compatibility invite sent',
                'type' => 'support',
                'category' => 'transactional',
                'to' => 'Invitee',
                'when' => 'Member sends compatibility invite',
                'subject' => 'Changing Our Futures - Account UPDATE',
                'source' => 'cof/views/home.py → compatibility_invite_email',
                'preview' => true,
            ],
            [
                'id' => 'compatibility_accepted',
                'title' => 'Compatibility invite accepted',
                'type' => 'support',
                'category' => 'transactional',
                'to' => 'Original inviter',
                'when' => 'Invitee accepts',
                'subject' => 'Changing Our Futures - Account UPDATE',
                'source' => 'cof/apis/friend_invites_action_api.py → compatibility_accepted_email',
                'preview' => true,
            ],
            [
                'id' => 'team_join_submitted',
                'title' => 'Team join request (user)',
                'type' => 'support',
                'category' => 'transactional',
                'to' => 'Requesting user',
                'when' => 'User submits team join request',
                'subject' => 'Team Join Request',
                'source' => 'cof/apis/admin.py → team_join_submitted_email',
                'preview' => true,
            ],
            [
                'id' => 'team_join_admin_review',
                'title' => 'Team join request (admin review)',
                'type' => 'support',
                'category' => 'transactional',
                'to' => 'Team admins with can_send_email',
                'when' => 'New join request pending review',
                'subject' => 'Team Join Request - Admin Notification',
                'source' => 'cof/apis/admin.py → team_join_admin_review_email',
                'preview' => true,
            ],
            [
                'id' => 'team_admin_assigned',
                'title' => 'Team admin assignment',
                'type' => 'support',
                'category' => 'transactional',
                'to' => 'Newly assigned team admin',
                'when' => 'Role change to company admin',
                'subject' => 'Changing Our Futures - Account UPDATE',
                'source' => 'cof/views/admin.py → team_admin_assigned_email',
                'preview' => true,
            ],
            [
                'id' => 'team_member_removal',
                'title' => 'Team member removal',
                'type' => 'support',
                'category' => 'transactional',
                'to' => 'Removed team member',
                'when' => 'Member leaves or is removed from team',
                'subject' => 'Changing Our Futures - Account UPDATE',
                'source' => 'cof/views/admin.py + cof/apis/admin.py → team_member_removal_email',
                'preview' => true,
            ],
            [
                'id' => 'poll_winner',
                'title' => 'Poll / scholarship winner',
                'type' => 'support',
                'category' => 'transactional',
                'to' => 'Winner (CC prmail2100@gmail.com)',
                'when' => 'Admin triggers win_mail',
                'subject' => 'Changing Our Futures - MakeChoice.org',
                'source' => 'cof/views/admin.py → poll_winner_email',
                'preview' => true,
            ],
        ];
    }
}

if (!function_exists('buildMakechoiceEmailPreview')) {
    /**
     * @return array{subject:string, html:string}|null
     */
    function buildMakechoiceEmailPreview(string $templateId): ?array
    {
        $templateId = trim($templateId);
        if ($templateId === '') {
            return null;
        }

        $py = <<<'PY'
import importlib.util, json, sys
path = "/var/www/cof/cof/utils/email_templates.py"
spec = importlib.util.spec_from_file_location("mc_email_templates", path)
mod = importlib.util.module_from_spec(spec)
spec.loader.exec_module(mod)
tid = sys.argv[1]
if tid not in mod.EMAIL_PREVIEW_REGISTRY:
    sys.exit(2)
subj, _body, html = mod.build_email_preview(tid)
print(json.dumps({"subject": subj, "html": html}, ensure_ascii=False))
PY;

        $cmd = ['/usr/bin/python3', '-c', $py, $templateId];
        $descriptors = [
            0 => ['pipe', 'r'],
            1 => ['pipe', 'w'],
            2 => ['pipe', 'w'],
        ];
        $proc = @proc_open($cmd, $descriptors, $pipes, '/var/www/cof', null);
        if (!is_resource($proc)) {
            return null;
        }
        fclose($pipes[0]);
        $stdout = stream_get_contents($pipes[1]);
        fclose($pipes[1]);
        fclose($pipes[2]);
        $code = proc_close($proc);
        if ($code === 0 && is_string($stdout) && trim($stdout) !== '') {
            $payload = json_decode(trim($stdout), true);
            if (is_array($payload) && !empty($payload['html'])) {
                return [
                    'subject' => (string) ($payload['subject'] ?? ''),
                    'html' => (string) $payload['html'],
                ];
            }
        }

        // PHP fallbacks for campaigns not yet in EMAIL_PREVIEW_REGISTRY
        $fallbacks = [
            'activation_reminder' => [
                'subject' => 'Changing Our Futures - Account Activation Reminder',
                'html' => '<!DOCTYPE html><html><body style="font-family:Arial,sans-serif;padding:24px">'
                    . '<h2>Activate your MakeChoice account</h2><p>Hi Alex,</p>'
                    . '<p>Your account is still waiting to be activated. Open the link from your signup email or request a new confirmation link.</p>'
                    . '<p><a href="https://www.makechoice.org" style="background:#0f766e;color:#fff;padding:12px 20px;text-decoration:none;border-radius:6px">Open MakeChoice</a></p>'
                    . '</body></html>',
            ],
            'donation_receipt' => [
                'subject' => 'Thank You for Your $50.00 Donation to Changing Our Futures',
                'html' => '<!DOCTYPE html><html><body style="font-family:Arial,sans-serif;padding:24px">'
                    . '<h2>Thank you for your donation</h2><p>Hi Alex,</p>'
                    . '<p>We received your <strong>$50.00</strong> donation to Changing Our Futures / MakeChoice.</p>'
                    . '<p>This email is your receipt for your records.</p></body></html>',
            ],
            'feature_compatibility' => [
                'subject' => 'See how you connect with family and friends – MakeChoice.org',
                'html' => '<!DOCTYPE html><html><body style="font-family:Arial,sans-serif;padding:24px">'
                    . '<h2>Try Compatibility</h2><p>Hi Alex,</p>'
                    . '<p>Invite family or friends to see how your personalities connect on MakeChoice.</p>'
                    . '<p><a href="https://www.makechoice.org" style="background:#0f766e;color:#fff;padding:12px 20px;text-decoration:none;border-radius:6px">Explore Compatibility</a></p>'
                    . '</body></html>',
            ],
            'feature_career' => [
                'subject' => 'Your personality-based career report – MakeChoice.org',
                'html' => '<!DOCTYPE html><html><body style="font-family:Arial,sans-serif;padding:24px">'
                    . '<h2>Your career report is ready to explore</h2><p>Hi Alex,</p>'
                    . '<p>See career paths that fit your MakeChoice personality profile.</p>'
                    . '<p><a href="https://www.makechoice.org" style="background:#0f766e;color:#fff;padding:12px 20px;text-decoration:none;border-radius:6px">Open career report</a></p>'
                    . '</body></html>',
            ],
        ];

        return $fallbacks[$templateId] ?? null;
    }
}
