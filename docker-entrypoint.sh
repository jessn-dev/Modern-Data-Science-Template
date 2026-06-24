#!/bin/bash
set -e

if [ $# -eq 0 ]
  then
    jupyter lab --ip=0.0.0.0 --ServerApp.token='local-development' --allow-root --no-browser &> /dev/null &
    code-server --auth none --bind-addr 0.0.0.0:8443 --user-data-dir /data /code
  else
    exec "$@"
fi