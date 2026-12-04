# Multi-Stage Docker Build — Go Application

A simple Go web server containerized with a multi-stage Docker build and a distroless base image, reducing the image size from **1.22 GB to 17.7 MB**.

## Why multi-stage builds?

- In a single-stage build, the compiler, build tools, libraries, and source code all end up in the final image, which makes even a simple app very large.
- To *run* the app, we don't need any of that only the compiled binary (and a runtime, for languages that need one).
- A multi-stage build separates the two:
  - **Build stage:** installs dependencies and compiles the binary.
  - **Final stage:** copies only the binary into a minimal **distroless** image.
- All stages are built, but only the final stage is saved as the image everything else is discarded.

## Dockerfile

```dockerfile
# Stage 1: build the binary
FROM golang:1.22 AS build
WORKDIR /app
COPY go.mod ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -o /app/server .

# Stage 2: run only the binary
FROM gcr.io/distroless/static:nonroot
COPY --from=build /app/server /app/server
EXPOSE 8080
ENTRYPOINT ["/app/server"]
```

- `CGO_ENABLED=0` produces a static binary, so it runs on `distroless/static` with no extra libraries.
- `distroless/static:nonroot` has no shell or package manager and runs as a non-root user → smaller attack surface.

## Results
<img width="884" height="101" alt="image" src="https://github.com/user-attachments/assets/85692fc6-71ee-409f-9771-498de0fcbdfb" />

A single-stage build would be at least 1.2 GB. The multi-stage image is about **70× smaller (~98% reduction)**.

## How to run

```bash
git clone <repo-url>
cd docker-multi-stage

docker build -t go-builder .
docker run -d -p 8000:8080 --name go-multi-build go-builder

curl http://localhost:8000
# Hello from a multi-stage build!
```
If you running on the EC2 :
  - add an inbound rule for port `8000` in the instance's security group, then open `http://<EC2-public-IP>:8000`.

## Useful commands

```bash
docker build --target build -t go-build-stage .   # build only up to a specific stage (for debugging)
docker images                                     # compare image sizes
docker ps -a                                      # list running and stopped containers
docker logs go-multi-build                        # view container logs
```

