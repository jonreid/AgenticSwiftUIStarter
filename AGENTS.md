# AppNamePlaceholder

## Domain language

- Before naming types, tests or folders, or writing user-facing text, read `docs/glossary.md`. Use its terms in names, tests, prompts and commits, and its UI column for user-facing text.
- When a new domain term emerges or a term's meaning shifts, propose a glossary entry. Once agreed, rename until no folder, type, test or doc uses the old name.

## Where code goes

- Put logic, view models, networking and persistence in `AppNamePlaceholderCore` package, where tests run in seconds.
- Keep app views humble (Humble Object pattern). They hold only view-local UI state, like focus or whether confirmation is showing.
- Group files in folders by screen or use case, nested under domain area, like `Account/SignIn`. Name folders with glossary terms, not kinds of code like `Views` or `ViewModels`. Code shared across domain areas goes in `Shared`.
- Mirror folder paths across app, Core, and their tests.

## Xcode MCP

Before first Xcode MCP call that needs project, run `XcodeOpenWorkspace`. Pass the `workspaceIdentifier` it returns to later calls.

## Tests

- Test behavior in Core. App tests check only what depends on SwiftUI: what view shows and enables for each state, styling that carries meaning (like red delete button, or count turning red near its limit), user actions it passes on, and SwiftUI conformances like custom Layout, ButtonStyle or ViewModifier.
- Core: run `scripts/test_core.sh` from project root.
- App: run with Xcode MCP. Use `RunSomeTests` while working. Before committing changes to app code, or Core code it uses, `RunAllTests` must pass.
- Use XCTest for ViewInspector tests, Swift Testing for everything else.
- Make view conform to `TestableView` when tests need it hosted: to see effect of `@State` changing, or to inject `@Environment` value. Keep `@State` private unless tests read it directly, like view model the view owns.

## Appearance

- Give each screen a `#Preview` per distinct state, named by state, like "Empty", "Loaded" and "Error".
- Before committing a change to how a view looks, render its previews and its screen's with `RenderPreview` three ways: Light Appearance; Dark Appearance; and, on smallest iPhone simulator, AX 5 Dynamic Type. Done when you have opened every snapshot, none shows clipping or overlap, and measured contrast of each color pair you changed meets WCAG AA.

## Localization

- Core text goes in Core's `Localizable.xcstrings` under camelCase key, with `"extractionState" : "manual"` so its symbol gets generated. Look up with `String(localized: .keyName(args))`.
- In Core text, use positioned placeholders (`%1$@ … %2$@`) when 2+ arguments, `%lld` for integers (`%d` generates `Int32`).
- View literals go in app's `Localizable.xcstrings`, keyed by the literal itself.

## Committing

- Leave Swift formatting and shell script linting to pre-commit hook, which also runs Core tests.
- When refactoring, commit each single refactoring. Hook's test run replaces any test script a skill calls for.
- After commit, fix smells that `habit-hooks` reports, in Refactor phase, as separate commits, until `scripts/check_smells.sh` passes. Snooze only with explicit user approval.
