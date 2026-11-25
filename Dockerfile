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
WORKDIR /app

# The server opens these folders by relative path
COPY --from=builder /ascii-art-web ./ascii-art-web
COPY banners ./banners
COPY templates ./templates
COPY static ./static

# Documents the port the server listens on (main.go uses :8080).
EXPOSE 8080

CMD ["./ascii-art-web"]
