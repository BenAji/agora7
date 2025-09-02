// Shared types for the AGORA Investment Platform

export interface User {
  id: string;
  email: string;
  role: 'investment_analyst' | 'executive_assistant';
  created_at: string;
  updated_at: string;
}

export interface Company {
  id: string;
  name: string;
  ticker: string;
  gics_sector: string;
  gics_subsector: string;
  created_at: string;
  updated_at: string;
}

export interface Event {
  id: string;
  title: string;
  description?: string;
  start_date: string;
  end_date: string;
  location?: string;
  is_virtual: boolean;
  created_at: string;
  updated_at: string;
}

export interface EventResponse {
  id: string;
  user_id: string;
  event_id: string;
  response_status: 'attending' | 'not_attending' | 'pending';
  created_at: string;
  updated_at: string;
}

export interface Subscription {
  id: string;
  user_id: string;
  subsector: string;
  payment_status: 'pending' | 'paid' | 'failed' | 'cancelled';
  is_active: boolean;
  expires_at?: string;
  created_at: string;
  updated_at: string;
}
