# Agentic SwiftUI Starter

[![Build](https://github.com/jonreid/AgenticSwiftUIStarter/actions/workflows/build.yml/badge.svg)](https://github.com/jonreid/AgenticSwiftUIStarter/actions/workflows/build.yml)

A SwiftUI template app for agentic coding with rapid test feedback, by the author of _[iOS Unit Testing by Example](https://iosunittestingbyexample.com)._ Inspired by [AgenticStarterProject](https://github.com/SDiamante13/AgenticStarterProject) by [Steven Diamante](https://diamantetechcoaching.com).

## Features

### Agent support

- Ready for Claude Code, with a hook that checks each commit for code smells and coaches it to fix them.
- Works with other agents too: they can read `AGENTS.md`, and get the same coaching in the output of `git commit`.
- Xcode's MCP server, so agents can render previews, and run app tests more quickly than with `xcodebuild test`. Agents other than Claude Code may need you to set it up (`xcrun mcpbridge`).
- `AGENTS.md` that tells agents where code goes, which tests go where, and to check SwiftUI previews in light mode, dark mode, and the largest Dynamic Type size.
- [Domain glossary](https://martinfowler.com/bliki/GeneratedGlossary.html) (`docs/glossary.md`) that gives you and your agents a shared language for user-facing text, identifiers, tests, prompts, and commits. Agents propose new terms as they emerge.
- Test scripts with short output, to save tokens.

### Architecture and testing

- “Core” Swift Package for everything but the views, including view models, with blazingly fast tests.
- [Humble](https://martinfowler.com/bliki/HumbleObject.html) views: they show view model state and pass along user actions, so most behavior can be tested in Core.
- Expressive [tests of SwiftUI views](https://qualitycoding.org/beyond-ui-tests-why-swiftui-unit-testing-matters/) using [ViewInspector](https://qualitycoding.org/viewinspector-swiftui-testing/), with helpers for views whose state changes (`TestableView`) and for sheets (`inspectableSheet`, adapted from [ViewInspector's guide](https://github.com/nalexn/ViewInspector/blob/master/guide_popups.md) by Alexey Naumov).
- [App launch bypass](https://qualitycoding.org/bypass-swiftui-app-launch-unit-testing/) for tests, so `ContentView` doesn't load and interfere with them.
- Test plan with full interoperability between Swift Testing and XCTest, so a failed assertion from either one fails the test.
- String Catalogs for app and Core, with generated symbols so Core tests can check text.

### Code quality

- Swift 6 language mode, so the compiler checks for data races.
- Strict SwiftLint configuration with over 100 opt-in rules, including accessibility checks.
- Pre-commit hook that formats code with SwiftFormat, autofixes SwiftLint violations, lints shell scripts with ShellCheck, and builds and tests Core.
- Integration with [habit-hooks](https://habit-hooks.com) by [Ivett Ördög](https://ivettordog.com) that reports code smells (including SwiftLint violations and copy-paste) after each commit, whether made by you or an agent, with coaching on how to fix them. It blocks pushes while smells remain. Test code is allowed longer repeated passages than production code.
- [XcodeWarnings](https://github.com/jonreid/XcodeWarnings) to [turn on more compiler and static analyzer warnings](https://qualitycoding.org/xcode-warnings/).
- `ThirdParty` and `vendor` folders, if you add them, are exempt from formatting, linting, and copy-paste checks.

### Continuous integration

- [GitHub Actions workflow](https://qualitycoding.org/github-actions-ci-xcode/) that runs Core tests, app tests, and a release build. It caches Swift packages and a warmed-up simulator.
- Dependabot updates for GitHub Actions that [merge themselves](#dependabot-auto-merge) once CI passes. They don't cover Swift packages.

## Requirements

- Xcode 27, for Swift 6.4's full interoperability between Swift Testing and XCTest
- [Homebrew](https://brew.sh)

## Getting started

[Create a repo from this template](https://github.com/jonreid/AgenticSwiftUIStarter/generate) and clone it. Or do both from the command line:

```sh
gh repo create NameOfYourApp --template jonreid/AgenticSwiftUIStarter --private --clone
```

Your repo starts with a single commit, without the starter's history. Then from the project root:

```sh
./setup/rename.sh NameOfYourApp  # rename AppNamePlaceholder everywhere
./setup/install.sh               # install tools + git hooks
```

`rename.sh` stages its changes. Review them with `git diff --staged`, then commit.

`install.sh` installs the tools with Homebrew, sets up the Git hooks, and resolves package dependencies.

To let agents use Xcode:

1. In Xcode > Settings > Intelligence, set “Allow External Agents to Use Xcode Tools” to Always.
2. The first time you launch `claude` in the project, approve the `xcode` MCP server.

### Make it yours

- Replace this README with your own. Keep the instruction to run `./setup/install.sh`: Git doesn't clone hooks, so each fresh clone needs it.
- Set your bundle identifier and signing team in Xcode.
- To run app tests on a simulator other than iPhone 17, edit `SIMULATOR` in `scripts/simulator.sh`.
- To run GitHub Actions with an Xcode version other than 27.2, edit `DEVELOPER_DIR` in `.github/workflows/build.yml`.
- Add your app's terms to `docs/glossary.md` as its domain emerges.
- When you add a second language, extend the preview check in `AGENTS.md` to also render the longest language, plus a right-to-left one if you support any.

### Running tests

From the project root:

```sh
scripts/test_core.sh  # Core tests, no simulator needed
scripts/test_app.sh   # app tests, in the simulator
```

Or run the app tests in Xcode with Product > Test.

### Dependabot auto-merge

Settings and secrets don't carry over from the template, so set these in your GitHub repo:

1. In Settings > General, turn on “Allow auto-merge”.
2. In Settings > Secrets and variables > Dependabot, add `GH_ACTION_TOKEN` holding a classic personal access token with `repo` and `workflow` scopes.

Thanks to [Llewellyn Falco](https://llewellynfalco.blogspot.com) for the auto-merge trick.

## License

Use, copy, modify, and distribute this template for any purpose, with no attribution required. Your project's license is yours to choose. Files with their own license header keep that license. The template is provided as is, without warranty of any kind.

## See Also

- [TDD Skill](https://github.com/jonreid/TDDSkill): Keep your agent from jumping straight to code and backfilling potentially meaningless tests. Create a test plan. Go through red/green/refactor in small steps. Predict each failure and success, stopping when something unexpected occurs.
- [ViewInspector Skill](https://github.com/jonreid/ViewInspectorSkill): Write SwiftUI unit tests by looking up what ViewInspector supports, instead of guessing.
- [TestableView](https://github.com/jonreid/TestableView): Simplify ViewInspector tests that use `@State` or `@Environment`, so you can concentrate on what you are testing.
- [Discovery Tree Skill](https://github.com/jonreid/DiscoveryTreeSkill): Instead of a flat to-do list, see your work as a tree. Break tasks into subtasks (and sub-subtasks) only as you discover what they need, and see at a glance what’s done, in progress, or blocked.

## About the Author

Jon Reid is the author of _[iOS Unit Testing by Example](https://iosunittestingbyexample.com)._  
Find more at [Quality Coding](https://qualitycoding.org), including the [TDD with SwiftUI series](https://qualitycoding.org/tdd-swiftui-series/).

[![Bluesky](https://img.shields.io/bluesky/followers/qualitycoding.org)](https://bsky.app/profile/qualitycoding.org)
[![Mastodon](https://img.shields.io/mastodon/follow/109765011064804734?domain=https%3A%2F%2Fiosdev.space)](https://iosdev.space/@qcoding)
[![GitHub](https://img.shields.io/github/stars/jonreid)](https://github.com/jonreid)
