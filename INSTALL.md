# General installation instruction on Linux Mint

1. `sudo apt install podman catatonit`
   - `podman` builds and runs the container.
   - `catatonit` is the small init process that `run.sh` starts in the container (`--init`). It
     cleans up finished child processes, which could otherwise pile up in long sessions. It is
     often installed together with `podman`, but the container won't start without it.
2. `./build.sh` # Builds the image with all three agents
   - To choose which packages are installed, see [README.md](README.md#choosing-packages) first.
3. Add aliases to `~/.bashrc` (or `~/.zshrc` if you use zsh), so you can start the agents from
   any project folder. Replace `/path/to/claude-box` with the folder this file is in:
   ```bash
   alias claude='/path/to/claude-box/claude.sh'
   alias codex='/path/to/claude-box/codex.sh'
   alias antigravity='/path/to/claude-box/antigravity.sh'
   ```
   Then open a new terminal. If an agent is also installed directly on your machine, its alias
   takes priority over it.
4. Go to your project folder, start an agent with `claude`, `codex` or `antigravity`, and
   follow its login instructions. You only need to log in once per agent.
   - For Codex, choose **Sign in with Device Code**. The first option, **Sign in with ChatGPT**,
     doesn't work here, because your browser can't reach Codex inside the container. You may
     need to enable device code login in your ChatGPT security settings first.
   - Other ways to log in are in [README.md](README.md#configuration).

`run.sh` creates the agents' config files and folders in your home directory if they are missing.
