# Project Agent Instructions

These instructions apply to the entire `dojo_desk_app` repository.

## Agent Workflow

- Use relevant Codex skills, plugins, and MCP tools whenever they fit the task.
- Inspect the existing code before making changes, and follow local patterns unless there is a clear reason to improve them.
- Keep changes scoped to the request. Avoid unrelated refactors, formatting churn, or dependency changes.
- Verify meaningful code changes with the appropriate Flutter/Dart command, such as `dart format`, `flutter analyze`, or focused tests.

## Flutter Architecture

- Write modular code. Prefer small, focused files and components over large screens that mix UI, state, data access, and business logic.
- Separate responsibilities by layer:
  - UI/widgets: rendering, layout, user interaction wiring.
  - State/controllers/providers: screen state, async orchestration, user actions.
  - Services/repositories: API calls, storage, platform integrations, and data mapping.
  - Models/domain: typed data structures and business entities.
- Follow SOLID principles:
  - Keep classes and widgets focused on one responsibility.
  - Depend on abstractions for services/repositories when practical.
  - Extend behavior through composition instead of modifying unrelated code.
  - Avoid leaking implementation details across layers.

## State Management

- Use Riverpod as the default state management solution.
- Prefer typed providers, `Notifier`/`AsyncNotifier`, and immutable state models for feature state.
- Keep provider logic testable. Avoid placing business logic directly inside widgets.
- Do not introduce another state management package unless the project explicitly requires it.

## Styling And Theme

- Centralize app styling through shared theme files instead of ad hoc inline styling.
- Define colors, typography, spacing, shapes, and component styles in one reusable theme/design layer.
- Use theme values from `ThemeData`, `ColorScheme`, text styles, and shared constants/extensions in widgets.
- Keep fonts centralized. Add and reference custom fonts through `pubspec.yaml` and theme configuration.
- Avoid hard-coded colors, text styles, and repeated spacing values inside feature widgets unless they are genuinely one-off.

## Code Quality

- Prefer clear names, immutable data where possible, and explicit types for public APIs.
- Keep widgets composable and easy to preview or test.
- Handle loading, empty, error, and success states intentionally for async UI.
- Add focused tests for business logic, provider behavior, and high-risk changes.
- Keep generated files and dependency updates intentional and reviewable.
