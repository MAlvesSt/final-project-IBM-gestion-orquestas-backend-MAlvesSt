# DOCKERFILE MULTISTAGE - Backend 

# Stage 1: Build -----------------------------
FROM maven:3.8.4-openjdk-17 AS build
WORKDIR /app
COPY pom.xml .
# Optimización: descarga dependencias antes
RUN mvn dependency:go-offline
COPY src ./src
# Genera el .jar
RUN mvn clean package -DskipTests  


# Stage 2: Run -----------------------------
FROM openjdk:17.0.2-jdk-slim
WORKDIR /app
# Copia el .jar generado desde la etapa de build
COPY --from=build /app/target/*.jar app.jar
# Expone el puerto que usará la aplicación
EXPOSE 8080
# Comando para ejecutar la aplicación
ENTRYPOINT ["java", "-jar", "app.jar"]
