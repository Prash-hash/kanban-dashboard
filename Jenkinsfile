
pipeline {
    agent any

    stages {
        stage('Checkout') {
            steps {
                git branch: 'main',
                    url: 'https://github.com/Prash-hash/kanban-dashboard.git'
            }
        }

        stage('Build Docker Image') {
            steps {
                sh 'docker build -t prashanthiramamoorthy/kanban-app:latest .'
            }
        }

        stage('Test Docker Image') {
            steps {
                sh 'docker image inspect prashanthiramamoorthy/kanban-app:latest'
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
                        echo "$DOCKER_TOKEN" | docker login -u "$DOCKER_USER" --password-stdin
                        docker push prashanthiramamoorthy/kanban-app:latest
                        docker logout
                    '''
                }
            }
        }

        stage('Deploy to EC2') {
            steps {
                sh '''
                    docker stop kanban-container || true
                    docker rm kanban-container || true

                    docker run -d \
                        --name kanban-container \
                        --restart unless-stopped \
                        -p 80:80 \
                        prashanthiramamoorthy/kanban-app:latest
                '''
            }
        }
    }
}
