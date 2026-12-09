# Changelog

All notable changes to **LmR** ("Launch my Repo") are documented here, newest first.

## [1.3.2] — 2026-12-08

- **Fixed:** a second main window could appear if the Dock icon (or another way to bring the window forward) was triggered more than once in quick succession before the first window finished opening.
- **Fixed:** a repo's git status badge could stay gray for the rest of the session if its probe never started or got orphaned (e.g. a burst of probes at launch) — stalled checks are now detected and retried automatically.

## [1.3.1] — 2026-07-02

- **Safer auto-update.** Updates are now verified against LmR's own developer signature *before* anything is installed (previously any validly-signed bundle was accepted, and the download's quarantine flag was cleared before the check even ran). If verification fails, LmR asks before installing rather than trusting the download silently. The in-place swap during install is also now reversible — a failed update rolls back to the existing app instead of risking leaving none.
- **Fixed:** the browser button and remote-based search now pick the `origin` remote reliably. A repo whose `.git/config` listed another remote (e.g. `upstream`) first, or used `pushurl`, could show the wrong URL.
- **Fixed:** the browser button now also appears for SSH remotes written in the short `host:owner/repo` form (without a leading `git@`).
- **Hardening:** clone/add-remote no longer treat a pasted value beginning with `-` as a git option, and git commands run against discovered repos can no longer be hijacked into running commands via a malicious repo's `.git/config`.
- **Watched folders no longer nest.** Adding a folder that's already inside a watched folder is now a no-op, and adding one that *contains* watched folders absorbs them — so a repo can't be discovered under two roots at once (which could make its name/position jump around).
- **Fixed:** a repo's favorite and color tag are now cleared when you move it to the Trash or remove its watched folder, instead of lingering indefinitely.

## [1.3.0] — 2026-06-30

- **Create a new local repo.** The dialog used for cloning (⌘N / toolbar "New Repository…") now has a Clone / Create New switch — pick a destination folder and a name to `git init` a brand-new repo without leaving LmR. Repos with no commits yet show "No commits yet…" instead of git status, on both cards and rows.
- **Add a remote after the fact.** Repos with no remote yet (like one just created locally) get an "Add Remote…" option in the repo detail sheet's Remotes section — once added, the browser button and remote-based search pick it up immediately, no refresh needed.
- **Fixed:** git status could briefly show stale data after hitting Refresh or finishing a clone. A status probe still running when the cache was cleared could land after, and overwrite, a fresher probe for the same repo.
- **Fixed:** a rare hang when checking git status or cloning a repo whose `git` process wrote enough to stderr to fill the OS pipe buffer (e.g. `git clone --progress` on a large repo) — stdout and stderr are now drained concurrently instead of one after the other.

## [1.2.0] — 2026-06-28

- **Drag a folder onto the window to add it.** Drop one or more folders anywhere on the main window, onto the empty-state placeholder, or onto the Dock icon, to add each as a watched root and scan it immediately, without opening Settings.
- **Clone a repo from a URL.** Paste a remote URL, pick an existing watched folder or "Choose another folder…" (which also lets you create a new one), and clone — the destination directory is derived from the URL's path (e.g. `org/module/part/repo`), while the clone itself still uses the original URL so SSH/scp remotes work as expected. A newly chosen folder is added as a watched root automatically. Available from a toolbar button and the File menu ("Clone Repository…", `⌘N`).
- **Repo detail panel.** An info button on each card (and "Show Details…" in the context menu on cards and rows) opens a sheet with the repo's status, recent commits, branches, remotes, and a rendered README.

## [1.1.0] — 2026-06-28

- **Open in browser button.** Repos with a web remote now show a browser button — the default browser's icon, right after Finder — on every card and list row, opening the repo's origin on the web (clicking the repo title still works too). It appears and disappears automatically as a repo gains or loses an upstream remote. In the command palette the same action is available via `⌘B` and in each repo's "Open in…" submenu.

## [1.0.0] — 2026-06-25

LmR ("Launch my Repo") is a native macOS dashboard for your local git repositories.

- **Repo dashboard.** Point LmR at one or more folders; it scans them recursively for git repos and shows each as a card or compact list row, switchable from the toolbar.
- **Instant filter.** Just start typing in the main window to filter repos by name, path, remote URL, branch, or tag. A status bar shows the live count.
- **Open anywhere.** Open a repo in Finder or any configured app (IDEs, terminals) from clickable icons on each card/row, with a default open action.
- **Live git status.** Branch, clean/dirty state, ahead/behind counts, and the last commit's subject + date, probed in the background and refreshable from the toolbar.
- **Live folder watching.** New repos appear and deleted ones disappear automatically — no manual refresh needed.
- **Open remotes on the web.** Click a repo's title to open its origin in the browser, with ssh/scp remotes converted to `https://`.
- **Command palette.** A global hotkey opens a floating search panel over any app to filter and launch a repo.
- **Favorites, tags & colors.** Star repos to pin them, and group them with 7 color tags — renamable, reorderable, and filterable.
- **Dock or menu bar.** Run with a Dock icon or as a menu-bar-only accessory app.
- **Self-updating.** Checks GitHub for new releases and installs them in place.

[1.3.0]: https://github.com/VladGavrila/LmR/releases/tag/v1.3.0
[1.2.0]: https://github.com/VladGavrila/LmR/releases/tag/v1.2.0
[1.1.0]: https://github.com/VladGavrila/LmR/releases/tag/v1.1.0
[1.0.0]: https://github.com/VladGavrila/LmR/releases/tag/v1.0.0
