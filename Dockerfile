# Dockerfile (use Java 21 for build and runtime)
FROM eclipse-temurin:21-jdk-jammy AS build
WORKDIR /workspace

# copy sources and build using the wrapper or system maven
COPY . .

# ensure mvnw is executable (in case it exists)
RUN if [ -f "./mvnw" ]; then chmod +x ./mvnw; fi

# Build: prefer wrapper if present, otherwise use system mvn
RUN if [ -f mvnw ]; then ./mvnw -DskipTests package; \
    elif [ -f mvnw.cmd ]; then ./mvnw -DskipTests package; \
    elif [ -f pom.xml ]; then mvn -DskipTests package; \
    elif [ -f build.gradle ]; then gradle build; \
    else echo "No recognized build file found"; exit 1; fi

FROM eclipse-temurin:21-jre-jammy
WORKDIR /app

# copy the jar produced by Maven (adjust target path if different)
COPY --from=build /workspace/target/*.jar app.jar

EXPOSE 8080
VOLUME ["/app/data"]

# Run the Spring Boot fat jar
ENTRYPOINT ["java","-jar","/app/app.jar"]
