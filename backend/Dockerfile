# --- Etapa 1: Compilación (Multi-stage) ---
# Tags Debian/Ubuntu-based are more consistently available for arm64 + amd64.
FROM docker.io/library/maven:3.9.9-eclipse-temurin-17 AS build
WORKDIR /app

# Copiar el archivo de configuración de dependencias
COPY pom.xml .

# Descargar las dependencias en caché
RUN mvn dependency:go-offline -B

# Copiar el código fuente y compilar
COPY src ./src
RUN mvn clean package -DskipTests

# --- Etapa 2: Imagen de Ejecución Ligera y Segura ---
FROM docker.io/library/eclipse-temurin:17-jre-jammy
WORKDIR /app

# Crear un usuario del sistema sin privilegios para ejecutar la app
RUN addgroup --system spring && adduser --system --ingroup spring spring
USER spring:spring

# Copiar el archivo .jar generado en la etapa anterior
COPY --from=build --chown=spring:spring /app/target/login-0.0.1-SNAPSHOT.jar app.jar

# Exponer el puerto de la aplicación
EXPOSE 8080

# Comando de arranque
ENTRYPOINT ["java", "-jar", "app.jar"]
