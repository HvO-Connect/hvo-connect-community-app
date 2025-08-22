FROM ghcr.io/cirruslabs/flutter:3.24.5 AS build
ENV TZ=Etc/UTC
WORKDIR /src
COPY . .
RUN flutter build web

FROM nginx:alpine AS final
COPY --from=build /src/build/web /usr/share/nginx/html

COPY initialize_environment_variables.sh /initialize_environment_variables.sh
RUN apk add --no-cache dos2unix \
 && dos2unix /initialize_environment_variables.sh \
 && chmod +x /initialize_environment_variables.sh
ENTRYPOINT ["/initialize_environment_variables.sh"]
