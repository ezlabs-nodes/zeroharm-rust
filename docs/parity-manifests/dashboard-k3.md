# Parity Manifest — `dashboard-k3` (`teras360` -> `zeroharm-rust`)

Audited from `C:\laragon\www\teras360\dashboard-k3` (18 includes, 23 modules, ~320 PHP files, module CSS/JS/images, and Mobile API v1).

## Modules Inventory (23 Modules)
1. `dashboard` (3 files) — `dashboard.css`, `dashboard.js`, live KPI & charts
2. `hazard` (29 files) — list, input, edit, delete, detail, photo upload, QR, export CSV, print PDF, heatmap, site zones
3. `permit` (22 files) — list, create, edit, delete, cancel, copy, multi-level approval (1-4), review, transmittal, verify QR, attachments, print PDF
4. `inspection` (10 files) — pre-use catalog, input, detail, PDF, export, public QR, `preuse_qr_modal.js`
5. `kpi` (28 files) — activity report, inspection report, my actions, my activity, my inspection, detail, edit, delete evidence, QR, print PDF
6. `insiden` (24 files) — list, input, detail, edit, delete, photo upload/delete, 5-Why RCA, body anatomy (`anatomi-tubuh1.png`), action plan, workflow, bulletin/PDF, `insiden-modern.css/js`
7. `event-notification` (31 files) — list, input, detail, edit, delete, public report, SOP, photo upload/delete, bulletin/Excel/PDF
8. `risk-register` (51 files) — HIRADC, JSA, JHA, IBAPR, BowTie CRUD, HAZOP CRUD, edit, delete, export PDF
9. `indicator` (39 files) — leading, lagging, leading master, monthly report + print, wisdom, input, edit, delete, analyst notes, `dashboard-indicator.css`
10. `training` (20 files) — compliance, matrix, manage trainings, input, edit, delete, verify card QR, export Excel/PDF, `compliance-modern.css`, `training-v3.css`, `compliance.js`
11. `calendar` (13 files) — tasks CRUD, toggle, notes CRUD, lists, date detail, monthly summary
12. `emergency` (4 files) — drills, ERP form, CRUD API
13. `environment` (4 files) — energy/water/waste/noise/pH/spill/chemical logs, IoT sensor API
14. `threads` & `safety-moment` (4 files) — posts, likes, replies, edit, delete, media
15. `notifications` (12 files) — list, mark read, mark all read, preferences, `notifications.css/js`
16. `user` & `users` (11 files) — profile, change password, trusted devices, 2FA, user management CRUD, `user-management.css/js`
17. `ai-agent` (6 files) — floating drawer, tool actions, print PDF
18. `settings` (5 files) — general settings, SMTP config, license
19. `api/global_search.php` — global search across OHS entities
20. `ecosystem` & `help` — 12-system launcher & help center
