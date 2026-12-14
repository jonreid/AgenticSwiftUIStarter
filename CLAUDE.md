# AppNamePlaceholder

## Where code goes

- Put logic, view models, networking and persistence in `AppNamePlaceholderCore` package, where tests run in seconds.
- Keep app views humble (Humble Object pattern): show view model state, pass user actions to view model, hold only view-local UI state like focus or whether confirmation is showing.
- Make view conform to `TestableView` when tests need it hosted: to see effect of `@State` changing, or to inject `@Environment` value. Keep `@State` private unless tests read it directly, like view model the view owns.

## Localization

- Core text goes in Core's `Localizable.xcstrings` under snake_case key. Look up with `localizedString(key, args...)` so Core tests can check it.
- View literals go in app's `Localizable.xcstrings`, keyed by English text.

## Tests

- Test behavior in Core. App tests check only what depends on SwiftUI: what view shows for given state, user actions it passes on, styling, and SwiftUI types like Layout and ButtonStyle.
- Core: run `scripts/test_core.sh` from project root. Add `--strings` after changing Core's `Localizable.xcstrings`.
- App: run with Xcode MCP `RunAllTests`, or `RunSomeTests` for a few. If project isn't open (`XcodeListWorkspaces`), open it with `XcodeOpenWorkspace`.
- Use Swift Testing unless test needs ViewInspector or ApprovalTests (XCTest only).

## Committing

Let pre-commit hook (`scripts/pre_commit_checks.sh`) format, lint and run Core tests: commit as soon as change is ready.
