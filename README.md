# ascii-art-web-dockerize

A small web page that turns your text into ASCII art, now packed into a **Docker container**. This project focuses on containerizing the existing ascii-art-web app: you don't need Go on your computer, only Docker, and the app runs the same way on every machine.

## Authors
- Zineb Nadak (zinebnadak)
- Joanne Magno (joanmagno)

## Images
![The site running in a Docker container](images/pic1.png)


## How it works
ascii-art-web-dockerize is the Go HTTP server from our previous project, ascii-art-web-stylize version, running inside Docker. You type a text, pick a banner (`standard`, `shadow` or `thinkertoy`), and the server sends back the page with your text drawn in ASCII art.

```
Dockerfile ──build──▶ Image ──run──▶ Container (Go server)
                                          ▲
                        Browser ── localhost:8080
```



## Usage: how to run and test
You need **Docker** installed and running. You don't need Go.

```bash
git clone https://github.com/zinebnadak/ascii-art-dockerize.git
cd ascii-art-dockerize
./docker.sh build
./docker.sh run
```

Then open [http://localhost:8080](http://localhost:8080). If port 8080 is busy, use another one: `PORT=8081 ./docker.sh run`.

### docker.sh commands

| Command | What it does | Docker commands behind it |
|---------|--------------|---------------------------|
| `./docker.sh build` | Builds the image `ascii-art-web-dockerize` | `docker build -t ascii-art-web-dockerize .` |
| `./docker.sh run` | Starts the container `ascii-art-web` | `docker rm -f ascii-art-web` then `docker run -d --name ascii-art-web -p 8080:8080 ascii-art-web-dockerize` |
| `./docker.sh stop` | Stops the container | `docker stop ascii-art-web` |
| `./docker.sh clean` | Garbage collection (see below) | `docker container prune` + `docker image prune`, filtered by label |

### Check the image and container

```bash
docker images ascii-art-web-dockerize     # the image
docker ps                                 # the running container
docker exec ascii-art-web ls /app         # files inside the container
docker logs ascii-art-web                 # what the server printed
```

### Metadata

```bash
docker image inspect ascii-art-web-dockerize --format '{{json .Config.Labels}}'
docker container inspect ascii-art-web --format '{{json .Config.Labels}}'
```

Both show the same 4 labels: `title`, `description`, `authors`, `version`.

### Garbage collection

```bash
./docker.sh stop
docker ps -a        # the stopped container is still there: unused object
./docker.sh clean   # removes it, plus old untagged (<none>) images
docker ps -a        # gone
```

`clean` only removes objects with this project's label (`org.opencontainers.image.title=ascii-art-web-dockerize`), so other projects' images and containers are never touched. That's why it doesn't use `docker system prune`.

To remove everything of this project: `./docker.sh stop && ./docker.sh clean && docker rmi ascii-art-web-dockerize`.

## Testing the error pages
Start the container first (`./docker.sh run`).

| Code | How to trigger |
|------|----------------|
| 404 | Open http://localhost:8080/nope |
| 405 | Open http://localhost:8080/ascii-art |
| 400 | Type `é` in the textarea and click Generate |
| 404 (banner) | `docker exec -u root ascii-art-web mv banners/shadow.txt /tmp/`, generate with shadow, then `docker exec -u root ascii-art-web mv /tmp/shadow.txt banners/` |
| 500 | `docker exec -u root ascii-art-web chmod 000 banners/shadow.txt`, generate with shadow, then `docker exec -u root ascii-art-web chmod 644 banners/shadow.txt` |

`-u root` is needed because the app runs as `appuser`, who isn't allowed to change the files in `/app`.

## Routes

| Method | Route        | What it does                                  |
|--------|--------------|-----------------------------------------------|
| GET    | `/`          | Shows the main page                           |
| POST   | `/ascii-art` | Receives `text` and `banner`, shows the art   |

Built at [grit:lab](https://gritlab.ax/) Åland (01-edu peer-learning program).
