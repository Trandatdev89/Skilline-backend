# ---- Stage 1: build file jar bằng Maven ----
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn -B -q dependency:go-offline
COPY src ./src
RUN mvn -B -q -DskipTests package

# ---- Stage 2: image chạy, chỉ chứa JRE + file jar ----
FROM eclipse-temurin:21-jre
# ffmpeg/ffprobe dùng để lấy thời lượng, cắt thumbnail và chuyển video sang HLS
RUN apt-get update \
    && apt-get install -y --no-install-recommends ffmpeg \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY --from=build /app/target/*.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]