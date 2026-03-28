#!/bin/bash
# Generate Dart gRPC stubs from proto files.
# Requires: protoc, protoc-gen-dart (dart pub global activate protoc_plugin)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLIENT_DIR="$(dirname "$SCRIPT_DIR")"
PROTO_SRC="$(dirname "$CLIENT_DIR")/server/pkg/proto"
PROTO_OUT="$CLIENT_DIR/lib/data/remote/proto/generated"

echo "Proto source: $PROTO_SRC"
echo "Dart output:  $PROTO_OUT"

# Ensure output dir exists
mkdir -p "$PROTO_OUT"

# Check protoc-gen-dart is available
if ! command -v protoc-gen-dart &> /dev/null; then
  echo "protoc-gen-dart not found. Installing..."
  dart pub global activate protoc_plugin
fi

# Generate Dart code for each proto file
for proto in "$PROTO_SRC"/*.proto; do
  echo "Generating: $(basename "$proto")"
  protoc \
    --proto_path="$PROTO_SRC" \
    --dart_out="grpc:$PROTO_OUT" \
    "$proto"
done

echo "Dart gRPC stub generation complete."
echo "Generated files:"
ls -la "$PROTO_OUT"
