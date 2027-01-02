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
</p>

<p align="center">
  <img src="docs/images/main.webp" alt="The findings of a repository, with their score, their severity and the proof of the selected one" />
</p>

---

## Overview

Odit goes through your repositories one at a time, with the coding agent you already have on your Mac. Each audit looks at a part of the code that the last ones did not, and brings back five findings at most: performance, cost, reliability, errors and security. Every finding comes with its proof, its lines of code and a score.

Then you decide. Reject a finding and say why, and it does not come back. Or ask for a fix, read it, and let Odit open the pull request.

---

## Features

- **Automatic audits**: one repository at the pace you choose, with a limit per day. A queue decides what goes first, and a repository can be picked more often than the others.
- **Findings worth reading**: each one has a proof, a severity, and a score made of its impact, its reach, its confidence and the effort it takes.
- **Fixes you review**: the agent writes the change in a branch and a folder of its own. You read the diff, open it in your editor, change what you want, or throw it away.
- **Pull requests**: Odit commits, pushes and opens the pull request with the GitHub CLI, then closes the finding once it is merged.
- **Reviews**: when reviewers comment on the pull request, pick the comments worth fixing. The agent does them, and you read the result before it is pushed.
- **Your choice of model**: one for the audits, another for the fixes, and a different one for a repository or a single finding.
- **A menu bar item**: Odit keeps auditing with its window closed. Nothing runs while the Mac sleeps.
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
| [Antigravity](https://antigravity.google) | Yes | Yes |
| Codex, Gemini CLI, Cursor | Not yet | Not yet |

- The [GitHub CLI](https://cli.github.com), signed in, to open pull requests.

---

## Install

There is no release yet. Until the first one, [build Odit from the sources](#build).

Odit is not signed with an Apple developer certificate. macOS blocks the first launch of a downloaded copy: open **System Settings**, then **Privacy & Security**, and choose **Open Anyway**.

---

## Your code and your accounts

- **No server.** The code goes from GitHub to your Mac, then to the agent you chose. Odit has no account of its own and collects nothing.
- **An audit only reads.** The agent has no shell, cannot write, and cannot open a file outside of the repository. What a repository brings with it, such as hooks or settings, is not run.
- **Your GitHub token stays with Odit.** It is kept in the Keychain and never given to the agent. Odit itself only reads GitHub with it: everything it writes there goes through the GitHub CLI.
- **Nothing leaves by itself.** A fix stays on your Mac until you have read it. Your own clones are never touched: Odit works in `~/.odit`.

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
