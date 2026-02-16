insert into public.profiles (id, email, full_name)
values ('11111111-1111-1111-1111-111111111111', 'demo@referralos.dev', 'Demo User')
on conflict (id) do nothing;

insert into public.prospects (
  user_id,
  email,
  first_name,
  last_name,
  company_name,
  linkedin_url,
  status,
  reply_likelihood_score,
  hiring_signal_detected
)
values
  (
    '11111111-1111-1111-1111-111111111111',
    'alice.johnson@example.com',
    'Alice',
    'Johnson',
    'Acme Labs',
    'https://www.linkedin.com/in/alice-johnson',
    'new',
    35,
    false
  ),
  (
    '11111111-1111-1111-1111-111111111111',
    'brian.lee@example.com',
    'Brian',
    'Lee',
    'Nimbus Systems',
    'https://www.linkedin.com/in/brian-lee',
    'enriched',
    72,
    true
  )
on conflict (user_id, email) do nothing;
