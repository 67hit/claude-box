# Improvement Recommendations

None of these are required.

## Before sharing with others

### Make Hugo optional
Hugo is a direct download, not a Debian package, so it can't be left out through
`packages.txt`. A build option could turn it off.

### Make the Claude model and effort level optional
The `Dockerfile` sets `ANTHROPIC_MODEL` and `CLAUDE_CODE_EFFORT_LEVEL`. Others may want
different values, or their plan may not include that model.

### Support ARM machines
The Hugo step always downloads the `amd64` version. To build natively on ARM, choose the
download by architecture. Hugo has a `linux-arm64` version with its own checksum, and the
Codex and Antigravity installers also support ARM.

### Check the Podman version
`run.sh` needs Podman 4.3 or newer for `--userns keep-id:uid=...`. Check the version at the
start and show a clear message if it's too old. Debian 11, Ubuntu 22.04 and Linux Mint 21
have older versions. Debian 12 has 4.3.1, just above the minimum.

### Support SELinux (Fedora)
SELinux is on by default in Fedora and would block the container from reading the project
folder and the agents' logins. When SELinux is active, add this option to `podman run`:

```bash
--security-opt=label=disable
```

This gives up SELinux's extra isolation, but the other restrictions stay. Adding `:z` to the
mounts would keep it, but changes the security labels on the real files, including `~/.claude`.
This hasn't been tested on Fedora.

## Only if needed

- **ARM compiler:** put it in a second image built on `ai-agent-box`, to keep the main one
  small. Debian's ARM C++ library takes about 2 GB. Most of that is debug data, but don't
  strip it with several processes at once: some files are hard links to each other and get
  corrupted.
- **Sass in Hugo sites:** `css.Sass` needs Dart Sass, which isn't in the image.
- **Fixed agent versions:** each full rebuild installs the latest agents. If an update causes
  problems, their installers may allow choosing a version. Codex's does, with `CODEX_RELEASE`.

## Not planned

- **Docker support:** `run.sh` relies on Podman's `--userns keep-id` so that files created in
  the container belong to you on the host. Docker has no direct equivalent.

## Already implemented ✓

- ✓ Fixed Debian version, and Hugo verified against a checksum in the `Dockerfile`
- ✓ Debian packages are listed in `packages.txt`, or in your own `packages.local.txt`
- ✓ `build.sh` and `run.sh` stop on errors, and `build.sh` reports failed builds
- ✓ `run.sh` checks that the image exists
- ✓ `run.sh` starts the chosen agent, or a shell or command with `--shell`
- ✓ Only the chosen agent's login and settings are attached
- ✓ `run.sh` refuses to start in the home folder, above it, or in hidden folders in it
- ✓ The container user matches the host user
- ✓ An init process cleans up finished child processes (`--init`, needs `catatonit` on the host)
- ✓ The agent can't gain extra privileges, and the number of processes is limited
- ✓ `.dockerignore` and a description label
