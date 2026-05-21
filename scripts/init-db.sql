-- Initialize Financial Health Calculator Database

-- Create schemas
CREATE SCHEMA IF NOT EXISTS public;

-- Enable extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pg_trgm";

-- Create users table
CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    hashed_password VARCHAR(255) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create finances table
CREATE TABLE IF NOT EXISTS finances (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    monthly_income DECIMAL(10, 2) NOT NULL,
    monthly_expenses DECIMAL(10, 2) NOT NULL,
    monthly_savings DECIMAL(10, 2),
    total_debt DECIMAL(10, 2),
    total_assets DECIMAL(10, 2),
    financial_health_score DECIMAL(5, 2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create indexes for better performance
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_username ON users(username);
CREATE INDEX idx_finances_user_id ON finances(user_id);
CREATE INDEX idx_finances_created_at ON finances(created_at);

-- Create audit log table
CREATE TABLE IF NOT EXISTS audit_logs (
    id SERIAL PRIMARY KEY,
    action VARCHAR(50) NOT NULL,
    table_name VARCHAR(50) NOT NULL,
    record_id INTEGER,
    user_id INTEGER REFERENCES users(id) ON DELETE SET NULL,
    changes JSONB,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_audit_logs_user_id ON audit_logs(user_id);
CREATE INDEX idx_audit_logs_created_at ON audit_logs(created_at);

-- Grant permissions
GRANT ALL PRIVILEGES ON DATABASE financial_health TO financialuser;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO financialuser;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO financialuser;

-- Insert sample data for testing
INSERT INTO users (username, email, hashed_password, is_active)
VALUES (
    'testuser',
    'test@financial-health.local',
    '$2b$12$abcdefghijklmnopqrstuvwxyz1234567890',
    TRUE
) ON CONFLICT DO NOTHING;

COMMIT;
