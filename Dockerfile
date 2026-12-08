# ==========================================
# STAGE 1: BUILD SPRING BOOT APPLICATION
# ==========================================
FROM maven:3.9.9-eclipse-temurin-17 AS build

WORKDIR /app

# Copy Maven project configuration
COPY pom.xml .

# Download dependencies
RUN mvn dependency:go-offline

# Copy application source code
COPY src ./src

# Build executable Spring Boot JAR
RUN mvn clean package -DskipTests


# ==========================================
# STAGE 2: RUN SPRING BOOT APPLICATION
# ==========================================
FROM eclipse-temurin:17-jre

WORKDIR /app

# Copy generated JAR from build stage
COPY --from=build /app/target/*.jar app.jar

# Create uploads directory
RUN mkdir -p /opt/ims/uploads

# Backend production port
EXPOSE 8083

# Activate production configuration
ENV SPRING_PROFILES_ACTIVE=prod

# Start application
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
