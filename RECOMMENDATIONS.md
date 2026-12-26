# Improvement Recommendations

None of these are required. They haven't been tested with this setup yet.

## Worth doing

### Run an init process
`run.sh` starts the agent directly, so the agent is the container's main process (PID 1).
That process is expected to clean up finished child processes, and agents start many of
them. If it doesn't, they pile up as "zombies" during long sessions.

Podman can add a small init process that handles this. Add one option to `podman run` in
`run.sh`:

```bash
--init
```

This needs `catatonit` on the host (`sudo apt install catatonit` if Podman reports it
missing). To see whether zombies are a problem, run this in a long-running container:

```bash
ps -eo stat,comm | grep '^Z'
```

### Restrict the container further
The agent already runs as a normal user without any active privileges. These `podman run`
options also stop it from gaining any, and limit runaway processes:

```bash
--cap-drop=all
--security-opt=no-new-privileges
--pids-limit=2048
```

Codex runs commands in its own sandbox inside the container, so check that it still works:

```bash
./run.sh --codex --shell codex sandbox -- /bin/echo ok
```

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
- ✓ `.dockerignore` and a description label
