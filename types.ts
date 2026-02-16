export type Json = string | number | boolean | null | { [key: string]: Json } | Json[];

export type ProspectStatus =
  | 'new'
  | 'enriching'
  | 'enriched'
  | 'drafted'
  | 'scheduled'
  | 'sent'
  | 'replied'
  | 'bounced'
  | 'ignored';

export type JobTaskType = 'enrich_prospect' | 'generate_email' | 'send_email' | 'sync_replies';

export type JobStatus = 'pending' | 'processing' | 'completed' | 'failed';

export type OutreachEventType = 'email_sent' | 'reply_received' | 'status_change';

export interface ProfileRow {
  id: string;
  email: string;
  full_name: string | null;
  avatar_url: string | null;
  gmail_access_token: string | null;
  gmail_refresh_token: string | null;
  token_expires_at: string | null;
  daily_send_limit: number;
  current_daily_sends: number;
  last_send_date: string | null;
  created_at: string | null;
  updated_at: string | null;
}

export interface ProspectRow {
  id: string;
  user_id: string;
  email: string;
  first_name: string | null;
  last_name: string | null;
  company_name: string | null;
  linkedin_url: string | null;
  status: ProspectStatus;
  reply_likelihood_score: number | null;
  hiring_signal_detected: boolean | null;
  created_at: string | null;
  updated_at: string | null;
}

export interface JobQueueRow {
  id: string;
  user_id: string;
  task_type: JobTaskType;
  payload: Json | null;
  status: JobStatus;
  attempts: number | null;
  last_error: string | null;
  created_at: string | null;
}

export interface OutreachLogRow {
  id: string;
  user_id: string;
  prospect_id: string;
  event_type: OutreachEventType;
  metadata: Json | null;
  occurred_at: string | null;
}
