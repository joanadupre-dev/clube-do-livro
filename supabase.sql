-- O Clube Garotas Legais que Leem: banco de dados
-- Cole tudo isto no Supabase em "SQL Editor" > "New query" e clique em "Run".
-- ANTES de rodar, troque as duas senhas no final do arquivo.

create extension if not exists pgcrypto with schema extensions;

create table if not exists public.club_secret (
  id int primary key default 1 check (id = 1),
  club_hash text not null,
  mod_hash text not null
);
create table if not exists public.months  (id text primary key, data jsonb not null default '{}', updated_at timestamptz not null default now());
create table if not exists public.members (id text primary key, data jsonb not null default '{}', updated_at timestamptz not null default now());
create table if not exists public.config  (id text primary key, data jsonb not null default '{}');

-- Ninguém lê nem grava as tabelas direto: tudo passa pelas funções abaixo, que conferem a senha.
alter table public.club_secret enable row level security;
alter table public.months  enable row level security;
alter table public.members enable row level security;
alter table public.config  enable row level security;
revoke all on public.club_secret, public.months, public.members, public.config from anon, authenticated;

-- 'mod' para a senha da moderadora, 'club' para a senha do clube, null se errada
create or replace function public.club_check(pass text) returns text
language sql stable security definer set search_path = public, extensions as $$
  select case
    when exists (select 1 from club_secret where mod_hash  = crypt(pass, mod_hash))  then 'mod'
    when exists (select 1 from club_secret where club_hash = crypt(pass, club_hash)) then 'club'
  end
$$;

create or replace function public.club_load(pass text) returns jsonb
language plpgsql stable security definer set search_path = public, extensions as $$
begin
  if public.club_check(pass) is null then raise exception 'senha incorreta'; end if;
  return jsonb_build_object(
    'months',  (select coalesce(jsonb_object_agg(id, data), '{}') from months),
    'members', (select coalesce(jsonb_object_agg(id, data), '{}') from members),
    'config',  (select coalesce((select data from config where id = 'main'), '{}'))
  );
end $$;

create or replace function public.club_save_member(pass text, mid text, d jsonb) returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  if public.club_check(pass) is null then raise exception 'senha incorreta'; end if;
  if mid !~ '^[a-z0-9-]{1,40}$' then raise exception 'id inválido'; end if;
  if jsonb_typeof(d) <> 'object' or octet_length(d::text) > 200000 then raise exception 'dados inválidos'; end if;
  insert into members(id, data) values (mid, d)
  on conflict (id) do update set data = excluded.data, updated_at = now();
end $$;

create or replace function public.club_save_month(pass text, mid text, d jsonb) returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  if public.club_check(pass) is distinct from 'mod' then raise exception 'só a moderadora'; end if;
  if mid !~ '^\d{4}-\d{2}$' then raise exception 'mês inválido'; end if;
  if jsonb_typeof(d) <> 'object' or octet_length(d::text) > 100000 then raise exception 'dados inválidos'; end if;
  insert into months(id, data) values (mid, d)
  on conflict (id) do update set data = excluded.data, updated_at = now();
end $$;

create or replace function public.club_save_config(pass text, d jsonb) returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  if public.club_check(pass) is distinct from 'mod' then raise exception 'só a moderadora'; end if;
  if jsonb_typeof(d) <> 'object' or octet_length(d::text) > 10000 then raise exception 'dados inválidos'; end if;
  insert into config(id, data) values ('main', d)
  on conflict (id) do update set data = excluded.data;
end $$;

revoke all on function public.club_check(text), public.club_load(text), public.club_save_member(text, text, jsonb),
  public.club_save_month(text, text, jsonb), public.club_save_config(text, jsonb) from public;
grant execute on function public.club_check(text), public.club_load(text), public.club_save_member(text, text, jsonb),
  public.club_save_month(text, text, jsonb), public.club_save_config(text, jsonb) to anon, authenticated;

-- Livro de dezembro e mês atual
insert into months(id, data) values ('2026-12', jsonb_build_object(
  'label', 'Dezembro de 2026',
  'book', jsonb_build_object(
    'title', 'O rio que me corta por dentro',
    'author', 'Raul Damasceno',
    'pages', '176',
    'genre', 'Romance',
    'amazon', 'https://www.amazon.com.br/rio-que-corta-por-dentro/dp/B0F84JQ6RP',
    'synopsis', 'No sertão do Ceará, Cícero cresce com os avós e espera o mês de dezembro, quando a mãe volta da capital. Ao lado do amigo Luzimar, ele atravessa as dores da família e descobre o que sente, num romance em que o rio corta a história e o próprio narrador.'),
  'meeting', jsonb_build_object('date', '2026-12-20', 'time', '10:30', 'place', 'Papo de Café · R. São Francisco Xavier, 170 · Tijuca'), 'polls', '{}'::jsonb))
on conflict (id) do nothing;
insert into config(id, data) values ('main', '{"currentMonth":"2026-12"}') on conflict (id) do nothing;

-- >>> TROQUE AS DUAS SENHAS AQUI <<<
-- A primeira é a senha do clube (para todas). A segunda é só da moderadora.
-- Para trocar depois, rode só este bloco de novo com as senhas novas.
insert into club_secret(id, club_hash, mod_hash)
values (1, extensions.crypt('SENHA-DO-CLUBE', extensions.gen_salt('bf')), extensions.crypt('SENHA-DA-MODERADORA', extensions.gen_salt('bf')))
on conflict (id) do update set club_hash = excluded.club_hash, mod_hash = excluded.mod_hash;
