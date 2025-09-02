-- AGORA Database Migration 004: Seed Development Data
-- This migration creates sample data for development and testing

BEGIN;

-- =====================================================================================
-- SEED USERS (Test Users for Development)
-- =====================================================================================

-- Investment Analysts
INSERT INTO users (id, email, full_name, role, is_active, preferences) VALUES
('550e8400-e29b-41d4-a716-446655440001', 'analyst1@agora.com', 'John Smith', 'investment_analyst', true, '{"calendar_view": "month", "notifications": true}'),
('550e8400-e29b-41d4-a716-446655440002', 'analyst2@agora.com', 'Sarah Johnson', 'investment_analyst', true, '{"calendar_view": "week", "notifications": true}'),
('550e8400-e29b-41d4-a716-446655440003', 'analyst3@agora.com', 'Michael Chen', 'investment_analyst', true, '{"calendar_view": "month", "notifications": false}');

-- Executive Assistants
INSERT INTO users (id, email, full_name, role, is_active, preferences) VALUES
('550e8400-e29b-41d4-a716-446655440010', 'ea1@agora.com', 'Emma Wilson', 'executive_assistant', true, '{"calendar_view": "agenda", "notifications": true}'),
('550e8400-e29b-41d4-a716-446655440011', 'ea2@agora.com', 'David Brown', 'executive_assistant', true, '{"calendar_view": "week", "notifications": true}');

-- =====================================================================================
-- SEED COMPANIES (GICS Sector Representative Companies)
-- =====================================================================================

-- Technology Sector Companies
INSERT INTO companies (id, ticker_symbol, company_name, gics_sector, gics_subsector, gics_industry, is_active) VALUES
('650e8400-e29b-41d4-a716-446655440001', 'AAPL', 'Apple Inc.', 'Information Technology', 'Technology Hardware & Equipment', 'Computers & Peripherals', true),
('650e8400-e29b-41d4-a716-446655440002', 'MSFT', 'Microsoft Corporation', 'Information Technology', 'Software & Services', 'Systems Software', true),
('650e8400-e29b-41d4-a716-446655440003', 'GOOGL', 'Alphabet Inc.', 'Communication Services', 'Media & Entertainment', 'Interactive Media & Services', true),
('650e8400-e29b-41d4-a716-446655440004', 'AMZN', 'Amazon.com Inc.', 'Consumer Discretionary', 'Retailing', 'Internet & Direct Marketing Retail', true);

-- Financial Sector Companies
INSERT INTO companies (id, ticker_symbol, company_name, gics_sector, gics_subsector, gics_industry, is_active) VALUES
('650e8400-e29b-41d4-a716-446655440005', 'JPM', 'JPMorgan Chase & Co.', 'Financials', 'Banks', 'Diversified Banks', true),
('650e8400-e29b-41d4-a716-446655440006', 'BAC', 'Bank of America Corp.', 'Financials', 'Banks', 'Diversified Banks', true),
('650e8400-e29b-41d4-a716-446655440007', 'GS', 'Goldman Sachs Group Inc.', 'Financials', 'Capital Markets', 'Investment Banking & Brokerage', true);

-- Healthcare Sector Companies
INSERT INTO companies (id, ticker_symbol, company_name, gics_sector, gics_subsector, gics_industry, is_active) VALUES
('650e8400-e29b-41d4-a716-446655440008', 'JNJ', 'Johnson & Johnson', 'Health Care', 'Pharmaceuticals & Biotechnology', 'Pharmaceuticals', true),
('650e8400-e29b-41d4-a716-446655440009', 'PFE', 'Pfizer Inc.', 'Health Care', 'Pharmaceuticals & Biotechnology', 'Pharmaceuticals', true);

-- Energy Sector Companies
INSERT INTO companies (id, ticker_symbol, company_name, gics_sector, gics_subsector, gics_industry, is_active) VALUES
('650e8400-e29b-41d4-a716-446655440010', 'XOM', 'Exxon Mobil Corporation', 'Energy', 'Energy', 'Oil & Gas Exploration & Production', true),
('650e8400-e29b-41d4-a716-446655440011', 'CVX', 'Chevron Corporation', 'Energy', 'Energy', 'Integrated Oil & Gas', true);

-- =====================================================================================
-- SEED EVENTS (Sample Events for Different Sectors)
-- =====================================================================================

-- Technology Events
INSERT INTO events (id, title, description, start_date, end_date, location_type, location_details, is_active, event_type) VALUES
('750e8400-e29b-41d4-a716-446655440001', 'Apple Q4 2024 Earnings Call', 'Apple Inc. quarterly earnings conference call for Q4 2024', '2024-10-31 17:00:00+00', '2024-10-31 18:00:00+00', 'virtual', '{"platform": "webex", "url": "https://apple.com/earnings", "dial_in": "+1-800-555-0001"}', true, 'standard'),
('750e8400-e29b-41d4-a716-446655440002', 'Microsoft Build 2024', 'Annual Microsoft developer conference', '2024-11-15 09:00:00+00', '2024-11-17 17:00:00+00', 'hybrid', '{"address": "Seattle Convention Center, Seattle, WA", "virtual_url": "https://build.microsoft.com/live"}', true, 'catalyst'),
('750e8400-e29b-41d4-a716-446655440003', 'Google I/O 2024', 'Google developer conference showcasing latest technologies', '2024-12-01 10:00:00+00', '2024-12-03 16:00:00+00', 'physical', '{"address": "Shoreline Amphitheatre, Mountain View, CA", "parking": "Available on-site"}', true, 'catalyst');

-- Financial Events
INSERT INTO events (id, title, description, start_date, end_date, location_type, location_details, is_active, event_type) VALUES
('750e8400-e29b-41d4-a716-446655440004', 'JPMorgan Q3 2024 Earnings', 'JPMorgan Chase quarterly earnings announcement', '2024-10-15 08:00:00+00', '2024-10-15 09:00:00+00', 'virtual', '{"platform": "zoom", "url": "https://jpmorgan.com/earnings", "replay_available": true}', true, 'standard'),
('750e8400-e29b-41d4-a716-446655440005', 'Goldman Sachs Financial Services Conference', 'Annual financial services industry conference', '2024-11-20 08:00:00+00', '2024-11-22 17:00:00+00', 'physical', '{"address": "New York Hilton Midtown, New York, NY", "dress_code": "Business formal"}', true, 'catalyst');

-- Healthcare Events
INSERT INTO events (id, title, description, start_date, end_date, location_type, location_details, is_active, event_type) VALUES
('750e8400-e29b-41d4-a716-446655440006', 'Johnson & Johnson Innovation Summit', 'Healthcare innovation and pharmaceutical pipeline showcase', '2024-11-10 09:00:00+00', '2024-11-12 17:00:00+00', 'hybrid', '{"address": "Boston Convention Center, Boston, MA", "virtual_access": "Limited sessions"}', true, 'catalyst'),
('750e8400-e29b-41d4-a716-446655440007', 'Pfizer R&D Day', 'Research and development pipeline presentation', '2024-12-05 10:00:00+00', '2024-12-05 15:00:00+00', 'virtual', '{"platform": "teams", "registration_required": true, "url": "https://pfizer.com/rd-day"}', true, 'standard');

-- =====================================================================================
-- SEED EVENT-COMPANY RELATIONSHIPS
-- =====================================================================================

-- Apple Events
INSERT INTO event_companies (event_id, company_id, company_role) VALUES
('750e8400-e29b-41d4-a716-446655440001', '650e8400-e29b-41d4-a716-446655440001', 'host');

-- Microsoft Events
INSERT INTO event_companies (event_id, company_id, company_role) VALUES
('750e8400-e29b-41d4-a716-446655440002', '650e8400-e29b-41d4-a716-446655440002', 'host'),
('750e8400-e29b-41d4-a716-446655440002', '650e8400-e29b-41d4-a716-446655440001', 'participant');

-- Google Events
INSERT INTO event_companies (event_id, company_id, company_role) VALUES
('750e8400-e29b-41d4-a716-446655440003', '650e8400-e29b-41d4-a716-446655440003', 'host');

-- JPMorgan Events
INSERT INTO event_companies (event_id, company_id, company_role) VALUES
('750e8400-e29b-41d4-a716-446655440004', '650e8400-e29b-41d4-a716-446655440005', 'host');

-- Goldman Sachs Events
INSERT INTO event_companies (event_id, company_id, company_role) VALUES
('750e8400-e29b-41d4-a716-446655440005', '650e8400-e29b-41d4-a716-446655440007', 'host'),
('750e8400-e29b-41d4-a716-446655440005', '650e8400-e29b-41d4-a716-446655440005', 'participant'),
('750e8400-e29b-41d4-a716-446655440005', '650e8400-e29b-41d4-a716-446655440006', 'participant');

-- Healthcare Events
INSERT INTO event_companies (event_id, company_id, company_role) VALUES
('750e8400-e29b-41d4-a716-446655440006', '650e8400-e29b-41d4-a716-446655440008', 'host'),
('750e8400-e29b-41d4-a716-446655440006', '650e8400-e29b-41d4-a716-446655440009', 'participant');

INSERT INTO event_companies (event_id, company_id, company_role) VALUES
('750e8400-e29b-41d4-a716-446655440007', '650e8400-e29b-41d4-a716-446655440009', 'host');

-- =====================================================================================
-- SEED USER SUBSCRIPTIONS (Test Subscriptions)
-- =====================================================================================

-- John Smith (analyst1) - Technology focused
INSERT INTO user_subscriptions (user_id, subsector, payment_status, is_active, expires_at) VALUES
('550e8400-e29b-41d4-a716-446655440001', 'Technology Hardware & Equipment', 'paid', true, '2025-01-31 23:59:59+00'),
('550e8400-e29b-41d4-a716-446655440001', 'Software & Services', 'paid', true, '2025-01-31 23:59:59+00');

-- Sarah Johnson (analyst2) - Financial focused
INSERT INTO user_subscriptions (user_id, subsector, payment_status, is_active, expires_at) VALUES
('550e8400-e29b-41d4-a716-446655440002', 'Banks', 'paid', true, '2025-02-28 23:59:59+00'),
('550e8400-e29b-41d4-a716-446655440002', 'Capital Markets', 'paid', true, '2025-02-28 23:59:59+00');

-- Michael Chen (analyst3) - Healthcare focused
INSERT INTO user_subscriptions (user_id, subsector, payment_status, is_active, expires_at) VALUES
('550e8400-e29b-41d4-a716-446655440003', 'Pharmaceuticals & Biotechnology', 'paid', true, '2025-03-31 23:59:59+00');

-- =====================================================================================
-- SEED EXECUTIVE ASSISTANT ASSIGNMENTS
-- =====================================================================================

-- Emma Wilson (EA1) assists John Smith and Sarah Johnson
INSERT INTO executive_assistant_assignments (assistant_id, user_id, permissions, is_active) VALUES
('550e8400-e29b-41d4-a716-446655440010', '550e8400-e29b-41d4-a716-446655440001', '{"rsvp": true, "subscribe": true, "view_calendar": true, "manage_preferences": false}', true),
('550e8400-e29b-41d4-a716-446655440010', '550e8400-e29b-41d4-a716-446655440002', '{"rsvp": true, "subscribe": false, "view_calendar": true, "manage_preferences": false}', true);

-- David Brown (EA2) assists Michael Chen
INSERT INTO executive_assistant_assignments (assistant_id, user_id, permissions, is_active) VALUES
('550e8400-e29b-41d4-a716-446655440011', '550e8400-e29b-41d4-a716-446655440003', '{"rsvp": true, "subscribe": true, "view_calendar": true, "manage_preferences": true}', true);

-- =====================================================================================
-- SEED EVENT RESPONSES (Sample RSVPs)
-- =====================================================================================

-- John Smith's responses (Technology events)
INSERT INTO user_event_responses (user_id, event_id, response_status, notes) VALUES
('550e8400-e29b-41d4-a716-446655440001', '750e8400-e29b-41d4-a716-446655440001', 'attending', 'Interested in Q4 guidance'),
('550e8400-e29b-41d4-a716-446655440001', '750e8400-e29b-41d4-a716-446655440002', 'pending', NULL);

-- Sarah Johnson's responses (Financial events)
INSERT INTO user_event_responses (user_id, event_id, response_status, notes) VALUES
('550e8400-e29b-41d4-a716-446655440002', '750e8400-e29b-41d4-a716-446655440004', 'attending', 'Key earnings call for our portfolio'),
('550e8400-e29b-41d4-a716-446655440002', '750e8400-e29b-41d4-a716-446655440005', 'not_attending', 'Schedule conflict with client meeting');

-- Michael Chen's responses (Healthcare events)
INSERT INTO user_event_responses (user_id, event_id, response_status, notes) VALUES
('550e8400-e29b-41d4-a716-446655440003', '750e8400-e29b-41d4-a716-446655440006', 'attending', 'Excited about innovation pipeline'),
('550e8400-e29b-41d4-a716-446655440003', '750e8400-e29b-41d4-a716-446655440007', 'attending', 'Following Pfizer R&D developments');

-- =====================================================================================
-- SEED NOTIFICATIONS (Sample Notifications)
-- =====================================================================================

-- Event notifications
INSERT INTO notifications (user_id, title, message, notification_type, related_id, is_read) VALUES
('550e8400-e29b-41d4-a716-446655440001', 'New Event: Apple Q4 Earnings', 'Apple Inc. has scheduled their Q4 2024 earnings call for October 31st', 'event', '750e8400-e29b-41d4-a716-446655440001', false),
('550e8400-e29b-41d4-a716-446655440002', 'Subscription Activated', 'Your subscription to Banks subsector is now active', 'subscription', NULL, true),
('550e8400-e29b-41d4-a716-446655440003', 'EA Assignment', 'David Brown has been assigned as your executive assistant', 'assignment', '550e8400-e29b-41d4-a716-446655440011', false);

-- =====================================================================================
-- SEED COMPANY ORDERING (User Preferences)
-- =====================================================================================

-- John Smith's company ordering (Technology focus)
INSERT INTO user_company_order (user_id, company_id, display_order) VALUES
('550e8400-e29b-41d4-a716-446655440001', '650e8400-e29b-41d4-a716-446655440001', 1), -- Apple
('550e8400-e29b-41d4-a716-446655440001', '650e8400-e29b-41d4-a716-446655440002', 2), -- Microsoft
('550e8400-e29b-41d4-a716-446655440001', '650e8400-e29b-41d4-a716-446655440003', 3); -- Google

-- Sarah Johnson's company ordering (Financial focus)
INSERT INTO user_company_order (user_id, company_id, display_order) VALUES
('550e8400-e29b-41d4-a716-446655440002', '650e8400-e29b-41d4-a716-446655440005', 1), -- JPMorgan
('550e8400-e29b-41d4-a716-446655440002', '650e8400-e29b-41d4-a716-446655440007', 2), -- Goldman Sachs
('550e8400-e29b-41d4-a716-446655440002', '650e8400-e29b-41d4-a716-446655440006', 3); -- Bank of America

-- =====================================================================================
-- SEED WEATHER CACHE (Sample Weather Data)
-- =====================================================================================

INSERT INTO weather_cache (location_key, weather_data, expires_at) VALUES
('seattle_wa_us', '{"temperature": 18, "condition": "cloudy", "humidity": 75, "wind_speed": 12, "forecast": [{"date": "2024-11-15", "high": 20, "low": 15, "condition": "partly_cloudy"}]}', NOW() + INTERVAL '6 hours'),
('mountain_view_ca_us', '{"temperature": 22, "condition": "sunny", "humidity": 45, "wind_speed": 8, "forecast": [{"date": "2024-12-01", "high": 24, "low": 18, "condition": "sunny"}]}', NOW() + INTERVAL '6 hours'),
('boston_ma_us', '{"temperature": 12, "condition": "overcast", "humidity": 68, "wind_speed": 15, "forecast": [{"date": "2024-11-10", "high": 15, "low": 8, "condition": "light_rain"}]}', NOW() + INTERVAL '6 hours');

COMMIT;
