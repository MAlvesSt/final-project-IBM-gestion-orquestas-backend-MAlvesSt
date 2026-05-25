# Stage 1: Build (Se queda exactamente igual)
FROM maven:3.8.4-openjdk-17 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn dependency:go-offline
COPY src ./src
RUN mvn clean package -DskipTests  

# Stage 2: Run (Modificado para OpenShift)
FROM openjdk:17.0.2-jdk-slim
WORKDIR /app

# Copia el .jar generado desde la etapa de build
COPY --from=build /app/target/*.jar app.jar

# --- MODIFICACIÓN DE SEGURIDAD PARA OPENSHIFT ---
# Creamos un usuario sin privilegios y le damos permisos sobre el directorio de trabajo
RUN useradd -u 1001 -r -g 0 -d /app -s /sbin/nologin appuser && \
    chown -R 1001:0 /app

# Cambiamos al usuario no-root
USER 1001

EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]