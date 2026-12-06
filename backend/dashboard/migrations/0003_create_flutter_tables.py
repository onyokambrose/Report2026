from django.db import migrations


CREATE_TABLES = """
CREATE TABLE IF NOT EXISTS users (
    id VARCHAR(64) PRIMARY KEY,
    full_name VARCHAR(200) NOT NULL,
    phone VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(200) NOT NULL UNIQUE,
    password_salt VARCHAR(200) NOT NULL,
    password_hash VARCHAR(200) NOT NULL,
    location TEXT NOT NULL DEFAULT '',
    profile_info TEXT NOT NULL DEFAULT '',
    created_at TIMESTAMPTZ NOT NULL,
    is_admin BOOLEAN NOT NULL DEFAULT FALSE,
    profile_image_path TEXT NULL
);

CREATE TABLE IF NOT EXISTS reports (
    id VARCHAR(64) PRIMARY KEY,
    user_id VARCHAR(64) NOT NULL,
    report_type VARCHAR(100) NOT NULL,
    category VARCHAR(100) NOT NULL,
    subcategory VARCHAR(150) NOT NULL,
    title VARCHAR(250) NOT NULL,
    description TEXT NOT NULL,
    priority VARCHAR(30) NOT NULL,
    contact VARCHAR(200) NOT NULL DEFAULT '',
    latitude DOUBLE PRECISION NULL,
    longitude DOUBLE PRECISION NULL,
    location_description TEXT NOT NULL DEFAULT '',
    manual_area VARCHAR(200) NOT NULL DEFAULT '',
    manual_town VARCHAR(200) NOT NULL DEFAULT '',
    manual_parish VARCHAR(200) NOT NULL DEFAULT '',
    manual_district VARCHAR(200) NOT NULL DEFAULT '',
    manual_landmark VARCHAR(200) NOT NULL DEFAULT '',
    manual_directions TEXT NOT NULL DEFAULT '',
    attachment_paths TEXT[] NOT NULL DEFAULT ARRAY[]::TEXT[],
    status VARCHAR(30) NOT NULL DEFAULT 'pending',
    dynamic_fields JSONB NOT NULL DEFAULT '{}'::JSONB,
    created_at TIMESTAMPTZ NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL
);

CREATE TABLE IF NOT EXISTS report_updates (
    id BIGSERIAL PRIMARY KEY,
    report_id VARCHAR(64) NOT NULL,
    status VARCHAR(30) NOT NULL,
    description TEXT NOT NULL,
    timestamp TIMESTAMPTZ NOT NULL
);

CREATE TABLE IF NOT EXISTS notifications (
    id VARCHAR(64) PRIMARY KEY,
    user_id VARCHAR(64) NOT NULL,
    title VARCHAR(250) NOT NULL,
    message TEXT NOT NULL,
    type VARCHAR(50) NOT NULL,
    report_id VARCHAR(64) NULL,
    read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL
);

CREATE TABLE IF NOT EXISTS messages (
    id BIGSERIAL PRIMARY KEY,
    user_id VARCHAR(64) NOT NULL,
    sender VARCHAR(10) NOT NULL,
    body TEXT NOT NULL,
    read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL
);

CREATE TABLE IF NOT EXISTS notification_comments (
    id BIGSERIAL PRIMARY KEY,
    notification_id VARCHAR(64) NOT NULL,
    user_id VARCHAR(64) NOT NULL,
    sender VARCHAR(10) NOT NULL,
    body TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL
);

CREATE TABLE IF NOT EXISTS system_settings (
    id INTEGER PRIMARY KEY DEFAULT 1,
    app_name VARCHAR(120) NOT NULL DEFAULT 'ReportLink',
    support_email VARCHAR(200) NOT NULL DEFAULT '',
    support_phone VARCHAR(50) NOT NULL DEFAULT '',
    maintenance_mode BOOLEAN NOT NULL DEFAULT FALSE,
    maintenance_message TEXT NOT NULL DEFAULT 'The application is under maintenance. We apologize for the inconvenience.',
    emergency_number VARCHAR(40) NOT NULL DEFAULT '',
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS reports_user_id_idx
    ON reports(user_id);

CREATE INDEX IF NOT EXISTS reports_created_at_idx
    ON reports(created_at DESC);

CREATE INDEX IF NOT EXISTS report_updates_report_id_idx
    ON report_updates(report_id);

CREATE INDEX IF NOT EXISTS notifications_user_id_idx
    ON notifications(user_id);

CREATE INDEX IF NOT EXISTS messages_user_id_idx
    ON messages(user_id);

CREATE INDEX IF NOT EXISTS notification_comments_notification_id_idx
    ON notification_comments(notification_id);
"""


class Migration(migrations.Migration):

    dependencies = [
        ("dashboard", "0002_message_notificationcomment_systemsettings_and_more"),
    ]

    operations = [
        migrations.RunSQL(
            sql=CREATE_TABLES,
            reverse_sql=migrations.RunSQL.noop,
        ),
    ]
