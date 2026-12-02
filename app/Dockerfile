FROM gradle:8.10.2-jdk17 AS build
WORKDIR /workspace

COPY gradlew ./
COPY gradle ./gradle
COPY build.gradle settings.gradle ./
COPY src ./src

RUN chmod +x gradlew && ./gradlew bootJar --no-daemon

FROM eclipse-temurin:17-jre-alpine
WORKDIR /app

ARG APP_VERSION=dev

RUN addgroup -S spring && adduser -S spring -G spring

COPY --from=build --chown=spring:spring /workspace/build/libs/shoplite.jar /app/shoplite.jar

ENV APP_VERSION=${APP_VERSION}

USER spring
EXPOSE 8080

HEALTHCHECK --interval=10s --timeout=3s --start-period=20s --retries=5 \
  CMD wget -qO- "http://127.0.0.1:${SERVER_PORT:-8080}/actuator/health" >/dev/null 2>&1 || exit 1

ENTRYPOINT ["java", "-jar", "/app/shoplite.jar"]
