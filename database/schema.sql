-- Supabase PostgreSQL Database Schema for FlutterJobs Platform

-- Enable UUID extension if not enabled
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 1. Jobs Table
CREATE TABLE IF NOT EXISTS jobs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    title VARCHAR(255) NOT NULL,
    company VARCHAR(255) NOT NULL,
    location VARCHAR(255) DEFAULT 'Remote',
    job_type VARCHAR(50) NOT NULL CHECK (job_type IN ('REMOTE', 'FULLTIME', 'HYBRID', 'CONTRACT')),
    category VARCHAR(100) DEFAULT 'Software Development',
    tech_stack TEXT[] DEFAULT ARRAY[]::TEXT[],
    description TEXT,
    requirements TEXT[] DEFAULT ARRAY[]::TEXT[],
    salary_range VARCHAR(100),
    apply_type VARCHAR(20) NOT NULL CHECK (apply_type IN ('LINK', 'EMAIL')),
    apply_url TEXT,
    apply_email VARCHAR(255),
    source_name VARCHAR(100),
    source_url TEXT UNIQUE,
    posted_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Index for efficient querying by job type and search filters
CREATE INDEX IF NOT EXISTS idx_jobs_job_type ON jobs(job_type);
CREATE INDEX IF NOT EXISTS idx_jobs_posted_at ON jobs(posted_at DESC);
CREATE INDEX IF NOT EXISTS idx_jobs_tech_stack ON jobs USING GIN (tech_stack);

-- 2. Users Table
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email VARCHAR(255) UNIQUE NOT NULL,
    full_name VARCHAR(255) NOT NULL,
    headline VARCHAR(255),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 3. Master Resumes Table
CREATE TABLE IF NOT EXISTS master_resumes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(255) DEFAULT 'Master Resume',
    summary TEXT,
    contact_email VARCHAR(255),
    phone VARCHAR(50),
    github_url TEXT,
    linkedin_url TEXT,
    portfolio_url TEXT,
    skills JSONB DEFAULT '[]'::jsonb,        -- Array of skills e.g. ["Flutter", "Dart", "BLoC", "REST APIs"]
    experiences JSONB DEFAULT '[]'::jsonb,   -- Array of work experience objects
    projects JSONB DEFAULT '[]'::jsonb,      -- Array of project objects
    education JSONB DEFAULT '[]'::jsonb,     -- Array of education objects
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 4. Job Applications Table
CREATE TABLE IF NOT EXISTS applications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    job_id UUID REFERENCES jobs(id) ON DELETE CASCADE,
    status VARCHAR(50) DEFAULT 'APPLIED' CHECK (status IN ('APPLIED', 'SAVED', 'INTERVIEWING', 'REJECTED', 'OFFER')),
    applied_via VARCHAR(20) CHECK (applied_via IN ('LINK', 'EMAIL')),
    tailored_resume_url TEXT,
    applied_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Index on user applications
CREATE INDEX IF NOT EXISTS idx_applications_user ON applications(user_id);
