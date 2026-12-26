# General installation instruction on Linux Mint

1. `sudo apt install podman`
2. `./build.sh` # Builds the image with all three agents
3. Start an agent and log in from inside the container:
   - Claude: `./claude.sh`, then follow the login prompts
   - Codex and Antigravity: see the login steps in [README.md](README.md#configuration)

`run.sh` creates the agents' config files and folders in your home directory if they are missing.
