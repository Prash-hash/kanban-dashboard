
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
    }
}
