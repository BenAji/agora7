-- AGORA Database Migration 002: Enable Row Level Security (RLS)
-- This migration implements comprehensive security policies for all tables

BEGIN;

-- =====================================================================================
-- ENABLE ROW LEVEL SECURITY ON ALL TABLES
-- =====================================================================================

ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE companies ENABLE ROW LEVEL SECURITY;
ALTER TABLE events ENABLE ROW LEVEL SECURITY;
ALTER TABLE event_companies ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_subscriptions ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_event_responses ENABLE ROW LEVEL SECURITY;
ALTER TABLE executive_assistant_assignments ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_company_order ENABLE ROW LEVEL SECURITY;
ALTER TABLE weather_cache ENABLE ROW LEVEL SECURITY;

-- =====================================================================================
-- HELPER FUNCTIONS FOR AUTHENTICATION
-- =====================================================================================

-- Function to get current user ID from JWT
CREATE OR REPLACE FUNCTION auth_user_id() 
RETURNS UUID AS $$
BEGIN
  RETURN (auth.jwt() ->> 'sub')::UUID;
EXCEPTION
  WHEN OTHERS THEN
    RETURN NULL;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to get current user role
CREATE OR REPLACE FUNCTION auth_user_role() 
RETURNS TEXT AS $$
DECLARE
  user_role TEXT;
BEGIN
  SELECT role INTO user_role 
  FROM users 
  WHERE id = auth_user_id();
  
  RETURN COALESCE(user_role, 'unauthenticated');
EXCEPTION
  WHEN OTHERS THEN
    RETURN 'unauthenticated';
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to check if user is an executive assistant for another user
CREATE OR REPLACE FUNCTION is_executive_assistant_for(target_user_id UUID) 
RETURNS BOOLEAN AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1 
    FROM executive_assistant_assignments 
    WHERE assistant_id = auth_user_id() 
      AND user_id = target_user_id 
      AND is_active = TRUE
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- =====================================================================================
-- USERS TABLE POLICIES
-- =====================================================================================

-- Users can view their own profile + EAs can view assigned users
CREATE POLICY "Users can view own profile and EAs can view assigned users" ON users
FOR SELECT USING (
  id = auth_user_id() OR
  is_executive_assistant_for(id)
);

-- Users can update their own profile
CREATE POLICY "Users can update own profile" ON users
FOR UPDATE USING (id = auth_user_id());

-- Only allow user creation during registration (handled by auth triggers)
CREATE POLICY "Allow user registration" ON users
FOR INSERT WITH CHECK (id = auth_user_id());

-- =====================================================================================
-- COMPANIES TABLE POLICIES
-- =====================================================================================

-- All authenticated users can view companies (needed for subscriptions)
CREATE POLICY "Authenticated users can view companies" ON companies
FOR SELECT USING (auth_user_id() IS NOT NULL);

-- Only service role can modify companies (admin functions)
CREATE POLICY "Service role can modify companies" ON companies
FOR ALL USING (auth.role() = 'service_role');

-- =====================================================================================
-- EVENTS TABLE POLICIES
-- =====================================================================================

-- Users can view events based on their subscriptions
CREATE POLICY "Users can view events they have access to" ON events
FOR SELECT USING (
  auth_user_id() IS NOT NULL AND (
    -- Check if user has subscription to any company participating in this event
    EXISTS (
      SELECT 1 
      FROM event_companies ec
      JOIN companies c ON ec.company_id = c.id
      JOIN user_subscriptions us ON c.gics_subsector = us.subsector
      WHERE ec.event_id = events.id 
        AND us.user_id = auth_user_id() 
        AND us.is_active = TRUE
        AND us.payment_status = 'paid'
    )
    OR
    -- Executive assistants can view events for their assigned users
    EXISTS (
      SELECT 1 
      FROM event_companies ec
      JOIN companies c ON ec.company_id = c.id
      JOIN user_subscriptions us ON c.gics_subsector = us.subsector
      JOIN executive_assistant_assignments eaa ON us.user_id = eaa.user_id
      WHERE ec.event_id = events.id 
        AND eaa.assistant_id = auth_user_id() 
        AND eaa.is_active = TRUE
        AND us.is_active = TRUE
        AND us.payment_status = 'paid'
    )
  )
);

-- Only service role can modify events
CREATE POLICY "Service role can modify events" ON events
FOR ALL USING (auth.role() = 'service_role');

-- =====================================================================================
-- EVENT_COMPANIES TABLE POLICIES
-- =====================================================================================

-- Users can view event-company relationships for events they have access to
CREATE POLICY "Users can view event companies for accessible events" ON event_companies
FOR SELECT USING (
  auth_user_id() IS NOT NULL AND (
    -- User has subscription to the company's sector
    EXISTS (
      SELECT 1 
      FROM companies c
      JOIN user_subscriptions us ON c.gics_subsector = us.subsector
      WHERE c.id = event_companies.company_id 
        AND us.user_id = auth_user_id() 
        AND us.is_active = TRUE
        AND us.payment_status = 'paid'
    )
    OR
    -- Executive assistant for users with subscriptions
    EXISTS (
      SELECT 1 
      FROM companies c
      JOIN user_subscriptions us ON c.gics_subsector = us.subsector
      JOIN executive_assistant_assignments eaa ON us.user_id = eaa.user_id
      WHERE c.id = event_companies.company_id 
        AND eaa.assistant_id = auth_user_id() 
        AND eaa.is_active = TRUE
        AND us.is_active = TRUE
        AND us.payment_status = 'paid'
    )
  )
);

-- Only service role can modify event-company relationships
CREATE POLICY "Service role can modify event companies" ON event_companies
FOR ALL USING (auth.role() = 'service_role');

-- =====================================================================================
-- USER_SUBSCRIPTIONS TABLE POLICIES
-- =====================================================================================

-- Users can view and manage their own subscriptions
CREATE POLICY "Users can manage own subscriptions" ON user_subscriptions
FOR ALL USING (user_id = auth_user_id());

-- Executive assistants can view and manage subscriptions for assigned users
CREATE POLICY "EAs can manage assigned user subscriptions" ON user_subscriptions
FOR ALL USING (is_executive_assistant_for(user_id));

-- =====================================================================================
-- USER_EVENT_RESPONSES TABLE POLICIES
-- =====================================================================================

-- Users can manage their own event responses
CREATE POLICY "Users can manage own event responses" ON user_event_responses
FOR ALL USING (user_id = auth_user_id());

-- Executive assistants can manage responses for assigned users
CREATE POLICY "EAs can manage assigned user responses" ON user_event_responses
FOR ALL USING (is_executive_assistant_for(user_id));

-- =====================================================================================
-- EXECUTIVE_ASSISTANT_ASSIGNMENTS TABLE POLICIES
-- =====================================================================================

-- Users can view assignments where they are the assistant
CREATE POLICY "EAs can view own assignments" ON executive_assistant_assignments
FOR SELECT USING (assistant_id = auth_user_id());

-- Users can view assignments where they are the assigned user
CREATE POLICY "Users can view assignments for themselves" ON executive_assistant_assignments
FOR SELECT USING (user_id = auth_user_id());

-- Only Investment Analysts can create/modify EA assignments
CREATE POLICY "Investment Analysts can manage EA assignments" ON executive_assistant_assignments
FOR ALL USING (
  user_id = auth_user_id() AND 
  auth_user_role() = 'investment_analyst'
);

-- =====================================================================================
-- NOTIFICATIONS TABLE POLICIES
-- =====================================================================================

-- Users can view and manage their own notifications
CREATE POLICY "Users can manage own notifications" ON notifications
FOR ALL USING (user_id = auth_user_id());

-- Executive assistants can view notifications for assigned users
CREATE POLICY "EAs can view assigned user notifications" ON notifications
FOR SELECT USING (is_executive_assistant_for(user_id));

-- =====================================================================================
-- USER_COMPANY_ORDER TABLE POLICIES
-- =====================================================================================

-- Users can manage their own company order preferences
CREATE POLICY "Users can manage own company order" ON user_company_order
FOR ALL USING (user_id = auth_user_id());

-- Executive assistants can manage company order for assigned users
CREATE POLICY "EAs can manage assigned user company order" ON user_company_order
FOR ALL USING (is_executive_assistant_for(user_id));

-- =====================================================================================
-- WEATHER_CACHE TABLE POLICIES
-- =====================================================================================

-- All authenticated users can read weather cache (for event locations)
CREATE POLICY "Authenticated users can read weather cache" ON weather_cache
FOR SELECT USING (auth_user_id() IS NOT NULL);

-- Only service role can manage weather cache
CREATE POLICY "Service role can manage weather cache" ON weather_cache
FOR INSERT WITH CHECK (auth.role() = 'service_role');

CREATE POLICY "Service role can update weather cache" ON weather_cache
FOR UPDATE USING (auth.role() = 'service_role');

CREATE POLICY "Service role can delete weather cache" ON weather_cache
FOR DELETE USING (auth.role() = 'service_role');

-- =====================================================================================
-- ADDITIONAL SECURITY CONSTRAINTS
-- =====================================================================================

-- Note: Role validation will be handled in application logic and triggers
-- CHECK constraints cannot use subqueries in PostgreSQL

COMMIT;
