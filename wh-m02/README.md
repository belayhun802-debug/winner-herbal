# Winner Herbal - Milestones 02-04 (storefront, checkout, admin) on live Supabase

Files
- public/index.html          the whole app (storefront, cart, checkout, admin). No build step.
- public/supabase-config.js  paste your Project URL + publishable key here (public values only)
- supabase/04_add_dorm_pickup.sql  adds the 6th option (dorm pickup). Run once in SQL Editor.
- supabase/08_fill_descriptions.sql  fills empty card descriptions (never overwrites yours)
- supabase/07_track_order.sql      customer order tracking (run once; safe to run twice)
- supabase/06_diagnose_live.sql    read-only health check (all rows should say PASS)
- supabase/05_fix_admin_login.sql  gives the owner a working email+password login (edit the password first).

Admin login: either email+password (after 05) or 'Continue with Google'. Google needs the site opened from https:// or http://localhost (not a file), the Google provider enabled in Supabase > Authentication > Providers, and your site URL in Authentication > URL Configuration > Redirect URLs.

## Steps (in order)
1. Supabase > SQL Editor > paste 04_add_dorm_pickup.sql > Run. (Adds one row; safe to run twice.)
2. Supabase > Project Settings > API: copy Project URL and the publishable (anon) key into public/supabase-config.js.
   NEVER paste a secret / service_role key.
3. Open public/index.html. You should see the 17 products, all "Sold out" (stock is 0).
4. Admin login: Supabase > Authentication > Users. Your owner user must already have profiles.role = 'owner'
   (done in Milestone 01). Click Admin, sign in with that email and password.
5. Admin > Products: type the real Stock for each product; Edit to upload a photo (JPG/PNG/WebP, auto-shrunk).
6. Admin > Settings: delivery fees (all 0), bulk discounts (add your %), which areas are orderable.
7. Admin > Team: create staff in Authentication first, paste their User ID, pick permissions.
8. Place a test order from a phone, then change its status in Admin > Orders. Cancel it to restore stock.
9. Deploy the public folder over HTTPS (Netlify Drop / Cloudflare Pages / GitHub Pages), then in
   Supabase > Authentication > URL Configuration add the site URL.

## Notes
- Prices, totals, discounts and stock are decided by the database (place_order); the browser cannot change them.
- "Only N left" label shows at 3 or fewer (LOW_STOCK in index.html).
- Orders refresh every 30 s in Admin (no realtime yet).
- Amharic wording should be reviewed by a native speaker.
- Dorm pickup has no address: customers are told you confirm the place by phone.


## New in this version
- Track order: customers enter phone (+ optional order number WH-...). Needs 07_track_order.sql. A phone alone shows only the last 5 orders (number, status, total); the full order needs number + phone. No names or other customers' data are ever returned.
- Order received screen explains "Pending", shows items, pickup/delivery place, totals and cash payment.
- Photos: Admin > Products > Edit: add up to 5 photos, preview, "Make main", remove. The first photo is the shop photo. Tap a photo in the shop to zoom (+/- buttons, wheel, pinch, drag, tap to toggle, Esc to close).
- Admin refreshes real data every 30 s, when you return to the tab, and on Refresh. It never overwrites a field you are typing in. "Last updated" is shown. Cancelled orders are not counted as sales.
- Floating contact button (bottom right): call 0906163308, Telegram @b0b64_48, WhatsApp 0906163308, TikTok @bob64_48. It hides while the cart, a popup, the photo viewer or Admin is open.

## Test checklist (do once, on your phone and laptop)
1. Shop shows 17 products, 2 per row on the phone, no sideways scrolling.
2. Add 3 items: the bulk discount (if you set one) appears. Place a test order for "Pickup at the seller's dorm".
3. Receipt says Pending. Tap "Track this order": status shows. Try Track order with your phone only.
4. Admin > Orders: change the status to Confirmed; refresh the tracking screen: it follows.
5. Cancel the test order: stock is restored.
6. Admin > Products > Edit: add a photo; it shows in the shop at once. Tap it to zoom.

## Deploy (Netlify Drop / Cloudflare Pages / GitHub Pages)
Upload the public folder (index.html + supabase-config.js). All paths are relative, so it works from /, a sub-folder, http://127.0.0.1:5500/ and https://. After deploying, add the live address in Supabase > Authentication > URL Configuration (Site URL and Redirect URLs) if you use Google sign-in.

## Appearance modes
Header button (sun / half-circle / moon): Bright (default), Midlight, Dark. Also available in the Admin header. The choice is remembered on that device (localStorage key wh3:theme) and applied before the page paints. Names in Amharic: ብሩህ / መካከለኛ / ጨለማ.
