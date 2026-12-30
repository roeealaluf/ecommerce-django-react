pipeline {
    agent any

    environment {
        DOCKER_HUB_CREDENTIALS = credentials('DockerHub')
        GIT_REPO = 'https://github.com/roeealaluf/ecommerce-django-react.git'
        SLACK_CHANNEL = '#devops-project'
        SLACK_CREDENTIALS = "Slack-token"
        AWS_CREDENTIALS = credentials('AWS-CREDENTIALS')
        AWS_REGION = 'il-central-1' 
        INSTANCE_NAME = 'Jenkins2'
    }

    stages {
        stage('Checkout') {
            agent { label 'My-Ubuntu' }
            steps {
                git branch: 'main', url: GIT_REPO
            }
        }
        // Tests run before build/push/deploy. The original order
        // published the image first and tested afterwards.
        stage('Test') {
            agent { label 'My-Ubuntu' }
            steps {
                sh 'DJANGO_SECRET_KEY=ci-throwaway-not-a-real-secret DJANGO_ALLOWED_HOSTS=localhost,127.0.0.1,testserver python3 -m pytest'
            }
        }
        stage('Build') {
            agent { label 'My-Ubuntu' }
            steps {
                    script {
                        def containerName = "roee"
                        sh """
                        if [ \$(docker ps -a -q -f name=${containerName}) ]; then
                            docker stop ${containerName}
                            docker rm ${containerName}
                        fi
                        """
                        sh "docker build --no-cache -t roeealaluf/ecommerceproject:${env.BUILD_NUMBER} ."
                    }
                }
            }
        stage('Docker Push') {
            agent { label 'My-Ubuntu' }
            steps {
                script {
                    withDockerRegistry(credentialsId: 'DockerHub', url: 'https://index.docker.io/v1/') {
                        sh "docker push roeealaluf/ecommerceproject:${env.BUILD_NUMBER}"
                    }
                }
            }
        }

        stage('Run Docker Container') {
            agent { label 'My-Ubuntu' }
            steps {
                script {
                    sh "docker run -d --name roee -p 8000:8000 roeealaluf/ecommerceproject:${env.BUILD_NUMBER}"
        }
    }             
}
    }

    post {
        success {
            slackSend(channel: SLACK_CHANNEL, color: 'good', message: "Build ${env.BUILD_NUMBER} Success: ${env.BUILD_URL}")
            echo 'Deployment successful!'
        }
        failure {
            script {
                def msg = "Build failed at stage: ${currentBuild.currentResult}"
                slackSend(channel: SLACK_CHANNEL, color: 'danger', message: "Build ${env.BUILD_NUMBER} Failed: ${env.BUILD_URL}")
                }
            }
        }
    }
