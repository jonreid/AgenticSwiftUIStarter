# Agentic SwiftUI Starter

A SwiftUI app template wired for test-driven development and agentic coding:

- “Core” Swift Package for view-independent logic with blazingly fast tests.
- Expressive tests of SwiftUI views using ViewInspector with boilerplate helpers.
- Pre-commit gate that does formatting, SwiftLint autofixes, shell script linting, build, and Core tests.
- [habit-hooks](https://github.com/habit-hooks/habit-hooks) gate that reports code smells (including SwiftLint violations and copy-paste) after each commit, coaching Claude Code to fix them, and blocks pushes while smells remain.

## Getting started

Create a repo from this template. Then from the project root:

```sh
./setup/rename.sh NameOfYourApp  # rename AppNamePlaceholder everywhere
./setup/install.sh               # install tools + git hooks
```

`install.sh` does the following:

- Uses Homebrew to install SwiftFormat, SwiftLint, ShellCheck, jscpd, xcbeautify, and habit-hooks.
- Installs a pre-commit hook that runs `scripts/pre_commit_checks.sh`.
- Installs a post-commit hook that runs `scripts/post_commit_checks.sh`.
- Installs a pre-push hook that runs `scripts/check_smells.sh`.
- Does an initial build to resolve package dependencies so that build scripts can skip package resolution.

Agents use Xcode's MCP server to open the project in Xcode and run app tests. To let them:

1. In Xcode > Settings > Intelligence, set “Allow External Agents to Use Xcode Tools” to Always.
2. The first time you launch `claude` in the project, approve the `xcode` MCP server.

## License

Use, copy, modify, and distribute this template for any purpose, with no attribution required. Your project's license is yours to choose. Files with their own license header keep that license. The template is provided as is, without warranty of any kind.

## About the Author

Jon Reid is the author of _[iOS Unit Testing by Example](https://iosunittestingbyexample.com)._  
Find more at [Quality Coding](https://qualitycoding.org).

[![Bluesky](https://img.shields.io/bluesky/followers/qualitycoding.org)](https://bsky.app/profile/qualitycoding.org)
[![Mastodon](https://img.shields.io/mastodon/follow/109765011064804734?domain=https%3A%2F%2Fiosdev.space)](https://iosdev.space/@qcoding)
[![GitHub](https://img.shields.io/github/stars/jonreid)](https://github.com/jonreid)
