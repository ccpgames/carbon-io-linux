# Build this module for Linux
# Usage: just build | just build release | just clean | just rebuild

flavor := "debug"
preset := "x64-linux-" + flavor
build_dir := ".cmake-build-" + preset

# Build (configure if needed)
build flavor=flavor:
    #!/usr/bin/env bash
    set -euo pipefail
    preset="x64-linux-{{flavor}}"
    build_dir=".cmake-build-${preset}"
    if [ ! -d "${build_dir}" ]; then
        cmake --preset "${preset}"
    fi
    cmake --build "${build_dir}"

# Configure only
configure flavor=flavor:
    cmake --preset "x64-linux-{{flavor}}"

# Clean
clean flavor=flavor:
    rm -rf ".cmake-build-x64-linux-{{flavor}}"

# Clean + build
rebuild flavor=flavor:
    just flavor={{flavor}} clean
    just flavor={{flavor}} build
