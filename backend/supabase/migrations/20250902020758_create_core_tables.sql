-- AGORA Database Migration 001: Create Core Tables
-- This migration creates the foundational tables for the AGORA Investment Platform

BEGIN;

-- Enable required extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Create audit function for updated_at timestamps
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- =====================================================================================
-- CORE TABLE 1: USERS
-- Supports Investment Analysts and Executive Assistants with role-based access
-- =====================================================================================
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email VARCHAR(255) UNIQUE NOT NULL,
  full_name VARCHAR(255) NOT NULL,
  role VARCHAR(50) NOT NULL DEFAULT 'investment_analyst',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  is_active BOOLEAN DEFAULT TRUE,
  preferences JSONB DEFAULT '{}',
  last_login TIMESTAMP WITH TIME ZONE,
  
  -- User Story Constraints
  CONSTRAINT check_email_format CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'),
  CONSTRAINT check_valid_role CHECK (role IN ('investment_analyst', 'executive_assistant')),
  CONSTRAINT check_name_length CHECK (length(full_name) >= 2)
);

-- Create updated_at trigger for users
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- =====================================================================================
-- CORE TABLE 2: COMPANIES
-- GICS sector-based company classification for subscription management
-- =====================================================================================
CREATE TABLE companies (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  ticker_symbol VARCHAR(20) UNIQUE NOT NULL,
  company_name VARCHAR(255) NOT NULL,
  gics_sector VARCHAR(100) NOT NULL,
  gics_subsector VARCHAR(100) NOT NULL,
  gics_industry VARCHAR(100),
  gics_sub_industry VARCHAR(100),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  is_active BOOLEAN DEFAULT TRUE,
  classification_status VARCHAR(50) DEFAULT 'complete',
  
  -- Constraints
  CONSTRAINT check_ticker_format CHECK (ticker_symbol ~* '^[A-Z0-9.-]{1,20}$'),
  CONSTRAINT check_company_name_length CHECK (length(company_name) >= 2),
  CONSTRAINT check_classification_status CHECK (classification_status IN ('complete', 'partial', 'pending'))
);

-- Create updated_at trigger for companies
CREATE TRIGGER update_companies_updated_at BEFORE UPDATE ON companies
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- =====================================================================================
-- CORE TABLE 3: EVENTS
-- Event management with location, virtual meeting support, and weather integration
-- =====================================================================================
CREATE TABLE events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title VARCHAR(255) NOT NULL,
  description TEXT,
  start_date TIMESTAMP WITH TIME ZONE NOT NULL,
  end_date TIMESTAMP WITH TIME ZONE NOT NULL,
  location_type VARCHAR(50) NOT NULL DEFAULT 'physical',
  location_details JSONB,
  virtual_details JSONB,
  weather_location VARCHAR(255),
  weather_coordinates JSONB,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  is_active BOOLEAN DEFAULT TRUE,
  event_type VARCHAR(50) DEFAULT 'standard',
  
  -- Constraints
  CONSTRAINT check_date_order CHECK (end_date > start_date),
  CONSTRAINT check_title_length CHECK (length(title) >= 3),
  CONSTRAINT check_location_type CHECK (location_type IN ('physical', 'virtual', 'hybrid')),
  CONSTRAINT check_event_type CHECK (event_type IN ('standard', 'catalyst'))
);

-- Create updated_at trigger for events
CREATE TRIGGER update_events_updated_at BEFORE UPDATE ON events
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- =====================================================================================
-- CORE TABLE 4: EVENT_COMPANIES
-- Many-to-many relationship between events and companies (events can have multiple companies)
-- =====================================================================================
CREATE TABLE event_companies (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  event_id UUID NOT NULL REFERENCES events(id) ON DELETE CASCADE,
  company_id UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
  company_role VARCHAR(50) DEFAULT 'participant',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  -- Constraints
  CONSTRAINT check_company_role CHECK (company_role IN ('host', 'participant', 'sponsor')),
  CONSTRAINT unique_event_company UNIQUE(event_id, company_id)
);

-- =====================================================================================
-- CORE TABLE 5: USER_SUBSCRIPTIONS
-- Subscription management for GICS sectors with payment integration
-- =====================================================================================
CREATE TABLE user_subscriptions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  subsector VARCHAR(100) NOT NULL,
  payment_status VARCHAR(50) DEFAULT 'pending',
  is_active BOOLEAN DEFAULT FALSE,
  expires_at TIMESTAMP WITH TIME ZONE,
  stripe_subscription_id VARCHAR(255),
  stripe_customer_id VARCHAR(255),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  -- Constraints
  CONSTRAINT check_payment_status CHECK (payment_status IN ('pending', 'paid', 'failed', 'cancelled')),
  CONSTRAINT unique_user_subsector UNIQUE(user_id, subsector)
);

-- Create updated_at trigger for user_subscriptions
CREATE TRIGGER update_user_subscriptions_updated_at BEFORE UPDATE ON user_subscriptions
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- =====================================================================================
-- CORE TABLE 6: USER_EVENT_RESPONSES
-- RSVP system with color-coded responses (green/yellow/grey)
-- =====================================================================================
CREATE TABLE user_event_responses (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  event_id UUID NOT NULL REFERENCES events(id) ON DELETE CASCADE,
  response_status VARCHAR(50) DEFAULT 'pending',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  notes TEXT,
  
  -- Constraints for color-coded RSVP system
  CONSTRAINT check_response_status CHECK (response_status IN ('attending', 'not_attending', 'pending')),
  CONSTRAINT unique_user_event_response UNIQUE(user_id, event_id)
);

-- Create updated_at trigger for user_event_responses
CREATE TRIGGER update_user_event_responses_updated_at BEFORE UPDATE ON user_event_responses
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- =====================================================================================
-- CORE TABLE 7: EXECUTIVE_ASSISTANT_ASSIGNMENTS
-- Executive Assistant delegation system for managing multiple users
-- =====================================================================================
CREATE TABLE executive_assistant_assignments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  assistant_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  permissions JSONB DEFAULT '{"rsvp": true, "subscribe": true, "view_calendar": true}',
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  -- Constraints
  CONSTRAINT unique_assistant_user UNIQUE(assistant_id, user_id),
  CONSTRAINT check_different_users CHECK (assistant_id != user_id)
);

-- Create updated_at trigger for executive_assistant_assignments
CREATE TRIGGER update_executive_assistant_assignments_updated_at BEFORE UPDATE ON executive_assistant_assignments
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- =====================================================================================
-- CORE TABLE 8: NOTIFICATIONS
-- Real-time notification system for events, subscriptions, and assignments
-- =====================================================================================
CREATE TABLE notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  title VARCHAR(255) NOT NULL,
  message TEXT NOT NULL,
  notification_type VARCHAR(50) NOT NULL,
  related_id UUID,
  is_read BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  -- Constraints
  CONSTRAINT check_notification_type CHECK (notification_type IN ('event', 'subscription', 'assignment', 'system')),
  CONSTRAINT check_title_length CHECK (length(title) >= 3)
);

-- =====================================================================================
-- CORE TABLE 9: USER_COMPANY_ORDER
-- Drag-and-drop company ordering preferences per user
-- =====================================================================================
CREATE TABLE user_company_order (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  company_id UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
  display_order INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  -- Constraints
  CONSTRAINT unique_user_company UNIQUE(user_id, company_id),
  CONSTRAINT positive_display_order CHECK (display_order >= 0)
);

-- Create updated_at trigger for user_company_order
CREATE TRIGGER update_user_company_order_updated_at BEFORE UPDATE ON user_company_order
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- =====================================================================================
-- CORE TABLE 10: WEATHER_CACHE
-- Cache weather data for physical event locations
-- =====================================================================================
CREATE TABLE weather_cache (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  location_key VARCHAR(255) UNIQUE NOT NULL,
  weather_data JSONB NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  expires_at TIMESTAMP WITH TIME ZONE NOT NULL,
  
  -- Constraints
  CONSTRAINT check_future_expiry CHECK (expires_at > created_at)
);

-- =====================================================================================
-- INDEXES FOR PERFORMANCE OPTIMIZATION
-- =====================================================================================

-- Users indexes
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_is_active ON users(is_active);

-- Companies indexes
CREATE INDEX idx_companies_ticker ON companies(ticker_symbol);
CREATE INDEX idx_companies_gics_sector ON companies(gics_sector);
CREATE INDEX idx_companies_gics_subsector ON companies(gics_subsector);
CREATE INDEX idx_companies_is_active ON companies(is_active);

-- Events indexes
CREATE INDEX idx_events_start_date ON events(start_date);
CREATE INDEX idx_events_end_date ON events(end_date);
CREATE INDEX idx_events_location_type ON events(location_type);
CREATE INDEX idx_events_is_active ON events(is_active);

-- Event companies indexes
CREATE INDEX idx_event_companies_event_id ON event_companies(event_id);
CREATE INDEX idx_event_companies_company_id ON event_companies(company_id);

-- User subscriptions indexes
CREATE INDEX idx_user_subscriptions_user_id ON user_subscriptions(user_id);
CREATE INDEX idx_user_subscriptions_subsector ON user_subscriptions(subsector);
CREATE INDEX idx_user_subscriptions_payment_status ON user_subscriptions(payment_status);
CREATE INDEX idx_user_subscriptions_is_active ON user_subscriptions(is_active);

-- User event responses indexes
CREATE INDEX idx_user_event_responses_user_id ON user_event_responses(user_id);
CREATE INDEX idx_user_event_responses_event_id ON user_event_responses(event_id);
CREATE INDEX idx_user_event_responses_status ON user_event_responses(response_status);

-- Executive assistant assignments indexes
CREATE INDEX idx_ea_assignments_assistant_id ON executive_assistant_assignments(assistant_id);
CREATE INDEX idx_ea_assignments_user_id ON executive_assistant_assignments(user_id);
CREATE INDEX idx_ea_assignments_is_active ON executive_assistant_assignments(is_active);

-- Notifications indexes
CREATE INDEX idx_notifications_user_id ON notifications(user_id);
CREATE INDEX idx_notifications_type ON notifications(notification_type);
CREATE INDEX idx_notifications_is_read ON notifications(is_read);
CREATE INDEX idx_notifications_created_at ON notifications(created_at);

-- User company order indexes
CREATE INDEX idx_user_company_order_user_id ON user_company_order(user_id);
CREATE INDEX idx_user_company_order_company_id ON user_company_order(company_id);
CREATE INDEX idx_user_company_order_display_order ON user_company_order(display_order);

-- Weather cache indexes
CREATE INDEX idx_weather_cache_location_key ON weather_cache(location_key);
CREATE INDEX idx_weather_cache_expires_at ON weather_cache(expires_at);

COMMIT;
