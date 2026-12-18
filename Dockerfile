FROM maven:3.8.5-openjdk-17
RUN mkdir job4j_tracker
WORKDIR job4j_tracker
COPY . .
RUN mvn clean package -Dmaven.test.skip=true
CMD ["java", "-jar", "target/tracker.jar"]

# Этап 1 — сборка jar
FROM maven:3.8.5-openjdk-17 AS maven
WORKDIR /app
COPY . /app
RUN mvn clean package -Dmaven.test.skip=true

# Этап 2 — запуск jar на JRE (не JDK)
FROM eclipse-temurin:17-jre
WORKDIR /app
COPY --from=maven /app/target/tracker.jar app.jar
CMD ["sh", "-c", "java -Ddb.url=$JDBC_URL -Ddb.username=$JDBC_USERNAME -Ddb.password=$JDBC_PASSWORD -jar app.jar"]