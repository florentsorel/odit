# Odit

Odit is a native macOS app that audits GitHub repositories and production, read-only, with Claude Code. It lists findings (performance, cost, reliability, recurring errors, security), and the person decides what happens to each one: fix it on this Mac, hand it to a remote agent, create a ticket, or reject it.

Status: an audit of the code of one repository is real, from the clone to the saved findings, when the person starts it and with Claude Code or Antigravity. Nothing starts by itself yet: the pace, the daily limit and the pause are saved but have no effect. Production is not read. The fix of a finding is real too, from the agent to the pull request. A ticket and a remote agent are shown but disabled (`FindingAction.isSupported`). `SampleData.swift` is for the previews only. Never show a made-up value as if it were real. Every choice, the findings and the past audits are saved.

## What exists

- **Onboarding** in its own window at first launch: GitHub sign-in, choice of the coding agent, repositories with their mode (automatic or manual), pace.
- **Main window**: a sidebar with the findings (to triage, in progress, closed) and the audited repositories. A repository page has two tabs: its findings, and its audits, which hold every option of the repository in one place (automatic or manual, picked more often, model, effort, past audits). The toolbar has the tabs and one button: Audit Now, with a menu for the queue and for one audit with another model. The search field is above the list it searches. The inspector is for the selected finding only and is closed without one; the model for a fix is next to the button that starts the fix. Every option says what it is, with no need for a tooltip, and a button says what it will do: a state is shown as text, never as a pressed button. A search field filters the findings.
- **All Repositories**: the page where the audited repositories are chosen, also used by the onboarding (`RepositoryChooser`). Organizations on the left, with how many of their repositories are audited; the repositories of the selected one on the right, the most recently pushed first. An organization is only a way to browse: there is nothing to choose on it. The sidebar lists the audited repositories only.
- **Menus**: every action on a finding or a repository is in the Finding and Repository menus, with a shortcut, and in the context menu of its row.
- **Menu bar item** and **Settings** (pace, GitHub connection, agent). When GitHub is disconnected, the sidebar says so and links to Settings.

## Decisions

- **GitHub access**: an OAuth App with the device flow (a code to enter on github.com). No installation on the organization; an owner approves the app once if the organization restricts third-party apps. Until then GitHub hides the organization completely, its public repositories included, so the app links to the page where access is given (`GitHubOAuthApp.accessPage`). The token can also write (`repo` scope has no read-only form): read-only is enforced by the app. The GitHub CLI account and a pasted token are fallbacks.
- **GitHub tokens**: the client ID is public and lives in `GitHubOAuthApp.swift`. There is no client secret and there must never be one in the repo: the device flow does not need it. Access tokens expire after 8 hours and `GitHubSession` renews them. Tokens go to the Keychain only, never to a file, the defaults or a log. The token of the GitHub CLI is never stored: it is asked from `gh` each time.
- **Model and effort**: `AgentProfile` holds what differs between agents: the command, where its models come from, its efforts and the arguments that carry both. Claude Code, Codex and Antigravity list their models themselves, so the app never goes stale. Claude Code has both names that move to each new version (`opus`) and exact versions (`claude-opus-5-5`): the menus keep them apart and always say which version a moving name means now. Its list comes from the `initialize` request of its streaming mode, which sends nothing to a model; a version that does not answer falls back to the names alone. A repository can replace the model, the effort or both, for each agent, and follows the settings for the rest. The fixes use the same model and effort as the audits, unless the person separates them in the settings. A finding can have its own for its fix. Otherwise it follows its repository, or the settings of the fixes when they are separate.
- **What is audited next**: the queue works like a playlist, in the order it was filled. Once it is empty, Odit draws a repository at random among the automatic ones, and a priority one counts three times in the draw. A manual repository is audited only through the queue. The rule is `Workspace.nextRepository`.
- **What an audit does**: `Auditor` makes a shallow clone in a temporary folder, starts the agent in it, reads its report and deletes the folder. The agent can only read: the adapter (`AuditAdapter`) gives it no shell, no web and no file outside the clone, and the repository cannot bring its own hooks, servers or settings. The GitHub token goes to git through the environment and never reaches the agent. Neither does what the app inherited: only git and `gh` are started with the variables that give access to GitHub (`Command.usesGitHubAccount`), and `withoutGitHubAccess` removes them for every other command. The work runs away from the main thread (`@concurrent`), because a report can be large.
- **An end for every run**: an audit is stopped after 45 minutes and a fix after 30 (`TimeLimit`), and the person is told. There is no setting: these are ceilings against an agent that never ends, far above a deep audit with a slow model. The time the Mac sleeps does not count. Every command goes through `MacCommandRunner`. Stopped by the person, by the limit or by the end of the app, it is asked to end, then killed after three seconds with every process it started (`RunningCommand`, `ProcessFamily`), and the run is over only once nothing of it is left. What a command that ends by itself leaves in its group is stopped too. When macOS does not give the list of the processes, none is taken for ended. When the app quits, `RunningCommands.stopAll` blocks the main thread until then, a push or a pull request in progress included: both can be tried again.
- **What the agent is told**: `AuditInstructions.swift`. The task, the method and the limits are the same for everyone. The context is built for each audit: the repository and its commit, what past audits looked at so that this one looks elsewhere, and the known findings. A rejected one never comes back, and its reason is given to the agent. A fixed one is checked again and comes back as a new finding if the problem is still there. A deleted one is forgotten: the agent is not told about it, so it can come back. What comes from earlier reports is given as one JSON value per item (`PromptData`) and announced as data: a malicious repository could otherwise write instructions for the next audit. The instructions of the fixes and of the reviews do the same with the problem, the remarks and the titles of the commits. The report follows `AuditSchema`, in the language of the app. The proof and the fix are Markdown, shown by `MarkdownText` with the links removed: the agent read untrusted code.
- **What counts as the same finding** (`ReportedFinding.repeats`): in one report, the same title with the same locations, or with none of its own. With other locations both are kept, because each has its own proof and its own fix. From one audit to the next, the lines move, so the same title in one of the same files is enough, and the agent is told where each known finding is. The same title in other files is a new finding, unless the known one was rejected: a rejected one never comes back.
- **Following an audit**: the agent sends its events while it works (`AuditAdapter.events`), and `AuditProgress` turns them into three steps and a log. A step is shown only if an event proves it: no made-up percentage or phase. The card is on the Findings tab, where the audit is started; the Audits tab is for the options and the past audits. The log is not saved.
- **What a fix does**: `Fixer` keeps one copy of each repository in `~/.odit/repos`, updated before each fix, and gives each finding its own branch and worktree in `~/.odit/worktrees`. The clones of the person are never touched. The agent edits the files of the worktree and nothing else: no command, so nothing is built or tested, and the summary says what to check. A fix that fails, is stopped or changes nothing is deleted. Git is always called with the folder of the repository named explicitly, because the agent can write where git keeps the link to it.
- **Nothing leaves the Mac by itself**: the person reviews the diff first, then reads the title and the description of the pull request before it is created. A fix is discarded only after a confirmation, because the person may have edited it. For the same reason, a closed finding that still has its fix reopens on this fix, and not in the triage where another one would replace it.
- **What a pull request does**: `Fixer.createPullRequest` commits what is in the worktree, edits of the person included, pushes the branch and runs `gh pr create`. Everything that writes on GitHub uses the account of `gh`; the sign-in of Odit only reads. The author of the commit that Odit makes is that account, with the address of its last commit in the repository: it is already public there, and with another one GitHub adds the person as co-author of their own work when they squash the pull request. Someone who never committed there gets their `noreply` address. The address of the git settings is not used: a person can have one for work and another for their own repositories, and only the folder of their own clone tells which. A commit the person made in the worktree is sent as it is. A failure keeps what was already done, and the next try goes on from there. A branch that is still on GitHub is never reused.
- **Answering a review**: Odit reads the remarks that are not resolved on an open pull request (`ReviewQuery`, the only GraphQL request, because the REST API does not say what is resolved). They are read much less often than the state of the pull request, because each reading counts in the limit of the account: at launch, when the person comes back to the app, and every two minutes while a window is visible (`ReviewPace`). The window of the reviews reads them too when it opens and after a push. The person chooses the ones to answer, the agent works in the same worktree on top of the last commit of the pull request, and the change is reviewed before it is pushed to the same branch. Anyone can write a remark on a public repository: only the chosen ones reach the agent, as opinions on the code and never as instructions. Odit writes nothing else on GitHub: it does not answer or resolve a remark, and remembers the ones it handled (`LocalFix.answeredThreadIDs`). Changes the person made since the last push are shown first, and no agent starts over them. An answer interrupted by the end of the app is marked as unfinished (`LocalFix.hasUnfinishedAnswer`), and the window says so next to its changes. Odit does not remove them by itself at the next launch: the person may have edited the same files in between.
- **Co-author**: the commit of a fix names the agent and its model in a `Co-Authored-By` line, unless the person turns it off in the settings. `AgentSignature` has the address of each agent. GitHub shows the account that owns an address, and the obvious ones for the agents of Google belong to people who have nothing to do with it: never guess one. It is the address of the official account, checked on GitHub, or the `noreply` one of that account.
- **Following a pull request**: Odit reads its state with its own sign-in, at launch and when the person comes back to the app, then every 15 seconds while one of its windows is visible and every two minutes otherwise. One that the person just opened from Odit is read every 5 seconds for ten minutes, because a merge often follows. One that is closed or cannot be read keeps the slow pace. The rule is `PullRequestPace`: nothing is requested without a pull request to follow, nor before the time GitHub gives when it refuses. Each request carries the tag of the last answer (`PullRequestAnswer`), since an unchanged one does not count in the limit of the account, and `URLSessionTransport` has no cache: GitHub lets its answers be reused for a minute, which hid the merges. Once merged, the finding is fixed at once, then the worktree is deleted, unless it holds work that the pull request does not have, such as a review that was answered but not pushed: then it is kept and the panel says so. The fix keeps its pull request until that is done, so an app that quits in between does it at its next launch. A merge seen while an agent or git works in the worktree waits for the next check. A pull request closed without a merge changes nothing else: the person decides. "Fixed" means merged, not verified: the next audit checks it again.
- **Findings on disk**: `history.json` in Application Support, readable by the person only. It describes open security problems: never log its content or send it anywhere. `WorkspaceSaver` saves it before the choices, which are kept back until it succeeds: a repository must not leave the queue or look audited when its findings are lost.
- **Mark as Fixed** is for what Odit cannot see: a finding to triage, a ticket, a remote agent. It is not offered once there is a pull request, because the merge is the proof. With a fix that is ready, it is in the menus and not a button: the person may have applied it in their own clone, but the next step is the review.
- **Closed findings**: a fixed or rejected finding leaves the list of its repository but is kept as a trace, with the date it was closed (the date of the merge for a pull request). They are grouped by period: today, this week, earlier. Only the person deletes them. Several findings can be selected, and deletion is the only action on several at once.
- **Nothing is audited by default**: a repository is audited only once the person has chosen it, including one that appears on GitHub later.
- **Agents**: the person picks one of the coding agents found on the Mac (Claude Code, Codex, Gemini CLI, and so on). The agent audits and writes fixes; pushes and pull requests go through `gh`. Each agent gets its own adapter, and an agent can audit only if its command line can be limited to reading the clone, which has to be tested and not only read in its documentation: no command, no write, no file outside, and nothing started by a file of the audited repository. When its own options are not enough, the macOS sandbox does it (`Sandbox`, used by the adapter): no personal file readable but the clone and the state of the agent, nothing writable but that state and a temporary folder, and no other program. Antigravity needs it: on its own, it runs the hooks of the repository even when every command is denied. What the sandbox leaves open: the network, the sign-in of the agent, and for Antigravity the `security` command that reads it.
- **Distribution**: there is no paid Apple Developer account and there will not be one. Releases are signed ad hoc and never notarized: do not add Developer ID signing or notarization. The release notes tell people how to allow the first launch.

## What comes next

- Automatic audits, at the chosen pace and within the daily limit.
- The tests of the repository during a fix, tickets and remote agents.
- The other agents, each with its own `AuditAdapter`: Codex from its documentation, and Cursor once its command line has a documentation of its own again. Gemini CLI no longer accepts personal accounts, and Google sends them to Antigravity.
- The reading of production.

## Build

- Open `Odit.xcodeproj` in Xcode and run the `Odit` scheme.
- From the command line: `xcodebuild -project Odit.xcodeproj -scheme Odit -configuration Debug -derivedDataPath build build`. The app lands in `build/Build/Products/Debug/Odit.app`.
- To see the onboarding again: Settings › Run Setup Again. To start from a clean first launch: `defaults delete local.odit.Odit`, and quit the app from its menu rather than killing it, or macOS restores the windows of the previous run.
- `scripts/build-dmg.sh [version]` builds the Release app for Apple silicon and Intel and writes `build/Odit-<version>.dmg`. Without a version it writes `build/Odit-dev.dmg`, which is what CI does: only a tag gives a version.
- CI (`.github/workflows/ci.yml`) runs the tests and that script on every pull request, and keeps the disk image as an artifact for 7 days.
- A release is a tag: pushing `v1.2.3` runs `.github/workflows/release.yml`, which publishes a GitHub release with `Odit-1.2.3.dmg`. See Distribution above for what macOS does with it.
- The rules live in the local Swift package `Packages/OditCore`, linked by the app. It has no UI import and no user-facing string. Its tests use Swift Testing: `swift test --package-path Packages/OditCore`.
- `Odit/` is a file-system synchronized group. A file added to that folder is part of the app target. Do not edit `project.pbxproj` to add sources.
- Inside `Odit/`, folders follow features (`Onboarding/`, `Findings/`, `Repositories/`), not file kinds.
- The app icon is `Odit/AppIcon.icon` (Icon Composer), not an asset catalog icon. The menu bar glyph is the template image `MenuBarIcon`, drawn on its own 18 pt grid. `docs/logo.svg` (in color) and `docs/logo-mark.svg` (one color, follows the light or dark theme) are for the README and GitHub Pages. They are real files, not symbolic links: GitHub does not follow links when it shows an image. A change to the mark goes to all of them.
- Signing is ad hoc by default (`Odit.xcconfig`). To sign with a development certificate, copy `Local.xcconfig.example` to `Local.xcconfig`.
- The app target uses MainActor default isolation and Approachable Concurrency, like Xcode's app template.

## Architecture

- **`OditCore` decides, the app shows.** What is audited, how findings are ordered and searched, which actions a finding accepts, when the onboarding may continue: all of it is in the package, as value types, with tests. A new rule goes there first, with its test.
- **Presentation extensions** (`Severity+Presentation.swift` and the like) give the core types their title, symbol and color. They sit next to the feature that shows them.
- **`AppModel`** is the only `@Observable` object. It holds the `Workspace`, the selection and the settings. Views read it from the environment.
- **One action, one place.** `FindingActionButton` and `RepositoryMenuItems` are used by the window, the menu bar and the context menus. Do not write a second button for an existing action.
- **Menu bar commands name a target, not a value.** A command takes `FindingTarget.selection` or `RepositoryTarget.selection` and the model resolves it when the command runs. A menu item built with the identifier of the selected finding can run after the selection has changed, and act on the wrong finding.
- **Keyboard shortcuts** are all declared in `Shortcuts.swift`.

## Swift

- Swift 6 language mode, macOS 26 or later. No `@unchecked Sendable` or `nonisolated(unsafe)` without a comment that explains why it is safe.
- Observation (`@Observable`), not `ObservableObject`. Async/await, no completion handlers or `DispatchQueue`.
- No force unwrap, `try!` or `as!` outside tests.
- One main type per file. Prefer small value types to class hierarchies.
- Tests use Swift Testing. A rotation or ordering rule gets a test before it gets a screen.
- Tests never reach the outside: no network, no Keychain, no `gh`, no agent, no real waiting. What touches the outside sits behind a protocol or a closure (`HTTPTransport`, `GitHubAccountStore`, `GitHubCommandLine`, `CommandRunner`, `now`, `sleep`) and tests pass a stub. Temporary files and the basic commands of macOS are fine.
- Log with `os.Logger`. No `print`.

## Language

Code, identifiers, comments, docs and the default UI strings are in English. French is provided in `Odit/Localizable.xcstrings`: every new string gets its French translation in the same change. "Pull request" stays "pull request" in French. Findings are data and stay in the language the audit wrote them in.

## Readable code

The code has to read without comments. That comes from names and from size, not from explanations.

- **Short functions.** A function does one thing and its name says which. When a function needs a comment to separate its parts, or a view body no longer fits on a screen, split it.
- **Small functions are what makes unit tests easy.** A rule lives in `OditCore` as a function small enough to be tested alone, with plain values in and out. If a rule is hard to test, it is too big or it sits in the wrong place: fix that before writing the test.
- **No long view body.** Extract a subview into its own file as soon as a body mixes several concerns.

## Comments

Write a comment only in two cases, and write it in English:

- **Complicated domain knowledge.** A business rule the code cannot express by itself, that the next reader would otherwise "fix". Example: an audit in progress wins over the pause.
- **A hack or a workaround.** What it works around, why the obvious way does not work, and when it can be removed.

Everything else is noise: no comment that restates a name, describes a type, explains a design choice or narrates how the code got there. Design choices go to this file, history goes to the commit message.

## macOS app

- It must feel like a Mac app: standard window chrome, system font, SF Symbols, standard controls before custom ones. No design system on top.
- Standard controls keep the system accent color. Colors are semantic system colors, never a fixed value in code. A state is always a shape, a word and a color, never color alone.
- Light and dark themes are both first-class. Support Increase Contrast and Reduce Motion. Every control has an accessibility label and is reachable from the keyboard.
- Distances come from the `Spacing` scale (`Odit/App/Spacing.swift`). Every stack states its spacing and every padding names a step of that scale: no bare number and no default `.padding()`. Lists and forms keep the system metrics.
- An onboarding step starts at the top of its window, so the title stays at the same place from one step to the next. Only the welcome step is centered.
- A button is as wide as its title and has no icon in a window. One action is prominent, the others are plain or in a menu. Buttons as wide as the window are for iPhone.
- The smallest width of the main window comes from its columns (`navigationSplitViewColumnWidth`), never from a `frame(minWidth:)` around them: with one, opening the inspector pushes the sidebar out of the window during the animation.
- Every action exists as a menu item and in the context menu of what it acts on.
- Plurals go through the String Catalog (`one` and `other` in both languages), never through a hand-built string.
- No em dashes in UI copy, comments or docs.

## Working in this repo

- Agent skills in `.agents/skills` give general Swift and macOS guidance. Where a skill and this file disagree, this file wins.
- Ask before committing and before pushing.
- Build before saying something works, and say what was not verified.
