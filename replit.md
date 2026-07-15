# Lumora - AI Study OS

A Flutter web app with a dreamy glassmorphism UI. Three screens: Home Dashboard, AI Study Chat, and Study Planner.

## Run & Operate

- **Flutter app** — Workflow: `Lumora Flutter App` (runs on port 3000)
- `cd lumora && flutter pub get` — install/update dependencies
- `cd lumora && flutter build web` — build production web bundle
- Hot restart in the workflow console: press `R`

## Stack

- Flutter 3.32 / Dart 3.8 (web target)
- google_fonts, flutter_animate, percent_indicator, animated_text_kit
- Glassmorphism via native `BackdropFilter` + `ClipRRect`

## Where things live

- `lumora/lib/main.dart` — app entry point + bottom navigation
- `lumora/lib/screens/home_screen.dart` — dashboard with progress ring, stat cards, subject bars
- `lumora/lib/screens/chat_screen.dart` — AI chat with bubble UI, typing indicator
- `lumora/lib/screens/planner_screen.dart` — weekly planner with timeline, task toggle, add-task sheet
- `lumora/lib/theme/app_theme.dart` — color palette and gradient definitions
- `lumora/lib/widgets/glass_card.dart` — reusable frosted-glass card + GlowOrb
- `lumora/lib/widgets/gradient_background.dart` — full-page cosmic background with orbs

## Architecture decisions

- Glassmorphism implemented manually with `BackdropFilter` + `ImageFilter.blur` — more reliable on web than pub packages
- `IndexedStack` used for navigation to preserve scroll/state across tabs
- All animations via `flutter_animate` extension methods for minimal boilerplate
- Tasks in PlannerScreen are in-memory local state; tapping a task card toggles done/undone

## User preferences

_Populate as you build._

## Gotchas

- `flutter run -d web-server` requires the workflow to run from inside the `lumora/` directory
- Never call `flutter run` at the workspace root — it's a pnpm monorepo and has no flutter project there
- Always use `--no-pub` flag in the workflow command since pub get is run separately
