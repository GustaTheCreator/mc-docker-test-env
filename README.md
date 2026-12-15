# mc-docker-test-env

Run a real Minecraft client in Docker (Xvfb + [HeadlessMC](https://github.com/headlesshq/headlessmc)), drive it over [mcpfabric](https://github.com/denfry/mcpfabric), run commands, and grab a screenshot. Opens no window on Windows. Works with any loader and version HeadlessMC can launch (fabric, neoforge, forge, ...); the automated world creation needs mcpfabric (see Coverage).

Tested: Fabric and NeoForge on Minecraft 1.21.1, and a Fabric dedicated server. Forge 1.21.1 works with the [ai-mine](https://github.com/GustaTheCreator/ai-mine) jar (world created and command run through the bridge).

## Requirements
Docker Desktop and Git Bash. Rendering: Windows + WSL2 + NVIDIA GPU by default (D3D12 passthrough). On any other host use `GPU=none` (software rendering, slow). Run `export MSYS_NO_PATHCONV=1` first in Git Bash.

## Setup (once per loader + version)
```bash
sh setup.sh <loader> <mc-version>          # builds image mc-test, downloads the game, no login
LOGIN=1 sh setup.sh <loader> <mc-version>  # first time only: Microsoft login, token kept in volume hmc-data
JAVA=17 sh setup.sh forge 1.20.1           # older Minecraft: JAVA=17 (1.18-1.20.4) or 8 (up to 1.16); image mc-test:j17
```
Minecraft 26.x needs Java 25 (`JAVA=25`, not tested).

## Per test
```bash
sh get-mcpfabric.sh <fabric|neoforge> <mc-version> <seed>   # mcpfabric (+ Fabric API on Fabric) into s/<seed>/mods/
# copy the mod(s) under test into s/<seed>/mods/
sh up.sh <name> <seed>                                       # IMG=mc-test:j17, GPU=none, CAPS="--cpus 8 --memory 6g"
docker exec <name> python3 -I /tmp/run.py <loader> <mc-version> 2G "recipe give @a some:recipe"
docker cp <name>:/tmp/world.png ./world.png
docker rm -fv <name>
docker rmi mc-test                                           # when done; then `docker desktop stop` if nothing else runs
```
A seed is a folder in `s/` (`mods/`, `config/`, `shaderpacks/`), copied over `s/base/` into a throwaway game dir. Tests share only the login volume. `run.py` starts the game, creates a world over mcpfabric, runs your commands, waits 45 s, takes `/tmp/world.png` and prints peak memory.

### Dedicated server + client (Fabric)
```bash
docker exec <name> python3 -I /tmp/server.py <mc-version> 2G "<log line to wait for>" 180
```
Starts a flat offline server in `/srv` (mods from the seed) and the client, waits for the line in either log, saves `/tmp/server-world.png`, prints matching lines. Your test mod must connect the client itself (e.g. `ConnectScreen.connect` on the title screen).

## Coverage
- mcpfabric covers Fabric and NeoForge on 1.21.1-1.21.11 and 26.1-26.3 (no NeoForge jar for 1.21.2). For Forge 1.21.1 use the [ai-mine](https://github.com/GustaTheCreator/ai-mine) fork; nothing exists for other Forge versions or for versions before 1.21.1: there the game launches but `run.py` cannot drive the UI; use `xdotool` (1600x900: Singleplayer 800,398; Create New World 564,851). See the open issues.
- `run.py` clicks widgets by their 1.21.1 text (`Game Mode: Survival`, `Create New World`); other versions may differ.

## Notes
- Default caps `--cpus 6 --memory 4g`, `maxFps:30`: light test, two can run in parallel. Modpack or Sodium/Voxy/shaders: heavy, run alone, e.g. `CAPS="--cpus 8 --memory 6g" sh up.sh <name> render` and `-Xmx3G`. Never run two uncapped containers.
- `command.run` runs without a player: use `@a`, not `@s`.
- Voxy far LODs render patchy in Docker (undiagnosed): don't validate LODs here.
- Shaders: `config/iris.properties` with `shaderPack=<file>.zip`, `enableShaders=true`.
- Logs and screenshots may contain the account name: review before sharing.
- The Microsoft token lives only in `hmc-data`. Never copy or commit it. Delete with `docker volume rm hmc-data`.

## License
MIT
