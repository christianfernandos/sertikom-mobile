<!-- Use this file to provide workspace-specific custom instructions to Copilot. For more details, visit https://code.visualstudio.com/docs/copilot/copilot-customization#_use-a-githubcopilotinstructionsmd-file -->

## Project
- Flutter (Dart) mobile app: "Agenda Nusantara".
- Offline-only: store all data locally via SQLite using `sqflite`.

## Conventions
- Use `async/await` for all DB work.
- Keep DB logic isolated in `lib/database/database_helper.dart`.
- Use `StatefulWidget` for screens with dynamic data.
- Date format storage: `yyyy-MM-dd` (for due/completed), and ISO8601 for `created_at`.
- Format Indonesian locale in UI using `intl` locale `id_ID`.
