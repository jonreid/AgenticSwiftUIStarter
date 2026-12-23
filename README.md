# Agentic SwiftUI Starter

A SwiftUI app template wired for test-driven development and agentic coding:

- “Core” Swift Package for view-independent logic with blazingly fast tests.
- Expressive tests of SwiftUI views using ViewInspector with boilerplate helpers.
- Pre-commit gate that does formatting, SwiftLint autofixes, shell script linting, and Core build and tests.
- [habit-hooks](https://github.com/habit-hooks/habit-hooks) gate that reports code smells (including SwiftLint violations and copy-paste) after each commit, whether made by you or Claude Code, with coaching on how to fix them. It blocks pushes while smells remain.
- GitHub Actions workflow that runs Core tests, app tests, and a release build.

## Requirements

- Xcode 27
- [Homebrew](https://brew.sh)

The app's deployment target is iOS 26.0.

## Swift settings

App and Core share these settings:

- Swift 6 language mode, so the compiler checks for data races.
- Approachable Concurrency, so `nonisolated` async functions run on the caller's actor. Mark CPU-heavy ones `@concurrent` to keep them off the main thread.
- Member import visibility, so each file imports the modules whose members it uses.

One difference: app code is `@MainActor` by default, and Core code isn't.

The app's settings are at project level, so new targets inherit them. Core's are in `Package.swift`.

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

`install.sh` does the following:

- Uses Homebrew to install SwiftFormat, SwiftLint, ShellCheck, jscpd, xcbeautify, and habit-hooks.
- Installs a pre-commit hook that runs `scripts/pre_commit_checks.sh`.
- Installs a post-commit hook that runs `scripts/post_commit_checks.sh`.
- Installs a pre-push hook that runs `scripts/check_smells.sh`.
- Resolves package dependencies so that build scripts can skip package resolution.

Agents use Xcode's MCP server to open the project in Xcode and run app tests. To let them:

1. In Xcode > Settings > Intelligence, set “Allow External Agents to Use Xcode Tools” to Always.
2. The first time you launch `claude` in the project, approve the `xcode` MCP server.

### Make it yours

- Replace this README with your own.
- Add your app's terms to `docs/glossary.md` as its domain emerges. Agents use them in names, tests, and commits.

### Dependabot auto-merge

Dependabot checks daily for GitHub Actions updates, and its pull requests merge themselves once CI passes. Settings and secrets don't carry over from the template, so set these in your GitHub repo:

1. In Settings > General, turn on “Allow auto-merge”.
2. In Settings > Secrets and variables > Dependabot, add `GH_ACTION_TOKEN` holding a classic personal access token with `repo` and `workflow` scopes.

## License

Use, copy, modify, and distribute this template for any purpose, with no attribution required. Your project's license is yours to choose. Files with their own license header keep that license. The template is provided as is, without warranty of any kind.

## About the Author

Jon Reid is the author of _[iOS Unit Testing by Example](https://iosunittestingbyexample.com)._  
Find more at [Quality Coding](https://qualitycoding.org).

[![Bluesky](https://img.shields.io/bluesky/followers/qualitycoding.org)](https://bsky.app/profile/qualitycoding.org)
[![Mastodon](https://img.shields.io/mastodon/follow/109765011064804734?domain=https%3A%2F%2Fiosdev.space)](https://iosdev.space/@qcoding)
[![GitHub](https://img.shields.io/github/stars/jonreid)](https://github.com/jonreid)
