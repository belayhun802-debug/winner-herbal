-- Winner Herbal | 08_fill_descriptions.sql
-- Fills the short card description for products whose description is EMPTY.
-- Never overwrites a description you already wrote. Wording is taken from your website.
-- Matching is by product name; products with other names are simply skipped.
begin;
update public.products p set description = v.d
  from (values
    ('%kids hair oil%',          'Gentle botanical hair oil made for kids.'),
    ('%baby hair oil%',          'Gentle botanical hair oil made for kids.'),
    ('rosemary shampoo%',        'Cleansing herbal shampoo with rosemary for fresh, manageable hair.'),
    ('onion shampoo%',           'Herbal shampoo formulated with onion extract for hair care.'),
    ('rosemary hair growth oil%','A rosemary-infused oil to nourish the scalp and support healthy-looking hair.'),
    ('onion anti hair fall oil%','Onion-based oil made to care for hair prone to falling.'),
    ('cloves hair oil%',         'A warm, aromatic clove oil for everyday scalp and hair care.'),
    ('jojoba hair moisturizer oil%','Light jojoba oil that moisturizes and softens hair.'),
    ('tea tree%oil%',            'Refreshing tea tree oil for scalp care and balance.'),
    ('black seed%oil%',          'Traditional black seed oil for nourishing hair and scalp.')
  ) v(pat, d)
 where lower(trim(p.name)) like v.pat and (p.description is null or trim(p.description) = '');
commit;
select name, left(coalesce(description,'(empty)'), 50) as description from public.products order by sort_order, name;
