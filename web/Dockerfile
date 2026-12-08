# syntax=docker/dockerfile:1
#
# DooMQ (https://github.com/cloudamqp/doom), unmodified: Chocolate Doom in
# WebAssembly with Freedoom, multiplayer over MQTT through the broker service.
# This mirrors DooMQ's own Dockerfile, but clones DooMQ at a pinned commit
# instead of building from a checkout, and listens on Railway's $PORT.

# Bump to take a newer DooMQ, after testing it locally
ARG DOOMQ_REF=a269346791c53efad3a058982fdb366da441ea75

# Doom compiled to WebAssembly and the Freedoom IWAD (DooMQ's bin/build.sh)
FROM emscripten/emsdk:7.0.0 AS build
ARG DOOMQ_REF
RUN git clone --quiet https://github.com/cloudamqp/doom /src \
 && git -C /src checkout --quiet "$DOOMQ_REF"
WORKDIR /src
RUN bin/build.sh

FROM nginx:1-alpine
# The official image renders templates/*.template into conf.d with envsubst
RUN rm /etc/nginx/conf.d/default.conf
COPY nginx.conf.template /etc/nginx/templates/default.conf.template
# Rewrites js/config.js from $BROKER_URL when the container starts
COPY --from=build --chmod=755 /src/docker/broker-url.sh /docker-entrypoint.d/40-broker-url.sh
COPY --from=build /src/web/ /usr/share/nginx/html/
# Served by gzip_static, the WAD is 28 MB
RUN gzip -k9 /usr/share/nginx/html/freedoom1.wad
ENV PORT=8080
EXPOSE 8080
