# Improvement Recommendations

None of these are required.

## Before sharing with others

### Make the Claude model and effort level optional
The `Dockerfile` sets `ANTHROPIC_MODEL` and `CLAUDE_CODE_EFFORT_LEVEL`. Others may want
different values, or their plan may not include that model.

### Support ARM machines
`tools.sh` always downloads the `amd64` version of Hugo. On ARM the build would probably
succeed but leave a Hugo that doesn't run. Choose the download by architecture: Hugo has a
`linux-arm64` version with its own checksum. The installers of all three agents support ARM.

### Support macOS
The same scripts and `Dockerfile` should work on a Mac with small changes. Podman runs
containers in a small Linux VM there (`podman machine`), and shares `/Users` with it by
default. This is based on Podman's documentation and issues as of December 2026, and hasn't
been tested on a Mac.

**Test first: writing to mounted folders.** Podman 6 uses the `libkrun` VM backend on Macs,
which has had a [bug](https://github.com/containers/podman/issues/28316) that makes mounted
folders read-only for users other than root. `run.sh` runs the agent as such a user. Later
updates may have fixed it. With the VM running, try this in a project folder on the Mac:

```bash
podman run --rm --userns keep-id:uid=1001,gid=1001 --user 1001:1001 \
  -v "$PWD:$PWD" -w "$PWD" docker.io/debian:13.8-slim \
  sh -c 'touch testfile && ls -ln testfile && rm testfile'
```

If it fails, try again with a VM created with `podman machine init --provider applehv`. The VM
must be rootless, which is the default, for `keep-id` to work.

**Required changes:**

- Start the host scripts with `#!/usr/bin/env bash`. Macs have no `/usr/bin/bash`.
- Choose the Hugo download by architecture, as described above, for Apple Silicon.

**Also useful:**

- Make `run.sh` refuse `~/Library`, which holds keychains and browser data.
- Make the folder checks in `run.sh` ignore upper and lower case, as Mac disks usually do.
  Otherwise `cd /users/you/.ssh` might get past them.
- Make `run.sh` report when the VM isn't running. Now it would say that the image is missing.
- Add Mac steps to the README: install Podman, then create and start the VM. Give it about
  8 GB of memory, because the default is about 2 GB. `catatonit` shouldn't need a separate
  install.

**Differences to mention in the README:**

- Podman 6 doesn't support Intel Macs. They need Podman 5.8.
- Claude normally keeps its login in the Mac's Keychain, which the container can't read. It
  needs a separate login, stored in plain text in `~/.claude`.
- Compiled programs, Python virtual environments and native Node modules can't be shared
  between the Mac and the container. Xcode and Swift app builds don't work in it.
- Projects with many small files are slower than on Linux.
- Projects outside `/Users`, such as on external drives, need an extra VM mount.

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

- ✓ Fixed Debian version, and Hugo verified against a checksum
- ✓ Debian packages are listed in `packages.txt`, or in your own `packages.local.txt`
- ✓ Other tools are installed by `tools.sh`, or by your own `tools.local.sh`
- ✓ `build.sh` and `run.sh` stop on errors, and `build.sh` reports failed builds
- ✓ `run.sh` checks that the image exists
- ✓ `run.sh` starts the chosen agent, or a shell or command with `--shell`
- ✓ Only the chosen agent's login and settings are attached
- ✓ `run.sh` refuses to start in the home folder, above it, or in hidden folders in it
- ✓ The container user matches the host user
- ✓ An init process cleans up finished child processes (`--init`, needs `catatonit` on the host)
- ✓ The agent can't gain extra privileges, and the number of processes is limited
- ✓ `.dockerignore` and a description label
