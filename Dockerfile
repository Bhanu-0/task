FROM eclipse-temurin:21-jdk

COPY target/simple-task-manager.jar .

EXPOSE 8080

CMD ["java", "-jar", "simple-task-manager.jar"]