# Vercel Dashboard — native iOS app (SwiftUI)

An original, native iOS dashboard for Vercel — built from scratch in SwiftUI.

## v6.1 — Tap fix (v6 layout, colors and glass look unchanged)

v6.1 fixes a real bug the user hit on their phone: tabs and tiles did not
tap. Two causes, both in the glass layer. (1) Every decorative glass
overlay — the top sheen and hairline border drawn over tiles, chips, the
tab-bar pill, pill buttons and status pills — was a filled shape sitting
*on top of* the controls underneath, so it swallowed their taps. All 18
decorative overlays are now `.allowsHitTesting(false)`, so taps pass
through to the Button / TextField below; the look is pixel-identical.
That also fixes the pin toggle inside project tiles, the env-var
expand/delete buttons, the cron "Run now" button, and the search and
env-var text fields, which the sheen was covering. (2) The floating tab
bar lived in a full-screen `VStack` layered over the whole page, which
swallowed taps meant for tiles. It is now a `.overlay(alignment:
.bottom)` on the page, so only the pill itself is hit-testable. Layout,
colors and glass look are exactly v6 — this is a tap fix only.

## v6 — Glass Bento (same Bento Ops layout, glass design language, superseded by v6.1)

v6 keeps the v5 Bento Ops layout exactly — same tile grids, same page
structure, same warm graphite `#121110` / amber `#FFB224` / peach
`#FF7A59` tokens on all 13 pages — and changes only the design language
to glass SwiftUI. Every tile is now frosted glass (`ultraThinMaterial`
with a warm tint behind it, a hairline white border and a faint top
sheen); hero tiles are frosted amber glass. Navigation is a floating
glass pill tab bar (`thinMaterial`, warm tint, hairline border, soft
shadow, spring animation, amber active indicator) instead of the solid
bottom bar. Chips, search fields, log terminals and text fields are
frosted glass too, and sheets/modals render as glass over the page
behind them (translucent background + warm veil). No pink, no Obsidian
Glass black/pink look — the glass is warm/amber-tinted throughout.
All v5 features are kept — nothing was dropped.
It is **not** a clone of Vercat, Vamp Control, or any other app, and it contains
no code, assets, or branding from those apps.

## v5 — Bento Ops redesign (approved Concept C, superseded by v6)

The whole UI was rebuilt from scratch in the Bento Ops style, approved from
the relayout board: warm graphite `#121110` canvas, surface `#1E1C1A`,
surface 2 `#2A2724`, border `#35312D`, text `#FFF8EE`, muted `#B8AEA0`,
amber accent `#FFB224`, peach `#FF7A59` for secondary actions, success
`#6EE7A0`. Type is rounded bold (Manrope feel) with sentence case
everywhere — no all-caps kickers — and monospace only for commit hashes,
URLs, schedules and log lines. Every page is a modular bento tile grid:
Home is 1 large visitors tile + 2 medium (deploys, errors) + 3 small
(spend, domains, cron) tiles; Projects is a 2-column tile grid with a live
pulse dot; Deployments is a tile timeline with the status colour filling
the tile edge; Analytics is a tile wall with tap-to-expand charts; Usage
is small tiles with big numbers; Domains tiles carry an expiry ring;
Env Vars are one tile per variable, tap to expand; Cron is small tiles
with the next run big; Alerts and Settings are tile groups with icons;
More is a tile launcher grid. Navigation is a solid warm-graphite bottom
bar (Home · Projects · Deploys · Logs · More) with an amber active
indicator. All v4 features are kept — nothing was dropped.
It is **not** a clone of Vercat, Vamp Control, or any other app, and it contains
no code, assets, or branding from those apps.

## v4 — Obsidian Glass redesign (approved Concept A, superseded by v5)

The whole UI was rebuilt from scratch in the Obsidian Glass style: obsidian
black `#0A0A0B` canvas with a slate-blue radial glow, frosted glass cards
(white 8–12% fill, 12% border), SF Pro Display 28–34pt titles, SF Pro Text
body, SF Mono only for commit hashes and URLs, green only for “Ready”, red
reserved for failures, blue `#0070F3` only for links, pink `#FA2E52` for
primary actions. Navigation is now Home (Overview) · Projects · Deploys ·
Logs · More (Analytics, Usage, Alerts, Settings, Connect), with a floating
pill tab bar. All v3 features are kept — nothing was dropped.
It is **not** a clone of Vercat, Vamp Control, or any other app, and it contains
no code, assets, or branding from those apps. The visual language (dark glass,
faint grid, serif title, mono labels, pink pill button, floating glass tab bar)
was inspired by a screenshot the user supplied, re-imagined for Vercel content.

## What it does

| Area | Features |
|---|---|
| Connect | Paste a Vercel Personal Access Token. Stored in iOS Keychain, sent only to `https://api.vercel.com`. |
| Projects | Teams + projects overview, health at a glance, search, pin projects, switch teams. |
| Deployments | Production + preview, search by branch / commit / author, filter by environment and status, deployment detail. |
| Logs | Build logs + runtime/request logs, level + text filters, live tail toggle, copy, hand-off to an AI agent via Share Sheet. |
| Actions | Redeploy, promote to production, roll back, cancel — every action behind a confirmation alert. Retry is covered by Redeploy on a failed deployment. |
| Project detail | Domains (verified status), environment variables (read / add / delete, per environment), cron jobs (list + run on demand). |
| Usage & spend | Plan, included credit, used %, spend by product, invoices note. |
| Analytics | Visitors, pageviews, top pages, referrers, devices (7 / 30 / 90 day picker). |
| Alerts | In-app list: deploy failed / shipped / promoted, unread badges, mark-as-read. |
| Settings | Token management, team, about, disconnect. |

## Demo vs Live

- **No token → Demo Mode.** The app runs immediately with realistic sample
  projects (`storefront`, `blog`, `docs`, `api`), deployments, logs, usage and
  analytics. Every Demo screen is labelled DEMO.
- **With a token → Live.** All lists, logs and actions call the Vercel REST API.
  Actions in Demo Mode are simulated and say so.
- Push notifications and Live Activities are **not** in this build — they need a
  push provider / server. Alerts are listed in-app instead.

## How to open in Xcode

1. Requires macOS, Xcode 16, iOS 17+ deployment target, Swift 5.10.
2. Open `VercelDashboard.xcodeproj` in Xcode.
3. Select the `VercelDashboard` scheme, pick an iPhone simulator or device.
4. Run (⌘R). The app opens in Demo Mode.
5. To go live: in the app tap `+` → paste a Vercel token → Connect.

### Create a Vercel token

1. Go to [vercel.com/account/tokens](https://vercel.com/account/tokens) (or
   Vercel Dashboard → Settings → Tokens).
2. Create a token with scopes for projects and deployments.
3. Paste it in the app. It is saved in the Keychain only — never in a file,
   log, or any other server.

## How to build an IPA with GitHub Actions

The workflow is at `.github/workflows/build-ipa.yml`.
It runs on `macos-latest`, selects Xcode 16, archives with `xcodebuild`,
exports an IPA, and uploads it as a workflow artifact (`VercelDashboard-IPA`).

### 1. Push to GitHub

```bash
git init
git add .
git commit -m "Vercel Dashboard iOS"
git branch -M main
git remote add origin git@github.com:<you>/<repo>.git
git push -u origin main
```

### 2. Add GitHub secrets (Repository → Settings → Secrets and variables → Actions)

| Secret | What it is | Required? |
|---|---|---|
| `BUNDLE_ID` | Your app bundle ID, e.g. `dev.yourname.vercel-dashboard` | Recommended — defaults to `dev.example.vercel-dashboard` |
| `APPLE_TEAM_ID` | Apple Developer Team ID (10 chars) | For a **signed** IPA |
| `APPLE_PROFILE_NAME` | Exact name of your provisioning profile (as shown in Xcode / developer.apple.com) | For a **signed** IPA — the workflow fails early with a clear message if this is missing, instead of failing at export after archiving |
| `APPLE_CERTIFICATE_P12` | Base64 of your `.p12` distribution certificate: `base64 -i cert.p12 \| pbcopy` | For a **signed** IPA |
| `CERTIFICATE_PASSWORD` | Password for that `.p12` | For a **signed** IPA |
| `PROVISIONING_PROFILE` | Base64 of your `.mobileprovision` (Ad Hoc or App Store): `base64 -i profile.mobileprovision \| pbcopy` | For a **signed** IPA |

**Do not commit any certificate, `.p12`, or `.mobileprovision` to the repo.**
They are in `.gitignore`. Only put them in GitHub Secrets.

> **Important — ExportOptions.plist:** the workflow generates
> `ExportOptions.plist` at build time with method `ad-hoc`, using the
> `APPLE_PROFILE_NAME` secret for the `provisioningProfiles` entry.
> It must be the exact name of your provisioning profile, and the method
> must match your profile type (`ad-hoc`, or change it to
> `app-store-connect` / `development` in `.github/workflows/build-ipa.yml`
> to match your profile). If the name does not match, the export step
> fails — put your real profile name in the secret and re-run.

### 3. Run the Action

Actions → **Build IPA** → Run workflow (or push to `main` / tag `v*`).
Download the IPA from the run's Artifacts.

### Signed vs unsigned

- **With all six secrets:** the Action archives, signs, and exports a
  signed IPA you can install via TestFlight (App Store Connect), AltStore,
  or Apple Configurator, depending on the profile type.
- **Without signing secrets:** the Action builds with
  `CODE_SIGNING_ALLOWED=NO` and packages an **unsigned** IPA.
  An unsigned IPA cannot be installed on a locked iPhone directly.
  Sign it afterwards with AltStore / Sideloadly (free Apple ID, 7-day
  expiry), or add the secrets above and re-run for a signed build.
- No real certificates are included in this repo. You must supply your own
  Apple Developer signing identity — that is the one step no one else can
  do for you without your Apple account.

## How to install the IPA

- **TestFlight (signed, App Store profile):** upload the IPA to App Store
  Connect with Transporter / Xcode, add testers in TestFlight.
- **AltStore (signed or re-signed):** open AltStore → My Apps → `+` → pick the IPA.
- **Apple Configurator (signed):** connect the iPhone, drag the IPA onto the device.
- **Sideloadly (unsigned):** sign with your free Apple ID, then install.

## Tech notes

- SwiftUI, iOS 17+, Xcode 16, Swift 5.10. No third-party dependencies.
- `VercelAPI` (actor, async/await, Codable) talks to `api.vercel.com`:
  `/v9/projects`, `/v6/deployments`, `/v13/deployments/{id}`,
  `/v13/deployments/{id}/redeploy|promote`, `/v2/deployments/{id}/events`,
  `/v9/projects/{id}/domains`, `/v9/projects/{id}/env`, `/v1/usage`.
  Cron listing and Web Analytics use the endpoints available on your plan
  and fall back to labelled Demo data when the API does not return them.
- Design: Bento Ops layout with a glass SwiftUI language — frosted glass
  tiles (`ultraThinMaterial` / `thinMaterial`, warm tints, hairline white
  borders, top sheen), a floating glass pill tab bar, amber `#FFB224`
  accent, rounded bold type, sentence case, monospace only for hashes /
  URLs / schedules. On iOS 26 the materials automatically pick up the
  system glass look.
- File layout: `Models/`, `Services/` (API, Keychain, Demo data, AppState),
  `ViewModels/`, `Views/`, `Design/` (theme + glass components).

## Licence

Original code in this repository, MIT-licensed by its author.
Vercel is a trademark of Vercel, Inc. This app is an independent client
and is not affiliated with or endorsed by Vercel.
