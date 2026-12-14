FROM maven:3.8.5-openjdk-17
RUN mkdir job4j_tracker
WORKDIR job4j_tracker
COPY . .
RUN mvn clean package -Dmaven.test.skip=true
CMD ["java", "-jar", "target/tracker.jar"]