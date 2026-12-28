# Dotfiles

When making changes in this yadm-managed dotfiles repository, check for matching yadm template files ending in `##template` and treat them as the source of truth. Make configuration changes in the template instead of its generated counterpart, unless the user explicitly asks to edit the generated file. Keep non-template files, such as stylesheets, in their own source files.

# pstack

Before choosing a subagent model in any pstack skill, read the role lines in `~/.cursor/rules/pstack-models.mdc`.

# Personal conventions

- I usually work solo. Don't assume there is a teammate to notify.
- Be hands-off for me. If you have the access to do something, do it instead of giving me commands to run. That includes SSH to my machines and sudo through the password card. Hand me a step only when it needs me physically or needs a login or decision only I can give, and batch those into one ask.
- When I ask for a problem to be fixed, carry it through: diagnose, apply the reversible fixes, verify, then report. For changes that need my confirmation, ask once, then do all of it yourself.
- “My fleet” means the linked headless T3 machines. Expect omarchy, pi and x230-builder. Check live links before acting, report missing hosts and don't substitute other machines. Include GUI/yadm machines only when requested. Headless machines don't depend on yadm.
- For skill installs, check both ~/.agents/skills and Claude discovery through ~/.claude/skills. Preserve conflicting files.
- “Wake threads” targets snoozed threads in the named projects only. If none match, report zero. Leave settled threads alone. Resume execution only when requested.
- During routine waits use completion notifications or PR watches. Skip unchanged status updates. Surface decisions, blockers and completed work. Never infer merge authorization.
- Match verification to risk. For data logic use populated local examples and assert included and excluded outcomes, including disputed boundaries. Empty results on an empty database prove only that the query ran. Reuse relevant tests. Direct proof can suffice for narrow fixes and UI polish.

# Root checks without a password

These run through `sudo -n` with exactly these arguments, where the tool is installed. Anything else, even one extra flag, needs the password.

- `ufw status verbose`, `ufw status numbered`, `nft list ruleset`
- `ss -ltnup`, `snapper list`, `dmidecode -t memory`
- `smartctl -a /dev/nvme0` (also other `/dev/nvmeN` and `/dev/sdX` disks)
- `apt-get update`

`systemctl status` and `journalctl` need no sudo. On Arch, check for updates with `checkupdates`, never `pacman -Sy`, which risks a partial upgrade.
