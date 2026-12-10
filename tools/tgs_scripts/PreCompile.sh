#!/bin/bash

./InstallDeps.sh

set -e
set -x

#load dep exports
#need to switch to game dir for Dockerfile weirdness
original_dir=$PWD
cd "$1"
. dependencies.sh
cd "$original_dir"


# Fetch the pinned release from its source even if the existing checkout has a different origin.
if [ ! -d "rust-g" ]; then
	git init rust-g
fi
cd rust-g
git fetch "$RUST_G_REPO" "refs/tags/$RUST_G_VERSION"
git checkout --detach FETCH_HEAD
~/.cargo/bin/rustup target add i686-unknown-linux-gnu

echo "Deploying rust-g..."
env PKG_CONFIG_ALLOW_CROSS=1 ~/.cargo/bin/cargo build --ignore-rust-version --release --target=i686-unknown-linux-gnu
mv target/i686-unknown-linux-gnu/release/librust_g.so "$1/librust_g.so"
cd ..

# compile tgui
echo "Compiling tgui..."
cd "$1"
env TG_BOOTSTRAP_CACHE="$original_dir" TG_BOOTSTRAP_NODE_LINUX=1 CBT_BUILD_MODE="TGS" tools/bootstrap/javascript.sh tools/build/build.ts
