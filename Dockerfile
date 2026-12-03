# BUILD
# A Go image, only used to compile the program. It is thrown away afterwards.
FROM golang:1.26-alpine AS builder

WORKDIR /src

# Copy only what the build needs: the module file and the Go source. Standard packages only.
COPY go.mod ./
COPY *.go ./
RUN go build -o /ascii-art-web .

# RUN
# A tiny Linux image: only what is needed to run the program.
FROM alpine:3.22

# Metadata (standard OCI label names). Containers made from this image inherit them.
LABEL org.opencontainers.image.title="ascii-art-web-dockerize" \
      org.opencontainers.image.description="Go web server that turns text into ASCII art" \
      org.opencontainers.image.authors="zinebnadak" \
      org.opencontainers.image.version="1.0.0"

WORKDIR /app

# The server opens these folders by relative path
COPY --from=builder /ascii-art-web ./ascii-art-web
COPY banners ./banners
COPY templates ./templates
COPY static ./static

# Documents the port the server listens on (main.go uses :8080).
EXPOSE 8080

# Good practice: don't run as root. If the app is ever hacked, the attacker
# is a normal user who can't change the files in /app.
RUN apk add --no-cache bash
RUN adduser -D appuser
USER appuser

CMD ["./ascii-art-web"]
