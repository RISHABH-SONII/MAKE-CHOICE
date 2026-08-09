-- Email Bounce Tracking Table
-- Tracks failed email deliveries and bounce history

CREATE TABLE IF NOT EXISTS email_bounce (
    id SERIAL PRIMARY KEY,
    member_email VARCHAR(255) NOT NULL UNIQUE,
    bounce_type VARCHAR(50) NOT NULL,  -- 'hard', 'soft', 'smtp_error', 'unknown'
    bounce_count INTEGER DEFAULT 1,
    error_message TEXT,
    bounce_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_bounce_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    permanently_failed BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Index for faster lookups
CREATE INDEX IF NOT EXISTS idx_email_bounce_email ON email_bounce(member_email);
CREATE INDEX IF NOT EXISTS idx_email_bounce_type ON email_bounce(bounce_type);
CREATE INDEX IF NOT EXISTS idx_email_bounce_count ON email_bounce(bounce_count);

-- Email Preferences Table (granular control)
CREATE TABLE IF NOT EXISTS email_preferences (
    member_id INTEGER PRIMARY KEY REFERENCES member(id) ON DELETE CASCADE,
    receive_forum_answers BOOLEAN DEFAULT TRUE,
    receive_test_reminders BOOLEAN DEFAULT TRUE,
    receive_issue_followups BOOLEAN DEFAULT TRUE,
    receive_compatibility_invites BOOLEAN DEFAULT TRUE,
    receive_team_notifications BOOLEAN DEFAULT TRUE,
    receive_poll_notifications BOOLEAN DEFAULT TRUE,
    receive_marketing BOOLEAN DEFAULT TRUE,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Email Send Log (track all outgoing emails)
CREATE TABLE IF NOT EXISTS email_send_log (
    id SERIAL PRIMARY KEY,
    member_email VARCHAR(255) NOT NULL,
    email_type VARCHAR(100) NOT NULL,
    subject VARCHAR(500),
    sent_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(50) NOT NULL,  -- 'sent', 'failed', 'bounced', 'skipped'
    error_message TEXT,
    opened BOOLEAN DEFAULT FALSE,
    clicked BOOLEAN DEFAULT FALSE
);

CREATE INDEX IF NOT EXISTS idx_email_log_email ON email_send_log(member_email);
CREATE INDEX IF NOT EXISTS idx_email_log_type ON email_send_log(email_type);
CREATE INDEX IF NOT EXISTS idx_email_log_status ON email_send_log(status);
CREATE INDEX IF NOT EXISTS idx_email_log_date ON email_send_log(sent_date);

-- Comments
COMMENT ON TABLE email_bounce IS 'Tracks email delivery failures and bounce history';
COMMENT ON TABLE email_preferences IS 'Granular email notification preferences per user';
COMMENT ON TABLE email_send_log IS 'Complete log of all outgoing emails';

