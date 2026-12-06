# Static site: nginx serves index.html and the vendored Leaflet. There is no
# build step and no runtime config; everything dynamic happens in the browser,
# which queries King County's public GIS server directly.

# `just check` run in a container (same idea as the 911-map project), so
# neither a laptop nor the deploy host needs a Node toolchain, only Docker.
FROM node:22-alpine AS test
WORKDIR /src
RUN apk add --no-cache just
COPY . .
RUN just check-native

FROM nginxinc/nginx-unprivileged:alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY index.html /usr/share/nginx/html/index.html
COPY vendor/ /usr/share/nginx/html/vendor/
# The deploy host's CI hook builds from a checkout with no .git, so it passes
# the commit in (docker-compose.yml forwards GIT_COMMIT). Served at /version.txt.
# This base image runs as the unprivileged user 101, which can't write into the
# root-owned html directory, so we switch to root for this one step and back.
ARG GIT_COMMIT=
USER root
RUN echo "${GIT_COMMIT:-unknown}" > /usr/share/nginx/html/version.txt
USER 101
EXPOSE 8080
