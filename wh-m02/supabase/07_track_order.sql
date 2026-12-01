-- Winner Herbal | 07_track_order.sql
-- Lets a customer check an order WITHOUT being able to read the orders table.
--  * order number + phone  -> that one order (status, items, totals, where it goes)
--  * phone only            -> only the last 5 orders of that phone: number, status, date, total
-- A wrong number/phone combination returns {"found": false}; no names, no other customers' data.
-- Safe to run twice. Run after 01_migration.sql.
begin;
set local client_min_messages = warning;

do $g$ begin
  if to_regclass('public.orders') is null or to_regprocedure('public.has_permission(text)') is null then
    raise exception 'STOP: run 01_migration.sql first.'; end if;
end $g$;

create or replace function public.track_order(p_order_number text default null, p_phone text default null)
returns jsonb
language plpgsql stable security definer set search_path = public, pg_temp
as $$
declare
  v_phone text := regexp_replace(coalesce(p_phone, ''), '[\s\-()]', '', 'g');
  v_num   text := upper(trim(coalesce(p_order_number, '')));
  v_alt   text;
  r       record;
  v_items jsonb;
  v_list  jsonb;
begin
  if v_phone like '+251%' then v_phone := '0' || substr(v_phone, 5);
  elsif v_phone ~ '^251[0-9]{9}$' then v_phone := '0' || substr(v_phone, 4); end if;
  if v_phone !~ '^0[79][0-9]{8}$' then raise exception 'invalid_phone'; end if;
  v_alt := '+251' || substr(v_phone, 2);

  if v_num <> '' then
    select * into r from public.orders o
     where upper(o.order_number) = v_num and o.customer_phone in (v_phone, v_alt);
    if not found then return jsonb_build_object('found', false); end if;
    select coalesce(jsonb_agg(jsonb_build_object('product_name', i.product_name, 'quantity', i.quantity,
             'unit_price', i.unit_price, 'line_total', i.line_total) order by i.product_name), '[]'::jsonb)
      into v_items from public.order_items i where i.order_id = r.id;
    return jsonb_build_object('found', true, 'mode', 'single', 'order', jsonb_build_object(
      'order_number', r.order_number, 'status', r.status, 'fulfillment_method', r.fulfillment_method,
      'delivery_address', r.delivery_address, 'payment_method', r.payment_method,
      'subtotal', r.subtotal, 'discount_amount', r.discount_amount, 'delivery_fee', r.delivery_fee, 'total', r.total,
      'created_at', r.created_at, 'updated_at', r.updated_at, 'items', v_items));
  end if;

  select coalesce(jsonb_agg(jsonb_build_object('order_number', x.order_number, 'status', x.status,
           'total', x.total, 'created_at', x.created_at) order by x.created_at desc), '[]'::jsonb)
    into v_list from (select o.order_number, o.status, o.total, o.created_at from public.orders o
                       where o.customer_phone in (v_phone, v_alt) order by o.created_at desc limit 5) x;
  return jsonb_build_object('found', jsonb_array_length(v_list) > 0, 'mode', 'list', 'orders', v_list);
end $$;

revoke all on function public.track_order(text, text) from public;
grant execute on function public.track_order(text, text) to anon, authenticated;

commit;
