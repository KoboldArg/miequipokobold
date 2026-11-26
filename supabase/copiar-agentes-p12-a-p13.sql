-- =====================================================================
-- Copiar a P13 las agentes que cada Team Leader cargó en P12.
-- Pegar en Supabase → SQL Editor → Run. Se puede correr más de una vez:
-- solo copia las agentes que todavía no están en P13 (por TL y nombre).
--
-- Pasa: nombre, estado, plan GTK, demos agendadas y con quién, seguimiento
--       (qué quiere conseguir, qué necesita trabajar, observaciones, próxima acción).
-- Empieza en cero: objetivos individuales, ventas hechas y demos hechas.
-- No se copian los objetivos del equipo.
-- =====================================================================

with nuevas as (
  insert into agents (
    tl_id, period_id, name, status, target, sales, demos_target, demos_done,
    demos_scheduled, demos_scheduled_with, gtk, purchase_date, gtk_sales,
    personal_goal, needs, next_action, follow_up_date, notes
  )
  select
    a.tl_id, 'P13-2026', a.name, a.status, null, 0, null, 0,
    a.demos_scheduled, a.demos_scheduled_with, a.gtk,
    case when extract(year from a.purchase_date) < 100 then (a.purchase_date + interval '2000 years')::date else a.purchase_date end,
    a.gtk_sales, a.personal_goal, a.needs, a.next_action,
    case when extract(year from a.follow_up_date) < 100 then (a.follow_up_date + interval '2000 years')::date else a.follow_up_date end,
    a.notes
  from agents a
  where a.period_id = 'P12-2026'
    and not exists (
      select 1 from agents b
      where b.tl_id = a.tl_id and b.period_id = 'P13-2026'
        and lower(trim(b.name)) = lower(trim(a.name))
    )
  returning id, tl_id, next_action, follow_up_date
)
-- La próxima acción de cada agente también aparece en Seguimiento de P13
insert into actions (tl_id, period_id, agent_id, topic, next_action, date, status)
select tl_id, 'P13-2026', id, next_action, '', follow_up_date, 'pendiente'
from nuevas
where trim(coalesce(next_action, '')) <> '';

-- Revisar cómo quedó: agentes por TL en cada período
select tl.name as team_leader,
       count(*) filter (where a.period_id = 'P12-2026') as agentes_p12,
       count(*) filter (where a.period_id = 'P13-2026') as agentes_p13
from team_leaders tl
left join agents a on a.tl_id = tl.id
group by tl.name
order by tl.name;
