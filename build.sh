#!/bin/bash

# Build Ardour and extract the package to build directory

set -e
echo "Building Ardour Docker image..."
docker build -t ardour-build . --progress plain

echo "Extracting package to build directory..."
docker run --rm -v "$(pwd)/build:/output" ardour-build sh -c "cp /app/ardour/tools/linux_packaging/Ardour-*.run /output/"

echo "Build complete! Package available in build/ directory"
ls -la build/