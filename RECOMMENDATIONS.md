# Improvement Recommendations

None of these are required.

## Worth doing

### Refuse other private folders
`run.sh` refuses to start in the home folder or above it, but not in private folders inside
it, such as `~/.ssh`, `~/.gnupg` or `~/.config`. The same check could cover those.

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
- ✓ `build.sh` and `run.sh` stop on errors, and `build.sh` reports failed builds
- ✓ `run.sh` checks that the image exists
- ✓ `run.sh` starts the chosen agent, or a shell or command with `--shell`
- ✓ Only the chosen agent's login and settings are attached
- ✓ `run.sh` refuses to start in the home folder or above it
- ✓ The container user matches the host user
- ✓ An init process cleans up finished child processes (`--init`, needs `catatonit` on the host)
- ✓ The agent can't gain extra privileges, and the number of processes is limited
- ✓ `.dockerignore` and a description label
