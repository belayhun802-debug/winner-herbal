-- Winner Herbal | 06_diagnose_live.sql   (READ-ONLY: changes nothing)
-- Run in the SQL Editor of the project whose URL is in public/supabase-config.js.
-- It returns one table. Every FAIL row has a "fix" column.
with c as (
  select
    to_regprocedure('public.get_my_admin_profile()') is not null                     as has_gmap,
    to_regprocedure('public.place_order(jsonb)') is not null                         as has_po,
    to_regprocedure('public.has_permission(text)') is not null                       as has_hp,
    exists (select 1 from information_schema.columns where table_schema='public' and table_name='products' and column_name='size_label')      as has_new_cols,
    exists (select 1 from pg_policies where schemaname='public' and tablename='products' and policyname='wh_products_public_read')            as has_pol,
    coalesce((select relrowsecurity from pg_class where oid='public.products'::regclass), false)                                              as rls_on,
    (select count(*) from public.products)                                           as n_products,
    (select count(*) from public.products where is_active is true)                   as n_active,
    (select count(*) from public.categories)                                         as n_cats,
    (select count(*) from public.delivery_areas)                                     as n_areas
)
select n, check_name, result, case when result='PASS' then '' else fix end as fix from (
  select 1 as n, 'Function get_my_admin_profile() exists' as check_name, case when has_gmap then 'PASS' else 'FAIL' end as result,
         case when has_gmap then '' else 'This project has NOT had 01_migration.sql applied (or it was rolled back). Run 01_migration.sql, then 02, then 03 in THIS project.' end as fix from c
  union all select 2, 'Function place_order(jsonb) exists', case when has_po then 'PASS' else 'FAIL' end, case when has_po then '' else 'Run 01_migration.sql in this project.' end from c
  union all select 3, 'New columns exist (products.size_label)', case when has_new_cols then 'PASS' else 'FAIL' end, case when has_new_cols then '' else 'Run 01_migration.sql in this project.' end from c
  union all select 4, 'Public-read policy on products exists', case when has_pol then 'PASS' else 'FAIL' end, case when has_pol then '' else 'This is why the shop gets [] : run 01_migration.sql in this project.' end from c
  union all select 5, 'Row Level Security is ON for products', case when rls_on then 'PASS' else 'FAIL' end, 'Run 01_migration.sql.' from c
  union all select 6, 'Visitors (anon) may SELECT products', case when has_table_privilege('anon','public.products','select') then 'PASS' else 'FAIL' end, 'Run 01_migration.sql (section 7 grants).' from c
  union all select 7, 'Visitors (anon) may run place_order', case when has_po and has_function_privilege('anon','public.place_order(jsonb)','execute') then 'PASS' else 'FAIL' end, 'Run 01_migration.sql.' from c
  union all select 8, 'Signed-in users may run get_my_admin_profile', case when has_gmap and has_function_privilege('authenticated','public.get_my_admin_profile()','execute') then 'PASS' else 'FAIL' end, 'Run 01_migration.sql.' from c
  union all select 9, 'Products in this project: '||n_products||' (active '||n_active||')', case when n_active=17 then 'PASS' else 'CHECK' end, 'Expected 17 active. If 0, run 02_seed_catalog_and_zones.sql; if inactive, set is_active = true.' from c
  union all select 10, 'Categories: '||n_cats||'   Delivery areas: '||n_areas, case when n_cats>=4 and n_areas>=5 then 'PASS' else 'CHECK' end, 'Expected 4 categories and 6 areas (run 02, then 04).' from c
  union all select 11, 'Owner profile role', coalesce((select 'PASS' from public.profiles where id='66f2a10d-d439-483a-a671-ffca92a27fb2' and role='owner'),'FAIL'), 'No owner profile in THIS project: you are probably looking at a different project than the one the website uses.' from c
) x order by n;

-- Bottom line for you: if rows 1-4 say FAIL, the website URL points to a project that never received
-- 01_migration.sql. Compare the xxxx in https://xxxx.supabase.co with the project open in your dashboard.
-- Optional, if everything is PASS but the website still says "function not found" (stale cache):
--   notify pgrst, 'reload schema';
