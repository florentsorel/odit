## Install

Open the disk image and drag Odit to Applications. Odit needs macOS 26 or later.

Odit is not signed with an Apple developer certificate, so macOS blocks its first launch. Open System Settings, then Privacy & Security, and choose Open Anyway. Or remove the quarantine flag in Terminal:

```bash
xattr -dr com.apple.quarantine /Applications/Odit.app
```

A copy you build yourself from the sources is not blocked.
