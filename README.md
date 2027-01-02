<p align="center">
  <img src="docs/logo.svg" alt="Odit" width="140" />
</p>

<h1 align="center">Odit</h1>

<p align="center">
  A Mac app that has your coding agent audit your GitHub repositories, prove what it finds, and write the fixes you choose.
</p>

<p align="center">
  <a href="https://github.com/florentsorel/odit/actions/workflows/ci.yml">
    <img src="https://github.com/florentsorel/odit/actions/workflows/ci.yml/badge.svg" alt="CI status" />
  </a>
  <img src="https://img.shields.io/badge/macOS-26%2B-black?logo=apple" alt="macOS 26 or later" />
  <img src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white" alt="Swift 6" />
  <a href="LICENSE">
    <img src="https://img.shields.io/badge/license-MIT-green.svg" alt="License: MIT" />
  </a>
</p>

<p align="center">
  <img src="docs/images/main.webp" alt="The findings of a repository, with their score, their severity and the proof of the selected one" />
</p>

---

## Overview

Odit goes through your repositories one at a time, with the coding agent you already have on your Mac. Each audit is asked to look at a part of the code that the last ones did not, and to bring back its five best findings at most: performance, cost, reliability and security. Every finding comes with its proof, a score and, when it has them, its lines of code.

Then you decide. Reject a finding and say why, and the next audits are told not to report it again. Or ask for a fix, read it, and let Odit open the pull request.

---

## Features

- **Automatic audits**: one repository at the pace you choose, with a limit per day. A queue decides what goes first, and a repository can be picked more often than the others. Each audit counts toward the usage limits of the subscription of your agent, as if you had run the agent yourself, so start with a few a day.
- **Findings worth reading**: each one has a proof, a severity, and a score made of its impact, its reach, its confidence and the effort it takes.
- **Fixes you review**: the agent writes the change in a branch and a folder of its own. You read the diff, open it in your editor, change what you want, or throw it away.
- **Pull requests**: Odit commits, pushes and opens the pull request with the GitHub CLI, then closes the finding once it is merged.
- **Reviews**: when reviewers comment on the pull request, pick the comments worth fixing. The agent does them, and you read the result before it is pushed.
- **Your choice of model**: one for the audits, another for the fixes, and a different one for a repository or for the fix of a single finding.
- **A menu bar item**: Odit keeps auditing with its window closed. Nothing runs while the Mac sleeps.
- **Notifications**: for new findings, fixes that are ready, review comments, merged pull requests and audits that stop. No sound, and nothing for what is already on screen.
- **English and French**.

<p align="center">
  <img src="docs/images/review.webp" alt="A fix to review: its summary, then the lines that were added and removed" width="80%" />
</p>

---

## Requirements

- macOS 26 or later.
- A GitHub account.
- One of these agents, installed and signed in:

| Agent | Audits | Fixes |
| :--- | :---: | :---: |
| [Claude Code](https://code.claude.com/docs) | Yes | Yes |
| [Antigravity](https://antigravity.google) (its `agy` command) | Yes | Yes |
| [Codex](https://github.com/openai/codex) 0.180 or later | Not tested | Not tested |
| Gemini CLI, Cursor | Not yet | Not yet |

Codex is **not tested with a real account**. Its limits were checked with the real command line and a local server in place of OpenAI, but no model ever answered. If you use it, [tell me how it goes](https://github.com/florentsorel/odit/issues).

Odit finds Gemini CLI and Cursor on your Mac and lists them, but it cannot audit or write a fix with them yet.

- Git, which comes with the command line tools of Apple (`xcode-select --install`).
- The [GitHub CLI](https://cli.github.com), signed in, to open pull requests.

---

## Install

There is no release yet. Until the first one, [build Odit from the sources](#build).

Odit is not signed with an Apple developer certificate. macOS blocks the first launch of a downloaded copy: open **System Settings**, then **Privacy & Security**, and choose **Open Anyway**. A copy you build yourself is not blocked.

---

## Your code and your accounts

- **No server of ours.** The code goes from GitHub to your Mac. The agent you chose then sends what it reads to its provider (Anthropic for Claude Code, Google for Antigravity, OpenAI for Codex), under the terms of your account there. This includes the automatic audits. Odit has no account of its own and collects nothing.
- **An audit only reads.** Claude Code and Antigravity get no shell and no tool that writes, and their file tools are limited to a copy of the repository. Codex can only read through commands: each of them runs in a sandbox that reads that copy and the system, writes nothing but temporary files, and has no network. The hooks and settings that a repository brings with it are not run.
- **A fix only edits files.** The agent changes the files of its own copy, within the same limits, and is told to build and test nothing: check the change before you merge it.
- **Your GitHub token stays with Odit.** It is kept in the Keychain, or asked from the GitHub CLI each time if you sign in with it, and never given to the agent. GitHub has no read-only access to private repositories for this kind of sign-in, so the token could write, but Odit only reads with it. Pushes and pull requests use the account of the GitHub CLI.
- **Nothing is pushed by itself.** A fix stays on your Mac until you create its pull request. Your own clones are never touched: an audit works in a temporary copy that is deleted afterwards, and the fixes are in `~/.odit`.

---

## Build

You need Xcode 27.

```bash
git clone https://github.com/florentsorel/odit.git
cd odit
xcodebuild -project Odit.xcodeproj -scheme Odit -derivedDataPath build build
open build/Build/Products/Debug/Odit.app
```

The rules of the app are in a Swift package with its own tests:

```bash
swift test --package-path Packages/OditCore
```

To work on Odit, read [AGENTS.md](AGENTS.md). It explains the architecture, the decisions and the style, for people as much as for agents.

---

## License

This project is licensed under the [MIT License](LICENSE).
