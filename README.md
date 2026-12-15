# mc-docker-test-env

Minecraft client in Docker (Xvfb + [HeadlessMC](https://github.com/headlesshq/headlessmc)), driven by mcpfabric. Opens no window on Windows. GPU via WSL (`/dev/dxg`, D3D12).

## Setup (once)
```bash
export MSYS_NO_PATHCONV=1            # Git Bash on Windows
docker build -t hmc-pilot .
# Any loader/version HeadlessMC supports (fabric, neoforge, forge, ...). Java 21 in the image: MC <1.20.5 needs a different JRE.
# in a container with -v hmc-data:/root and the GPU flags from up.sh:
headlessmc launch --dry-run <loader> <mc-version>   # once per loader+version, e.g. neoforge 1.21.1
headlessmc config set hmc.files.game /root/game
headlessmc config set hmc.files.game-for-each-version false
headlessmc config set hmc.jline.enabled false
headlessmc account login                       # docker exec -it; token lives in volume hmc-data
```

## Per test
```bash
sh up.sh <name> <seed>               # seed = folder in s/ (mods/, config/, shaderpacks/)
docker exec <name> python3 -I /tmp/run.py <loader> <mc-version> 2G "recipe give @a some:recipe"
docker cp <name>:/tmp/world.png .
docker rm -fv <name>
docker rmi hmc-pilot                 # when done; then `docker desktop stop` if nothing else runs
```

## Notes
- Default caps: `--cpus 6 --memory 4g`, `maxFps:30` = light test (two in parallel OK). Modpack or Sodium/Voxy/shaders = heavy, run alone: `CAPS="--cpus 8 --memory 6g" sh up.sh <name> render`, `run.py <loader> <mc-version> 3G`.
- Never run two uncapped containers.
- `command.run` runs without a player: use `@a`, not `@s`.
- NeoForge needs its own mcpfabric build (`neoforge-v1.1.0`). Forge has no mcpfabric: drive with `xdotool` (1600x900: Singleplayer 800,398; Create New World 564,851).
- Voxy far LODs render patchy in Docker (undiagnosed): don't validate LODs here.
- Shaders: `config/iris.properties` with `shaderPack=<file>.zip`, `enableShaders=true`.
- Logs may contain the account name: review before publishing.
- The Microsoft token is never in this repo. Do not commit `hmc-data`.
