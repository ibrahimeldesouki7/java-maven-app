#!/usr/bin/env groovy

library identifier: 'jenkins_shared_library@main', retriever:modernSCM(
    [$class: 'GitSCMSource',
    remote: 'https://gitlab.com/group14822410/jenkins_shared_library.git',
    credentialsId: 'GitLab-credentials'
    ]
)


pipeline    {
    agent any
    tools {
        maven 'maven-3.9'
    }
    environment {
        IMAGE_NAME = 'itotti10/demo-app:java-maven-7.0'
    }
    stages {
        stage('build app') {
                steps {
                    script {
                        echo 'building application jar ...'
                        buildJar()
                    }
                }
        }
        stage('build image') {
                steps {
                    script {
                        buildImage (env.IMAGE_NAME)
                        dockerLogin()
                        dockerPush (env.IMAGE_NAME)
                    }
                }
        }
        stage("deploy") {
            steps {
                script {
                    echo 'deploying Docker compose file to EC2 ...'
//                     echo "IMAGE=${IMAGE_NAME}" > .env
//                     echo "POSTGRES_PASSWORD=${env.POSTGRES_PASSWORD}" >> .env

                    def shellCmd = "bash ./server-cmds.sh ${IMAGE_NAME}"
                    def ec2Instance = "ec2-user@16.171.12.76"
                    sshagent(['ec2-server-key']) {
                        sh "scp -o StrictHostKeyChecking=no server-cmds.sh ${ec2Instance}:/home/ec2-user"
                        sh "scp -o StrictHostKeyChecking=no docker-compose.yaml ${ec2Instance}:/home/ec2-user"
                        sh "ssh -o StrictHostKeyChecking=no ${ec2Instance} ${shellCmd}"
                    }
                }
            }
        }
    }
}
