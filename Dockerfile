###########################################################
# Stage 1: Build the application using Maven
###########################################################

# Use Maven image with JDK 17 for building the Java project
# This image comes preinstalled with Maven and JDK 17
FROM maven:3.8.3-openjdk-17 AS builder

# Set the working directory inside the container to /app
WORKDIR /app

# Copy the entire project source code (from host machine to container)
COPY . .

# Run Maven build inside the container
# - 'clean' removes old build files
# - 'install' compiles the code, runs tests, and packages the JAR file
# - '-DskipTests=true' skips running tests to make the build faster
RUN mvn clean install -DskipTests=true


###########################################################
# Stage 2: Run the packaged JAR file
###########################################################

# Use a lightweight JDK 17 Alpine Linux image for running the app
# (smaller and faster than full JDK images)
FROM openjdk:17-jdk-alpine

# Set the working directory inside the runtime container
WORKDIR /app

# Copy the generated JAR file from the builder stage into this runtime image
# - 'builder' is the alias of Stage 1
# - '/app/target/*.jar' copies the built JAR file
# - '/app/expenseapp.jar' renames it to a simpler name
COPY --from=builder /app/target/*.jar /app/expenseapp.jar

# Define the command to run when the container starts
# This runs the JAR file using Java
CMD ["java", "-jar", "expenseapp.jar"]
