# Release Status - Compile Errors: The Crooked Beam

Last updated: 2026-12-30

| Area | Status | Evidence / note |
|------|--------|-----------------|
| Local Godot project | DONE | `app/` Godot 4.8, `export_presets.cfg` (iOS, team 98KA35Y747, bundle `com.lixing.compileerrorsthecrookedbeam`, 1.0 build 1, min iOS 16.0, project-only export); actual main-scene boot smoke exit 0 |
| Content data | DONE | 90 campaign rooms across 6 galleries, 8 optical notes, 365 daily lamps; 112,561 bytes ASCII; generated seed 20261231 |
| Independent verifier | DONE | `tools/verify_levels.py`: VERIFY PASS, 90 levels + 365 daily, all unique by exhaustive enumeration |
| Rule tests | DONE | `tests/test_rules.gd`: RULES PASS 11,289 checks, 0 fails |
| UI smoke test | DONE | `tests/smoke_ui.gd`: SMOKE PASS 357 checks, 0 fails, includes pointer mirror taps, undo, restart, BEAM SPENT recovery, ledger, codex, daily, settings, erase and full 90-room sweep |
| Three-resolution captures | DONE | `shots/` 14 at 360x640; `shots_tall/` 14 at 360x780; `shots_wide/` 14 at 480x640; pointer_ok=true at all three |
| App icon | DONE | `assets/icon.png` 1024x1024 RGB; `web/icon.png` |
| Store frames | DONE | `store/iphone-01..08.png` 1320x2868; `store/ipad-01..06.png` 2064x2752; visually inspected iphone-01, iphone-06, ipad-02 |
| Web gallery | DONE | `web/shots/shot-01..12.jpg` |
| Contact sheet | DONE | `docs/contact_sheet.png` inspected at 360x640 |
| Pages bundle | DONE | `index.html`, `privacy.html`, `support.html`; `tools/check_pages.py` PASS (3 pages, 12 gallery shots, ASCII guard, icon, 14 store frames, 42 captures, export preset, docs) |
| CI workflow | DONE | `.github/workflows/ci.yml` run 52648309043 completed success (crookedbeam-ci) on commit 46db5f8d7420405d658ddbafe5ad9a10d2e0f851; Pages deployment run 52648304016 success |
| GDD and retrospective | DONE | `docs/GDD.md` with formal rules, evidence, difficulty review, M2 retrospective, open hypotheses and ship record |
| Metadata draft | DONE | `docs/APP_STORE_METADATA_DRAFT.md`; draft counts name 28, subtitle 16, promo 146, description 3,672, keywords 90 |
| GitHub repository | DONE | public `lm203688/crookedbeam`; initial release commit 46db5f8d7420405d658ddbafe5ad9a10d2e0f851 with 107 files |
| GitHub Pages | DONE | https://lm203688.github.io/crookedbeam/ plus privacy.html and support.html; all three HTTP 200 rechecked 2026-12-30 |
| ASC app record | DONE | App Apple ID 6853908772; bundle `com.lixing.compileerrorsthecrookedbeam` resource `ANY83278L2`; SKU `crookedbeam-ios-001`; appInfo `f46b78eb-db32-4481-b566-4701fb18d015` |
| Metadata / screenshots / price / privacy / availability / age | DONE | Version 1.0 `a536b2ae-78cb-45d4-8aab-7045a92acb25`; vloc `d739c79f-9473-4367-8fcb-6ababa8c303a` description 3,672 / keywords 90 / promotional text 146 / subtitle Light Every Lamp; support, marketing and privacy URLs read back; copyright 2026 Xing Li; GAMES / GAMES_PUZZLE / GAMES_BOARD; age FOUR_PLUS; price schedule USD 3.99; Data Not Collected published in ASC web; availability 175 total / 174 available / only CHN off; 14 screenshots (8 iPhone 6.9-inch + 6 iPad 13-inch) COMPLETE |
| Xcode 27 / iOS 27 archive upload | DONE | `lm203688/followdeck-ios` workflow `crookedbeam-ios-archive.yml` (commit 913979cf9991defe1a0c779b15716f898abf2b7f); first dispatch run 52650206786 auto-cancelled in xcode-27 queue after 15 min; redispatch run 52652497543 completed success in 9 min; build 1 `e675ea17-ddfa-47fb-9111-801589056d67` VALID, minOs 16.0, usesNonExemptEncryption false |
| Review recording | DONE | review-lab x11-demo run 52650371739 success, driver `drivers/crookedbeam.gd`; raw 120.0 s 720x1280 20 fps; blackdetect head 0-3.8 s and tail 94.2-119.95 s; trimmed 3.75-94.25 s to 90.5 s / 720x1280 / h264 / 20 fps / 1,334,391 bytes / md5 b9cb296ab050f719d659381b9c31f239; 12-frame contact sheet inspected; attachment `b70b2e4c-cd7c-4d4b-931c-f2f2ccca9c01` COMPLETE; review notes 2,434 -> 3,435 characters with recording section |
| Review submission | DONE | build bound 204; submission `08971cea-87bd-4a2c-bc3e-b6cf644d5f21` created 201; item `MDg5NzFjZWEtODdiZC00YTJjLWJjM2UtYjZjZjY0NGQ1ZjIxfDZ8ODk5MjkwMDIy` created 201; submitted 200 at 2026-12-30T01:24:27.533Z; submission state WAITING_FOR_REVIEW and version 1.0 state WAITING_FOR_REVIEW with build 1 attached |
| Post-release Windows backup | PENDING | on READY_FOR_SALE, back up into `TheCrookedBeam` folder under the Desktop iOS game backup directory (zip + extracted; source, 42 in-app screenshots across three resolutions, 14 store frames, metadata, pages, release artifacts; exclude `.git`, `.godot`, build caches, keys/tokens/credentials) and update that folder's backup manifest Markdown and verification JSON |

## Next actions

1. Monitor App Review for version 1.0 of App 6853908772 (submission 08971cea-87bd-4a2c-bc3e-b6cf644d5f21).
2. On READY_FOR_SALE share https://apps.apple.com/app/id6853908772 and run the Windows local backup into `TheCrookedBeam`; refresh the postmortem with real ASC data when available.
3. On rejection read the ASC review message and fix per the 2.1 guard; no new binary is needed for an information-only 2.1 request.