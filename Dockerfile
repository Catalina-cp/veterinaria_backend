version: '3.8'

# CDY2203 - Seguridad y Calidad en el Desarrollo
# docker-compose para Jenkins, SonarQube y MySQL
# Uso: docker-compose up -d

services:

  # ─────────────────────────────────────────────
  # Base de Datos MySQL
  # ─────────────────────────────────────────────
  mysql:
    image: mysql:8.0
    container_name: veterinaria-mysql
    restart: unless-stopped
    environment:
      MYSQL_ROOT_PASSWORD: root123
      MYSQL_DATABASE: veterinaria_db
      MYSQL_USER: vet_user
      MYSQL_PASSWORD: vet_pass123
    ports:
      - "3306:3306"
    volumes:
      - mysql_data:/var/lib/mysql
      - ./init.sql:/docker-entrypoint-initdb.d/init.sql
    networks:
      - veterinaria-net
    healthcheck:
      test: ["CMD", "mysqladmin", "ping", "-h", "localhost", "-uroot", "-proot123"]
      interval: 10s
      timeout: 5s
      retries: 5

  # ─────────────────────────────────────────────
  # SonarQube (Análisis estático de código)
  # Acceso: http://localhost:9000
  # Usuario: admin / Password: admin
  # ─────────────────────────────────────────────
  sonarqube:
    image: sonarqube:10.5-community
    container_name: veterinaria-sonarqube
    restart: unless-stopped
    depends_on:
      - mysql
    environment:
      SONAR_JDBC_URL: jdbc:mysql://mysql:3306/sonarqube_db?useSSL=false&allowPublicKeyRetrieval=true
      SONAR_JDBC_USERNAME: root
      SONAR_JDBC_PASSWORD: root123
    ports:
      - "9000:9000"
    volumes:
      - sonarqube_data:/opt/sonarqube/data
      - sonarqube_extensions:/opt/sonarqube/extensions
      - sonarqube_logs:/opt/sonarqube/logs
    networks:
      - veterinaria-net
    ulimits:
      nofile:
        soft: 65536
        hard: 65536

  # ─────────────────────────────────────────────
  # Jenkins (Servidor CI/CD)
  # Acceso: http://localhost:8081
  # Contraseña inicial: docker exec veterinaria-jenkins
  #   cat /var/jenkins_home/secrets/initialAdminPassword
  # ─────────────────────────────────────────────
  jenkins:
    image: jenkins/jenkins:lts
    container_name: veterinaria-jenkins
    restart: unless-stopped
    user: root
    ports:
      - "8081:8080"
      - "50000:50000"
    volumes:
      - jenkins_home:/var/jenkins_home
      - /var/run/docker.sock:/var/run/docker.sock
    environment:
      - JAVA_OPTS=-Djenkins.install.runSetupWizard=false
    networks:
      - veterinaria-net

# ─────────────────────────────────────────────
# Volúmenes persistentes
# ─────────────────────────────────────────────
volumes:
  mysql_data:
    driver: local
  sonarqube_data:
    driver: local
  sonarqube_extensions:
    driver: local
  sonarqube_logs:
    driver: local
  jenkins_home:
    driver: local

# ─────────────────────────────────────────────
# Red compartida entre contenedores
# ─────────────────────────────────────────────
networks:
  veterinaria-net:
    driver: bridge
