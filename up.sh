#!/bin/sh
# usage: [IMG=hmc-pilot:j17] [CAPS="--cpus 8 --memory 6g"] up.sh <name> <seed>  -- fresh container, shared login volume, private throwaway game dir
export MSYS_NO_PATHCONV=1
H=$(dirname "$0")
docker run -d --name "$1" ${CAPS---cpus 6 --memory 4g} --gpus all --device /dev/dxg -v /usr/lib/wsl:/usr/lib/wsl:ro \
  -e LD_LIBRARY_PATH=/usr/lib/wsl/lib -e GALLIUM_DRIVER=d3d12 -e MESA_D3D12_DEFAULT_ADAPTER_NAME=NVIDIA \
  -v hmc-data:/root -v /root/game ${IMG-hmc-pilot} >/dev/null
docker cp "$H/s/base/." "$1:/root/game/"
docker cp "$H/s/$2/." "$1:/root/game/"
docker cp "$H/run.py" "$1:/tmp/run.py"
