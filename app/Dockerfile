FROM gradle:8.10.2-jdk17 AS build
WORKDIR /workspace

COPY gradlew ./
COPY gradle ./gradle
COPY build.gradle settings.gradle ./
COPY src ./src

RUN chmod +x gradlew && ./gradlew bootJar --no-daemon

FROM eclipse-temurin:17-jdk-alpine AS jre
RUN jlink \
  --module-path "$JAVA_HOME/jmods" \
  --add-modules java.base,java.compiler,java.datatransfer,java.desktop,java.instrument,java.logging,java.management,java.naming,java.net.http,java.prefs,java.rmi,java.scripting,java.security.jgss,java.security.sasl,java.sql,java.sql.rowset,java.transaction.xa,java.xml,jdk.crypto.ec,jdk.unsupported,jdk.zipfs \
  --strip-debug \
  --no-man-pages \
  --no-header-files \
  --compress=2 \
  --output /opt/jre

FROM alpine:3.24
WORKDIR /app

ARG APP_VERSION=dev

RUN apk add --no-cache ca-certificates libstdc++ tzdata \
  && addgroup -S spring \
  && adduser -S spring -G spring

ENV JAVA_HOME=/opt/java
ENV PATH="${JAVA_HOME}/bin:${PATH}"

COPY --from=jre /opt/jre /opt/java

COPY --from=build --chown=spring:spring /workspace/build/libs/shoplite.jar /app/shoplite.jar

ENV APP_VERSION=${APP_VERSION}

USER spring
EXPOSE 8080

HEALTHCHECK --interval=10s --timeout=3s --start-period=20s --retries=5 \
  CMD wget -qO- "http://127.0.0.1:${SERVER_PORT:-8080}/actuator/health" >/dev/null 2>&1 || exit 1

ENTRYPOINT ["java", "-jar", "/app/shoplite.jar"]
