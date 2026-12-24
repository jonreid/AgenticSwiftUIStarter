# AppNamePlaceholder

## Domain language

- Read docs/glossary.md before domain work; use its terms in names, tests, prompts, commits, and its UI column for user-facing text.
- When a new domain term emerges or a term's meaning shifts, propose a glossary entry. Once agreed, rename matching folders, types and tests.

## Where code goes

- Put logic, view models, networking and persistence in `AppNamePlaceholderCore` package, where tests run in seconds.
- Keep app views humble (Humble Object pattern): show view model state, pass user actions to view model, hold only view-local UI state like focus or whether confirmation is showing.
- Group files in folders by screen or use case, nested under domain area, like `Account/SignIn`. Name folders with glossary terms, not kinds of code like `Views` or `ViewModels`.
- Mirror folder paths across app, Core, and their tests, so view, view model and tests are easy to find from each other.

## Xcode MCP

Before first Xcode MCP call that needs project, run `XcodeOpenWorkspace`. Pass the `workspaceIdentifier` it returns to later calls.

## Tests

- Test behavior in Core. App tests check only what depends on SwiftUI: what view shows and enables for each state, styling that carries meaning (like red delete button, or count turning red near its limit), user actions it passes on, and SwiftUI conformances like custom Layout, ButtonStyle or ViewModifier.
- Core: run `scripts/test_core.sh` from project root.
- App: run with Xcode MCP `RunAllTests`, or `RunSomeTests` for a few.
- Use Swift Testing unless test needs ViewInspector (XCTest only).
- Make view conform to `TestableView` when tests need it hosted: to see effect of `@State` changing, or to inject `@Environment` value. Keep `@State` private unless tests read it directly, like view model the view owns.

## Appearance

- Give each screen a `#Preview` per distinct state, named by state, like "Empty", "Loaded" and "Error".
- After changing a view, render each preview of its screen with `RenderPreview` three ways: Light Appearance, Dark Appearance, and AX 5 Dynamic Type. Done when no snapshot shows clipping or overlap, and color pairs meet WCAG AA contrast.

## Localization

- Core text goes in Core's `Localizable.xcstrings` under camelCase key matching its generated symbol. Look up with `String(localized: .symbolName(args))` so Core tests can check it.
- Use positioned placeholders (`%1$@ … %2$@`) when 2+ arguments, `%lld` for integers (`%d` generates `Int32`).
- View literals go in app's `Localizable.xcstrings`, keyed by English text.

## Committing

Pre-commit hook (`scripts/pre_commit_checks.sh`) autofixes and formats Swift, lints shell scripts, and runs Core tests.

After commit, `habit-hooks` reports smells, including all SwiftLint violations and duplication. Fix them in Refactor phase, as separate commits. Snooze only with explicit user approval. Pre-push hook blocks push while smells remain.
