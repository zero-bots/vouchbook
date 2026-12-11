#!/bin/bash
# Run gno tools in WSL (gno does not support Windows paths). Usage: wsl -d Ubuntu -- bash wsl-gno.sh <cmd...>
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
T=/root/zb-tools; [ -d "$HOME" ] && T=$HOME/zb-tools
export PATH=$T/go/bin:$T/bin:/usr/local/bin:/usr/bin:/bin GOBIN=$T/bin GOTOOLCHAIN=local
if [ ! -x $T/bin/gno ]; then
  mkdir -p $T && cd $T
  [ -d go ] || { curl -sSfL -o go.tgz https://go.dev/dl/go1.25.9.linux-amd64.tar.gz && echo "00859d7bd6defe8bf84d9db9e57b9a4467b2887c18cd93ae7460e713db774bc1  go.tgz" | sha256sum -c && tar xzf go.tgz && rm go.tgz; }
  [ -d gno ] || git clone -q --depth 1 https://github.com/gnolang/gno.git
  cd gno && go install ./gnovm/cmd/gno ./gno.land/cmd/gnokey && (cd contribs/gnodev && go install .)
fi
cd "$HERE"
"$@"
