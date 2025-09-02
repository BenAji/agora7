-- AGORA Database Migration 003: Create Business Logic Functions
-- This migration implements key business logic functions for the AGORA platform

BEGIN;

-- =====================================================================================
-- SUBSCRIPTION MANAGEMENT FUNCTIONS
-- =====================================================================================

-- Function to check if user has valid subscription for a specific subsector
CREATE OR REPLACE FUNCTION has_valid_subscription(
  p_user_id UUID,
  p_subsector TEXT
) RETURNS BOOLEAN AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1 
    FROM user_subscriptions 
    WHERE user_id = p_user_id 
      AND subsector = p_subsector 
      AND is_active = TRUE 
      AND payment_status = 'paid'
      AND (expires_at IS NULL OR expires_at > NOW())
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to get user's accessible events based on subscriptions
CREATE OR REPLACE FUNCTION get_user_events(
  p_user_id UUID,
  p_start_date TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  p_end_date TIMESTAMP WITH TIME ZONE DEFAULT NOW() + INTERVAL '30 days'
) RETURNS TABLE (
  event_id UUID,
  event_title VARCHAR(255),
  event_description TEXT,
  start_date TIMESTAMP WITH TIME ZONE,
  end_date TIMESTAMP WITH TIME ZONE,
  location_type VARCHAR(50),
  participating_companies JSONB
) AS $$
BEGIN
  RETURN QUERY
  SELECT DISTINCT
    e.id,
    e.title,
    e.description,
    e.start_date,
    e.end_date,
    e.location_type,
    COALESCE(
      (
        SELECT jsonb_agg(
          jsonb_build_object(
            'id', c.id,
            'ticker_symbol', c.ticker_symbol,
            'company_name', c.company_name,
            'gics_sector', c.gics_sector,
            'gics_subsector', c.gics_subsector,
            'role', ec.company_role
          )
        )
        FROM event_companies ec
        JOIN companies c ON ec.company_id = c.id
        WHERE ec.event_id = e.id
      ),
      '[]'::jsonb
    )
  FROM events e
  JOIN event_companies ec ON e.id = ec.event_id
  JOIN companies c ON ec.company_id = c.id
  WHERE e.start_date >= p_start_date
    AND e.start_date <= p_end_date
    AND e.is_active = TRUE
    AND has_valid_subscription(p_user_id, c.gics_subsector)
  ORDER BY e.start_date;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to create or update user subscription
CREATE OR REPLACE FUNCTION upsert_user_subscription(
  p_user_id UUID,
  p_subsector TEXT,
  p_stripe_subscription_id TEXT DEFAULT NULL,
  p_stripe_customer_id TEXT DEFAULT NULL,
  p_expires_at TIMESTAMP WITH TIME ZONE DEFAULT NULL
) RETURNS UUID AS $$
DECLARE
  subscription_id UUID;
BEGIN
  -- Insert or update subscription
  INSERT INTO user_subscriptions (
    user_id, 
    subsector, 
    payment_status, 
    is_active,
    stripe_subscription_id,
    stripe_customer_id,
    expires_at
  ) VALUES (
    p_user_id, 
    p_subsector, 
    'pending', 
    FALSE,
    p_stripe_subscription_id,
    p_stripe_customer_id,
    p_expires_at
  )
  ON CONFLICT (user_id, subsector) 
  DO UPDATE SET
    stripe_subscription_id = EXCLUDED.stripe_subscription_id,
    stripe_customer_id = EXCLUDED.stripe_customer_id,
    expires_at = EXCLUDED.expires_at,
    updated_at = NOW()
  RETURNING id INTO subscription_id;
  
  RETURN subscription_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to activate subscription (called from Stripe webhook)
CREATE OR REPLACE FUNCTION activate_subscription(
  p_stripe_subscription_id TEXT
) RETURNS BOOLEAN AS $$
DECLARE
  updated_count INTEGER;
BEGIN
  UPDATE user_subscriptions 
  SET 
    payment_status = 'paid',
    is_active = TRUE,
    updated_at = NOW()
  WHERE stripe_subscription_id = p_stripe_subscription_id;
  
  GET DIAGNOSTICS updated_count = ROW_COUNT;
  
  RETURN updated_count > 0;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- =====================================================================================
-- EVENT RESPONSE MANAGEMENT FUNCTIONS
-- =====================================================================================

-- Function to create or update event response (RSVP)
CREATE OR REPLACE FUNCTION upsert_event_response(
  p_user_id UUID,
  p_event_id UUID,
  p_response_status TEXT,
  p_notes TEXT DEFAULT NULL
) RETURNS UUID AS $$
DECLARE
  response_id UUID;
  event_accessible BOOLEAN;
BEGIN
  -- Check if user has access to this event
  SELECT EXISTS (
    SELECT 1 
    FROM events e
    JOIN event_companies ec ON e.id = ec.event_id
    JOIN companies c ON ec.company_id = c.id
    WHERE e.id = p_event_id
      AND has_valid_subscription(p_user_id, c.gics_subsector)
  ) INTO event_accessible;
  
  IF NOT event_accessible THEN
    RAISE EXCEPTION 'User does not have access to this event';
  END IF;
  
  -- Insert or update response
  INSERT INTO user_event_responses (
    user_id, 
    event_id, 
    response_status, 
    notes
  ) VALUES (
    p_user_id, 
    p_event_id, 
    p_response_status, 
    p_notes
  )
  ON CONFLICT (user_id, event_id) 
  DO UPDATE SET
    response_status = EXCLUDED.response_status,
    notes = EXCLUDED.notes,
    updated_at = NOW()
  RETURNING id INTO response_id;
  
  RETURN response_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to get event attendance summary
CREATE OR REPLACE FUNCTION get_event_attendance(
  p_event_id UUID
) RETURNS TABLE (
  attending_count INTEGER,
  not_attending_count INTEGER,
  pending_count INTEGER,
  total_responses INTEGER
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    COALESCE(SUM(CASE WHEN response_status = 'attending' THEN 1 ELSE 0 END), 0)::INTEGER,
    COALESCE(SUM(CASE WHEN response_status = 'not_attending' THEN 1 ELSE 0 END), 0)::INTEGER,
    COALESCE(SUM(CASE WHEN response_status = 'pending' THEN 1 ELSE 0 END), 0)::INTEGER,
    COALESCE(COUNT(*), 0)::INTEGER
  FROM user_event_responses
  WHERE event_id = p_event_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- =====================================================================================
-- EXECUTIVE ASSISTANT FUNCTIONS
-- =====================================================================================

-- Function to create executive assistant assignment
CREATE OR REPLACE FUNCTION assign_executive_assistant(
  p_user_id UUID,
  p_assistant_id UUID,
  p_permissions JSONB DEFAULT '{"rsvp": true, "subscribe": true, "view_calendar": true}'
) RETURNS UUID AS $$
DECLARE
  assignment_id UUID;
  user_role TEXT;
  assistant_role TEXT;
BEGIN
  -- Verify roles
  SELECT role INTO user_role FROM users WHERE id = p_user_id;
  SELECT role INTO assistant_role FROM users WHERE id = p_assistant_id;
  
  IF user_role != 'investment_analyst' THEN
    RAISE EXCEPTION 'Only investment analysts can have executive assistants';
  END IF;
  
  IF assistant_role != 'executive_assistant' THEN
    RAISE EXCEPTION 'Only executive assistants can be assigned';
  END IF;
  
  -- Create assignment
  INSERT INTO executive_assistant_assignments (
    assistant_id,
    user_id,
    permissions
  ) VALUES (
    p_assistant_id,
    p_user_id,
    p_permissions
  )
  ON CONFLICT (assistant_id, user_id)
  DO UPDATE SET
    permissions = EXCLUDED.permissions,
    is_active = TRUE,
    updated_at = NOW()
  RETURNING id INTO assignment_id;
  
  RETURN assignment_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to get users assigned to an executive assistant
CREATE OR REPLACE FUNCTION get_assigned_users(
  p_assistant_id UUID
) RETURNS TABLE (
  user_id UUID,
  full_name VARCHAR(255),
  email VARCHAR(255),
  permissions JSONB,
  assigned_at TIMESTAMP WITH TIME ZONE
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    u.id,
    u.full_name,
    u.email,
    eaa.permissions,
    eaa.created_at
  FROM executive_assistant_assignments eaa
  JOIN users u ON eaa.user_id = u.id
  WHERE eaa.assistant_id = p_assistant_id
    AND eaa.is_active = TRUE
    AND u.is_active = TRUE
  ORDER BY u.full_name;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- =====================================================================================
-- NOTIFICATION FUNCTIONS
-- =====================================================================================

-- Function to create notification
CREATE OR REPLACE FUNCTION create_notification(
  p_user_id UUID,
  p_title TEXT,
  p_message TEXT,
  p_notification_type TEXT,
  p_related_id UUID DEFAULT NULL
) RETURNS UUID AS $$
DECLARE
  notification_id UUID;
BEGIN
  INSERT INTO notifications (
    user_id,
    title,
    message,
    notification_type,
    related_id
  ) VALUES (
    p_user_id,
    p_title,
    p_message,
    p_notification_type,
    p_related_id
  )
  RETURNING id INTO notification_id;
  
  RETURN notification_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Function to mark notification as read
CREATE OR REPLACE FUNCTION mark_notification_read(
  p_notification_id UUID,
  p_user_id UUID
) RETURNS BOOLEAN AS $$
DECLARE
  updated_count INTEGER;
BEGIN
  UPDATE notifications 
  SET is_read = TRUE
  WHERE id = p_notification_id 
    AND user_id = p_user_id;
  
  GET DIAGNOSTICS updated_count = ROW_COUNT;
  
  RETURN updated_count > 0;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- =====================================================================================
-- COMPANY ORDERING FUNCTIONS
-- =====================================================================================

-- Function to update user's company display order
CREATE OR REPLACE FUNCTION update_company_order(
  p_user_id UUID,
  p_company_orders JSONB -- Array of {company_id: UUID, display_order: INTEGER}
) RETURNS INTEGER AS $$
DECLARE
  company_order RECORD;
  updated_count INTEGER := 0;
BEGIN
  -- Loop through the provided company orders
  FOR company_order IN 
    SELECT 
      (item->>'company_id')::UUID as company_id,
      (item->>'display_order')::INTEGER as display_order
    FROM jsonb_array_elements(p_company_orders) as item
  LOOP
    -- Insert or update company order
    INSERT INTO user_company_order (
      user_id,
      company_id,
      display_order
    ) VALUES (
      p_user_id,
      company_order.company_id,
      company_order.display_order
    )
    ON CONFLICT (user_id, company_id)
    DO UPDATE SET
      display_order = EXCLUDED.display_order,
      updated_at = NOW();
    
    updated_count := updated_count + 1;
  END LOOP;
  
  RETURN updated_count;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- =====================================================================================
-- ANALYTICS AND REPORTING FUNCTIONS
-- =====================================================================================

-- Function to get user subscription summary
CREATE OR REPLACE FUNCTION get_user_subscription_summary(
  p_user_id UUID
) RETURNS TABLE (
  total_subscriptions INTEGER,
  active_subscriptions INTEGER,
  pending_subscriptions INTEGER,
  sectors JSONB
) AS $$
BEGIN
  RETURN QUERY
  SELECT 
    COUNT(*)::INTEGER as total_subscriptions,
    SUM(CASE WHEN is_active = TRUE AND payment_status = 'paid' THEN 1 ELSE 0 END)::INTEGER as active_subscriptions,
    SUM(CASE WHEN payment_status = 'pending' THEN 1 ELSE 0 END)::INTEGER as pending_subscriptions,
    COALESCE(
      jsonb_agg(
        jsonb_build_object(
          'subsector', subsector,
          'payment_status', payment_status,
          'is_active', is_active,
          'expires_at', expires_at
        )
      ) FILTER (WHERE subsector IS NOT NULL),
      '[]'::jsonb
    ) as sectors
  FROM user_subscriptions
  WHERE user_id = p_user_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

COMMIT;
