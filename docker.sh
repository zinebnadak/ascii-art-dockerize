#!/bin/sh
# Build, run, stop and clean up the ascii-art-web-dockerize image and container.
# Usage: ./docker.sh build | run | stop | clean
# Use another host port if 8080 is busy: PORT=8081 ./docker.sh run

IMAGE="ascii-art-web-dockerize"
CONTAINER="ascii-art-web"
PORT="${PORT:-8080}"
# Same label as in the Dockerfile: lets "clean" touch only this project's objects.
LABEL="org.opencontainers.image.title=ascii-art-web-dockerize"

case "$1" in
build)
    docker build -t "$IMAGE" .
    ;;
run)
    # A container name can only be used once, so remove an old one first.
    docker rm -f "$CONTAINER" 2>/dev/null
    docker run -d --name "$CONTAINER" -p "$PORT:8080" "$IMAGE"
    echo "Open http://localhost:$PORT"
    ;;
stop)
    docker stop "$CONTAINER"
    ;;
clean)
    # Garbage collection: remove stopped containers and old untagged images,
    # but only ours (filtered by label), never other projects' objects.
    docker container prune -f --filter "label=$LABEL"
    docker image prune -f --filter "label=$LABEL"
    ;;
*)
    echo "Usage: ./docker.sh build | run | stop | clean"
    exit 1
    ;;
esac
