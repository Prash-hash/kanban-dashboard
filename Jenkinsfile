
pipeline {
    agent any

    environment {
        IMAGE_NAME = 'prashanthiramamoorthy/kanban-app'
    }

    stages {

        stage('Checkout') {
            steps {
                git branch: 'main',
                    url: 'https://github.com/Prash-hash/kanban-dashboard.git'
            }
        }

        stage('Build Docker Image') {
            steps {
                sh '''
                    docker build \
                      -t $IMAGE_NAME:build-$BUILD_NUMBER \
                      -t $IMAGE_NAME:latest .
                '''
            }
        }

        stage('Test Docker Image') {
            steps {
                sh '''
                    docker image inspect $IMAGE_NAME:build-$BUILD_NUMBER
                '''
            }
        }

        stage('Push to Docker Hub') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'dockerhub-credentials',
                    usernameVariable: 'DOCKER_USER',
                    passwordVariable: 'DOCKER_TOKEN'
                )]) {
                    sh '''
                        set -e

                        echo "$DOCKER_TOKEN" | docker login \
                          -u "$DOCKER_USER" --password-stdin

                        docker push $IMAGE_NAME:build-$BUILD_NUMBER
                        docker push $IMAGE_NAME:latest

                        docker logout
                    '''
                }
            }
        }

        stage('Deploy to EC2') {
            steps {
                sh '''
                    OLD_IMAGE_ID=""
                    OLD_PORT=""

                    echo "Checking previous deployment..."

                    # Preserve the previous working container
                    if docker inspect kanban-container >/dev/null 2>&1; then

                        OLD_IMAGE_ID=$(docker inspect \
                          --format='{{.Image}}' kanban-container)

                        OLD_PORT=$(docker inspect \
                          --format='{{range $p, $conf := .Config.ExposedPorts}}{{$p}}{{end}}' \
                          kanban-container | cut -d/ -f1)

                        docker tag "$OLD_IMAGE_ID" \
                          "$IMAGE_NAME:rollback-$BUILD_NUMBER"

                        echo "Previous image saved: $OLD_IMAGE_ID"
                        echo "Previous application port: $OLD_PORT"

                        docker stop kanban-container
                        docker rm kanban-container
                    fi

                    echo "Starting new application..."

                    # Start the new version
                    if ! docker run -d \
                        --name kanban-container \
                        --restart unless-stopped \
                        --memory=256m \
                        --cpus=0.5 \
                        -p 80:8080 \
                        "$IMAGE_NAME:build-$BUILD_NUMBER"; then

                        echo "New container could not start."
                    else

                        # Wait for the Docker health check
                        for i in $(seq 1 12); do

                            STATUS=$(docker inspect \
                              --format='{{.State.Health.Status}}' \
                              kanban-container 2>/dev/null || echo "missing")

                            echo "Container health: $STATUS"

                            if [ "$STATUS" = "healthy" ]; then
                                echo "Deployment successful!"
                                exit 0
                            fi

                            if [ "$STATUS" = "unhealthy" ] || \
                               [ "$STATUS" = "missing" ]; then
                                break
                            fi

                            sleep 5
                        done
                    fi

                    echo "New deployment failed. Starting rollback..."

                    docker logs kanban-container || true
                    docker stop kanban-container || true
                    docker rm kanban-container || true

                    # Restore previous application if available
                    if [ -n "$OLD_IMAGE_ID" ] && [ -n "$OLD_PORT" ]; then

                        docker run -d \
                          --name kanban-container \
                          --restart unless-stopped \
                          -p 80:$OLD_PORT \
                          "$OLD_IMAGE_ID"

                        echo "Previous application restored."

                    else
                        echo "No previous application available for rollback."
                    fi

                    exit 1
                '''
            }
        }
    }
}
