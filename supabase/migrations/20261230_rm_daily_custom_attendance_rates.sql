-- RM | Permitir valor individual e personalizado em cada diária.
-- O valor padrão do funcionário continua preservado em employee_rates.
-- Esta tabela guarda somente o valor confirmado para cada registro diário.

alter table public.attendance_rates
  drop constraint if exists attendance_rates_daily_rate_check;

alter table public.attendance_rates
  alter column daily_rate type numeric(10,2)
  using daily_rate::numeric(10,2);

alter table public.attendance_rates
  add constraint attendance_rates_daily_rate_check
  check (daily_rate > 0);

-- O administrador e o responsável da filial podem consultar e salvar
-- o valor diário, mas somente nos registros de uma filial à qual têm acesso.
drop policy if exists "admins manage attendance rates" on public.attendance_rates;
drop policy if exists "branch users manage attendance rates" on public.attendance_rates;

create policy "branch users manage attendance rates" on public.attendance_rates
for all
using (
  exists (
    select 1
    from public.attendance a
    where a.id = attendance_id
      and public.can_access_branch(a.company_id, a.branch_id)
  )
)
with check (
  exists (
    select 1
    from public.attendance a
    where a.id = attendance_id
      and public.can_access_branch(a.company_id, a.branch_id)
  )
);
