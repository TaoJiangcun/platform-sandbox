FROM mirror.gcr.io/library/eclipse-temurin:21-jre

WORKDIR /app
COPY target/platform-sandbox-0.0.1-SNAPSHOT.jar /app/platform-sandbox.jar

ENV SERVER_ADDRESS=0.0.0.0
USER 10001:10001
EXPOSE 8080

ENTRYPOINT ["java", "-jar", "/app/platform-sandbox.jar"]
