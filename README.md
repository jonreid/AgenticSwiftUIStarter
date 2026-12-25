# Agentic SwiftUI Starter

A SwiftUI template app for agentic coding with rapid test feedback, by the author of _[iOS Unit Testing by Example](https://iosunittestingbyexample.com)._ Inspired by [AgenticStarterProject](https://github.com/SDiamante13/AgenticStarterProject) by [Steven Diamante](https://diamantetechcoaching.com).

## Contents

- [Features](#features)
  - [Agent Support](#agent-support)
  - [Architecture and Testing](#architecture-and-testing)
  - [Code Quality](#code-quality)
  - [Continuous Integration Tooling](#continuous-integration-tooling)
- [Requirements](#requirements)
- [Getting Started](#getting-started)
  - [Recommended Skills](#recommended-skills)
  - [Make It Yours](#make-it-yours)
  - [Dependabot Auto-Merge](#dependabot-auto-merge)
- [License](#license)
- [About the Author](#about-the-author)

## Features

### Agent Support

- Supports Claude Code, with a hook that checks each commit for code smells and coaches it to fix them. Other agents can also read `AGENTS.md`, and get the same coaching information from the output of `git commit`.
- Xcode's MCP server already enabled for Claude Code.
- `AGENTS.md` to specify where code and tests go. Also uses Xcode MCP to check SwiftUI previews in both light and dark mode, and with the biggest Dynamic Type size.
- [Domain glossary](https://martinfowler.com/bliki/GeneratedGlossary.html) (`docs/glossary.md`) that gives you and your agents a shared language. Used for user-facing text, identifiers, tests, prompts, and commits. Agents suggest new terms as they come up.
- Test scripts with concise output, significantly reducing token use.

### Architecture and Testing

- A simple App/Core division. The “Core” Swift Package excludes views and has blazingly fast tests. Views are [humble](https://martinfowler.com/bliki/HumbleObject.html), showing information from the view models and relaying user input. The view models live in the core. Most functionality can then be checked with the fastest tests.
- Uses Xcode MCP to run App tests — much faster than using `xcodebuild test`.
- Powerful [tests for SwiftUI views](https://qualitycoding.org/beyond-ui-tests-why-swiftui-unit-testing-matters/) using [ViewInspector](https://qualitycoding.org/viewinspector-swiftui-testing/). Helpers are provided to simplify testing views which change state ([TestableView](https://github.com/jonreid/TestableView)) and for sheets (InspectableSheet).
- [App launch bypass](https://qualitycoding.org/bypass-swiftui-app-launch-unit-testing/) to keep the first view from loading during testing.
- Full interoperability between Swift Testing and XCTest. A failed assertion from either will cause tests to fail regardless of the test runner.
- String Catalogs for App and Core, with generated symbols so Core tests can check text.

### Code Quality

- Swift 6 language mode to detect data races.
- Strict SwiftLint configuration with over 100 opt-in rules, including accessibility checks.
- Pre-commit hook that automatically formats code with [SwiftFormat](https://github.com/nicklockwood/swiftformat), auto-corrects [SwiftLint](https://github.com/realm/swiftlint) issues, checks shell scripts with [ShellCheck](https://www.shellcheck.net), and runs the Core tests.
- Uses [habit-hooks](https://habit-hooks.com) by [Ivett Ördög](https://ivettordog.com) to run SwiftLint and [jscpd](https://github.com/kucherenko/jscpd) copy-paste detection. It maps smells to coaching on how to fix the underlying issue instead of just satisfying the metrics. These checks are non-blocking on each commit so you can add refactoring. Pushes are prevented while smells remain.
- [XcodeWarnings](https://github.com/jonreid/XcodeWarnings) to [enable additional compiler and static analysis warnings](https://qualitycoding.org/xcode-warnings/).
- If you add `ThirdParty` or `vendor` folders, they are excluded from formatting, linting, and copy-paste checks.

### Continuous Integration Tooling

- [GitHub Actions workflow](https://qualitycoding.org/github-actions-ci-xcode/) that runs Core tests and App tests, and does a release build. It caches Swift packages and a warmed-up simulator.
- Dependabot updates for GitHub Actions are [automatically merged](#dependabot-auto-merge) once CI actions pass.

## Requirements

- Xcode 27 to take advantage of full Swift Testing and XCTest interoperability in Swift 6.4
- [Homebrew](https://brew.sh)

## Getting Started

[Create a repo from this template](https://github.com/jonreid/AgenticSwiftUIStarter/generate). Your new repo starts with its own history. Then from the project directory:

```sh
./setup/rename.sh NameOfYourApp  # rename AppNamePlaceholder everywhere
./setup/install.sh               # install tools + git hooks
```

`rename.sh` stages changes which you can review with `git diff --staged`. Commit when ready.

`install.sh` uses Homebrew to install required tools, then sets up the Git hooks. It also resolves package dependencies.

To let agents use Xcode:

1. In Xcode > Settings > Intelligence, set “Allow External Agents to Use Xcode Tools” to Always.
2. The first time you open `claude` in the project, authorize the `xcode` MCP server.

### Recommended Skills

- [TDD](https://github.com/jonreid/TDDSkill) (Jon Reid): Keep your agent from jumping straight to code and backfilling potentially meaningless tests. Create a test plan. Go through red/green/refactor in small steps. Predict each failure and success, stopping when something unexpected occurs.
- [Refactoring](https://github.com/lexler/skill-factory/tree/main/output_skills/practices/refactoring) (Lada Kesseler): Improve code in small, verified steps, committing after each change. Then take a step back and look for improvements it missed.
- [ViewInspector](https://github.com/jonreid/ViewInspectorSkill) (Jon Reid): Write SwiftUI unit tests by looking up what ViewInspector supports, instead of guessing.
- [SwiftUI Pro](https://github.com/twostraws/SwiftUI-Agent-Skill) (Paul Hudson): Review SwiftUI code for modern APIs, data flow, accessibility, localization, resizable layouts, and performance.
- [Discovery Tree](https://github.com/jonreid/DiscoveryTreeSkill) (Jon Reid): Instead of a flat to-do list, see your work as a tree. Break tasks into subtasks (and sub-subtasks) only as you discover what they need, and see at a glance what’s done, in progress, or blocked.

### Make It Yours

- Replace this README with your own. Keep the instruction to run `./setup/install.sh`: Git doesn't clone hooks, so each new clone requires this step.
- Specify your app’s bundle identifier and signing team in Xcode.
- To run App tests on a simulator other than iPhone 17, change the `SIMULATOR` variable in `scripts/simulator.sh`.
- To use a version of Xcode other than 27.2 to run GitHub Actions, change the `DEVELOPER_DIR` variable in `.github/workflows/build.yml`.
- Add your app's domain terminology to `docs/glossary.md`.
- When you add support for more languages, extend the preview check in `AGENTS.md` to also render the longest language — German is usually good for this. Also add a right-to-left language if you support any.

### Dependabot Auto-Merge

Neither settings nor secrets are inherited from the template. Instead, configure them in your own GitHub repository:

1. In Settings > General, turn on “Allow auto-merge”.
2. In Settings > Secrets and variables > Dependabot, add `GH_ACTION_TOKEN` holding a classic personal access token with `repo` and `workflow` scopes.

This enables an “auto-merge” job in the built-in workflow to keep your GitHub Actions dependencies up-to-date. Thanks to [Llewellyn Falco](https://llewellynfalco.blogspot.com) for sharing this auto-merge method.

## License

Use, copy, modify, and distribute this template for any purpose, with no attribution required. Your project's license is yours to choose. Files with their own license header keep that license. The template is provided as is, without warranty of any kind.

## About the Author

Jon Reid is the author of _[iOS Unit Testing by Example](https://iosunittestingbyexample.com)._  
Find more at [Quality Coding](https://qualitycoding.org), including the [TDD with SwiftUI series](https://qualitycoding.org/tdd-swiftui-series/).

[![Bluesky](https://img.shields.io/bluesky/followers/qualitycoding.org)](https://bsky.app/profile/qualitycoding.org)
[![Mastodon](https://img.shields.io/mastodon/follow/109765011064804734?domain=https%3A%2F%2Fiosdev.space)](https://iosdev.space/@qcoding)
[![GitHub](https://img.shields.io/github/stars/jonreid)](https://github.com/jonreid)
