# mc-docker-test-env

Run a real Minecraft client in Docker (Xvfb + [HeadlessMC](https://github.com/headlesshq/headlessmc)), drive it over [mcpfabric](https://github.com/denfry/mcpfabric), run commands, and grab a screenshot. Opens no window on Windows. GPU through WSL (`/dev/dxg`, D3D12). Works with any loader and version HeadlessMC supports (fabric, neoforge, forge, ...).

## Requirements
Windows + Docker Desktop (WSL2, NVIDIA GPU), Git Bash. Run `export MSYS_NO_PATHCONV=1` first.

## Setup (once)
```bash
docker build -t hmc-pilot .                                 # Java 21: Minecraft 1.20.5+
docker build --build-arg JAVA=17 -t hmc-pilot:j17 .         # 1.18 - 1.20.4
docker build --build-arg JAVA=8  -t hmc-pilot:j8  .         # up to 1.16
```
Then, once per volume, in a container with `-v hmc-data:/root` and the GPU flags from `up.sh`:
```bash
headlessmc config set hmc.files.game /root/game
headlessmc config set hmc.files.game-for-each-version false
headlessmc config set hmc.jline.enabled false
headlessmc account login            # docker exec -it; token is stored in volume hmc-data
headlessmc launch --dry-run <loader> <mc-version>   # once per loader+version
```

## Per test
```bash
sh up.sh <name> <seed>              # IMG=hmc-pilot:j17 for older versions
docker exec <name> python3 -I /tmp/run.py <loader> <mc-version> 2G "recipe give @a some:recipe"
docker cp <name>:/tmp/world.png .
docker rm -fv <name>
docker rmi hmc-pilot                # when done; `docker desktop stop` if nothing else runs
```
A seed is a folder in `s/` (`mods/`, `config/`, `shaderpacks/`), copied over `s/base/` into a throwaway game dir. Tests share only the login volume.

## Notes
- Default caps `--cpus 6 --memory 4g`, `maxFps:30`: light test, two can run in parallel. Modpack or Sodium/Voxy/shaders: heavy, run alone, e.g. `CAPS="--cpus 8 --memory 6g" sh up.sh <name> render` and `-Xmx3G`. Never run two uncapped containers.
- `command.run` runs without a player: use `@a`, not `@s`.
- mcpfabric (one project, separate jars per loader) covers Fabric and NeoForge on Minecraft 1.21.1-1.21.11 and 26.1-26.3 only (no NeoForge jar for 1.21.2). There is no Forge build and nothing for older versions: there `run.py` cannot drive the UI, use `xdotool` (1600x900: Singleplayer 800,398; Create New World 564,851). Minecraft 26.x needs Java 25 (untested here).
- Voxy far LODs render patchy in Docker (undiagnosed): don't validate LODs here.
- Shaders: `config/iris.properties` with `shaderPack=<file>.zip`, `enableShaders=true`.
- Logs and screenshots may contain the account name: review before sharing.
- The Microsoft token lives only in `hmc-data`. Never copy or commit it. Delete with `docker volume rm hmc-data`.
