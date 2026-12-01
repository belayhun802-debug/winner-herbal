-- Winner Herbal | 04_add_dorm_pickup.sql
-- Adds the 6th option: pickup at the seller's dorm. Adds one row only; safe to run twice.
-- No address is invented: the customer is told the exact place is confirmed by phone.
begin;
set local client_min_messages = warning;
do $g$ begin
  if not exists (select 1 from information_schema.columns where table_schema='public' and table_name='delivery_areas' and column_name='fulfillment_method') then
    raise exception 'STOP: run 01_migration.sql first.'; end if;
end $g$;
insert into public.delivery_areas
  (code, name, name_am, instructions_en, instructions_am, fulfillment_method, requires_dorm, requires_spot, fixed_location, is_orderable, sort_order, delivery_fee)
select 'dbu_dorm_pickup','Pickup at the seller''s dorm (DBU)','ከሻጩ ማደሪያ ክፍል ይውሰዱ (DBU)',
  'Pick up your order at our dorm. We will tell you the exact place when we call to confirm.',
  'ትዕዛዝዎን ከማደሪያ ክፍላችን ይወስዳሉ። ስንደውልልዎ ትክክለኛውን ቦታ እንነግርዎታለን።',
  'pickup', false, false, 'Seller dorm pickup (location confirmed by phone)', true, 6, 0
where not exists (select 1 from public.delivery_areas where code='dbu_dorm_pickup');
commit;
