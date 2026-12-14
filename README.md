# Simple Task Manager

A small Spring Boot REST API for managing tasks. It uses an embedded H2 file database, so no separate database server is needed.

## Requirements

- JDK 21
- Maven 3.6.3 or newer
- Docker
- A running SonarQube server for static analysis

## 1. Build and test

Run from this project directory:

```bash
mvn clean package
```

This compiles the application, runs the tests, and creates:

```text
target/simple-task-manager.jar
```

To run the tests only:

```bash
mvn test
```

Do not use `-DskipTests` when you want the tests to run.

## 2. Run locally

```bash
java -jar target/simple-task-manager.jar
```

The API listens on `http://localhost:8080`.

## 3. Try the API

Create a task:

```bash
curl -X POST http://localhost:8080/api/tasks ^
  -H "Content-Type: application/json" ^
  -d "{\"title\":\"Learn Spring Boot\",\"completed\":false}"
```

List tasks:

```bash
curl http://localhost:8080/api/tasks
```

Get one task (replace 1 with an ID returned by the create request):

```bash
curl http://localhost:8080/api/tasks/1
```

Update a task:

```bash
curl -X PUT http://localhost:8080/api/tasks/1 ^
  -H "Content-Type: application/json" ^
  -d "{\"title\":\"Learn Spring Boot\",\"completed\":true}"
```

Delete a task:

```bash
curl -X DELETE http://localhost:8080/api/tasks/1
```

The H2 console is available locally at `http://localhost:8080/h2-console`.
JDBC URL: `jdbc:h2:file:./data/tasksdb`, username: `sa`, password: (blank).

## 4. SonarQube analysis

First, make sure the SonarQube server is configured in Jenkins under the name used by `withSonarQubeEnv`, or run Maven locally with your server URL and token.

Example local command:

```bash
mvn clean verify org.sonarsource.scanner.maven:sonar-maven-plugin:5.1.0.4751:sonar ^
  -Dsonar.projectKey=simple-task-manager ^
  -Dsonar.host.url=http://localhost:9000 ^
  -Dsonar.token=YOUR_SONAR_TOKEN
```

For scanner-side Quality Gate waiting (no Jenkins webhook required), add:

```text
-Dsonar.qualitygate.wait=true -Dsonar.qualitygate.timeout=300
```

Keep the token in Jenkins Credentials; do not commit it to Git.

## 5. Docker image

Build the JAR first:

```bash
mvn clean package
```

The JAR is `target/simple-task-manager.jar`. Write your own Dockerfile and copy this JAR into your image. The application listens on port 8080.

Example runtime command after you build your image:

```bash
docker run -d --name task-manager -p 8080:8080 -v task-data:/app/data YOUR_DOCKERHUB_USERNAME/simple-task-manager:1.0
```

The named Docker volume `task-data` persists the H2 database files at `/app/data` inside the container. Your Dockerfile should use `/app` as the working directory, or set the database URL to a path under the mounted directory.

## 6. Push to Docker Hub

Log in:

```bash
docker login
```

Tag the image (replace username):

```bash
docker tag simple-task-manager:1.0 YOUR_DOCKERHUB_USERNAME/simple-task-manager:1.0
```

Push:

```bash
docker push YOUR_DOCKERHUB_USERNAME/simple-task-manager:1.0
```

## Suggested CI/CD order

1. Git checkout
2. `mvn clean verify` (build + tests)
3. SonarQube analysis and Quality Gate check
4. Build Docker image using your Dockerfile
5. Docker Hub login using Jenkins credentials
6. Push image to Docker Hub

Only build and push the image after the Quality Gate passes.
