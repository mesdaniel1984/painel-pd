-- Nova tabela do painel P&D: controle de produtos de licitacao (etapas, TAG regulatoria, custo-alvo).
-- Migracao nova e independente; nao altera nenhuma tabela existente. Mesmo padrao de acesso das demais tabelas pd_*:
-- somente contas autenticadas (nao anonimas).
begin;
create table if not exists public.pd_licitacoes (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  nome text not null check (char_length(nome) between 1 and 160),
  tag text not null default '' check (tag in ('','registro','notificacao','comunicado','mapa','definir','dispensado')),
  responsavel text,
  etapa smallint not null default 1 check (etapa between 1 and 7),
  status text not null default 'andamento' check (status in ('','andamento','aprovado','pausado','nao_aprovado')),
  motivo text,
  descricao text,
  enquadramento text,
  normas text,
  origem text,
  marca text,
  preco numeric(12,2) check (preco is null or preco >= 0),
  custo numeric(12,2) check (custo is null or custo >= 0),
  proximo text,
  historico jsonb not null default '[]'::jsonb,
  atualizado_em timestamptz not null default now(),
  atualizado_por text
);

alter table public.pd_licitacoes enable row level security;
create policy allow_all on public.pd_licitacoes
  for all to authenticated
  using ((select auth.uid()) is not null and coalesce((select auth.jwt()->>'is_anonymous'), 'false') = 'false')
  with check ((select auth.uid()) is not null and coalesce((select auth.jwt()->>'is_anonymous'), 'false') = 'false');
revoke all privileges on table public.pd_licitacoes from anon, public;
grant select, insert, update, delete on table public.pd_licitacoes to authenticated;
commit;
