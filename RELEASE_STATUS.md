# Release Status - Compile Errors: The Crooked Beam

Last updated: 2026-12-30

| Area | Status | Evidence / note |
|------|--------|-----------------|
| Local Godot project | DONE | `app/` Godot 4.8, `export_presets.cfg` (iOS, team 98KA35Y747, bundle `com.lixing.compileerrorsthecrookedbeam`, 1.0 build 1, min iOS 16.0, project-only export) |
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
| CI workflow | PENDING | `.github/workflows/ci.yml` written; awaiting GitHub push run |
| GDD and retrospective | DONE | `docs/GDD.md` with formal rules, evidence, difficulty review, M2 retrospective, open hypotheses and ship record placeholder |
| Metadata draft | DONE | `docs/APP_STORE_METADATA_DRAFT.md`; draft counts name 28, subtitle 16, promo 146, description 3,672, keywords 90 |
| GitHub repository | PENDING | planned `lm203688/crookedbeam` |
| GitHub Pages | PENDING | planned https://lm203688.github.io/crookedbeam/ |
| ASC app record | PENDING | planned bundle `com.lixing.compileerrorsthecrookedbeam`, SKU `crookedbeam-ios-001` |
| Metadata / screenshots / price / privacy / availability / age | PENDING | to be written after app record creation |
| Xcode 27 / iOS 27 archive upload | PENDING | to be dispatched after repo and CI are ready |
| Review recording | PENDING | to be recorded and attached before submission |
| Review submission | PENDING | to be created after build binding and notes hardening |
| Post-release Windows backup | PENDING | on READY_FOR_SALE, back up into `TheCrookedBeam` folder under the Desktop iOS game backup directory (zip + extracted; source, 42 in-app screenshots across three resolutions, 14 store frames, metadata, pages, release artifacts; exclude `.git`, `.godot`, build caches, keys/tokens/credentials) and update that folder's backup manifest Markdown and verification JSON |

## Next actions

1. Push to `lm203688/crookedbeam`, enable Pages, confirm all three pages HTTP 200 and CI green.
2. Register ASC bundle ID, create app record, fill metadata, USD 3.99 price, 174 of 175 territories with only CHN off, App Privacy Data Not Collected published, age FOUR_PLUS, 8 iPhone + 6 iPad screenshots COMPLETE.
3. Dispatch Xcode 27 / iOS 27 archive workflow, poll build 1 VALID, bind to version 1.0, record and attach review recording, harden notes, submit for review.
4. On READY_FOR_SALE share https://apps.apple.com/app/id<APP_ID> and run the Windows local backup into `TheCrookedBeam`; refresh the postmortem with real ASC data when available. On rejection read the ASC message and fix per the 2.1 guard.