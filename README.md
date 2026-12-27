# Assignment Submission Portal

CSC418 DevOps Lab Final | Haroon Ijaz (FA23-BSE-002)

Submissions are stored in `$DATA_DIR/submissions.json`. The portal
reads `DATA_DIR` and `PORT` and listens on 0.0.0.0.

## Method 1: Dockerfile

```bash
docker build -t assignment-portal:local .
docker run -d --name portal -p 5000:5000 \
  -v portal-data:/data assignment-portal:local
docker run --rm assignment-portal:local npm test
docker rm -f portal
```

## Method 2: Docker Compose

```bash
docker compose up -d --build
docker compose run --rm test
docker compose down
```

`docker compose down` keeps the `portal-data` volume.
`docker compose down -v` deletes it, including all submissions.

Open http://localhost:5000.

## Jenkins

The `Jenkinsfile` builds the image, tests it with `docker run` and
with Compose, pushes it to Docker Hub (credential `dockerhub-creds`),
deploys with Compose and checks health. A GitHub webhook to
`<tunnel-url>/github-webhook/` starts each build.

Docker Hub: https://hub.docker.com/r/haroonijaz123/assignment-portal

