# ghcr.io/cirruslabs/flutter is no longer updated (last tag 3.44.0), so Flutter is cloned directly.
FROM --platform=$BUILDPLATFORM debian:bookworm-slim AS build
ARG FLUTTER_VERSION=3.50.1
ENV TZ=Etc/UTC
ENV PATH="/opt/flutter/bin:/opt/flutter/bin/cache/dart-sdk/bin:${PATH}"
RUN apt-get update \
 && apt-get install -y --no-install-recommends git curl unzip xz-utils ca-certificates \
 && rm -rf /var/lib/apt/lists/*
RUN git config --global --add safe.directory /opt/flutter \
 && git clone --depth 1 --branch ${FLUTTER_VERSION} https://github.com/flutter/flutter.git /opt/flutter \
 && flutter config --no-analytics --no-cli-animations \
 && dart --disable-analytics \
 && flutter precache --web
WORKDIR /src
#new ---
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get
#---

COPY . .
#new ---
RUN rm -rf .dart_tool build
RUN flutter pub get
#---

RUN flutter build web --no-web-resources-cdn

FROM nginx:alpine AS final
COPY --from=build /src/build/web /usr/share/nginx/html
COPY nginx/security-headers.conf /etc/nginx/conf.d/security-headers.conf

COPY initialize_environment_variables.sh /initialize_environment_variables.sh
RUN apk add --no-cache dos2unix \
 && dos2unix /initialize_environment_variables.sh \
 && chmod +x /initialize_environment_variables.sh
ENTRYPOINT ["/initialize_environment_variables.sh"]
