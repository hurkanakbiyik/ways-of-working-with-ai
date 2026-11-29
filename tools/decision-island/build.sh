#!/bin/zsh
# Builds the Decision Island popup.
#   ./build.sh             build bin/decision-island
#   ./build.sh demo        build, then show a sample question
#   ./build.sh demo-multi  build, then show a sample with two questions
#   ./build.sh demo-perm   build, then show a sample permission
#   ./build.sh demo-ping   build, then show a sample finished ping
set -e
DIR="${0:A:h}"
mkdir -p "$DIR/bin"
swiftc -O -swift-version 5 -target arm64-apple-macos14.0 \
  -framework AppKit -framework SwiftUI \
  "$DIR"/src/*.swift -o "$DIR/bin/decision-island"
echo "built $DIR/bin/decision-island"

case "$1" in
  demo)      "$DIR/bin/decision-island" < "$DIR/samples/question.json"; echo ;;
  demo-multi) "$DIR/bin/decision-island" < "$DIR/samples/multi.json"; echo ;;
  demo-perm) "$DIR/bin/decision-island" < "$DIR/samples/permission.json"; echo ;;
  demo-ping) "$DIR/bin/decision-island" < "$DIR/samples/ping.json"; echo ;;
esac
