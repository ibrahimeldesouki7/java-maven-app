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
        IMAGE_NAME = 'itotti10/demo-app:java-maven-2.0'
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
                    echo 'deploying Docker image to EC2 ...'
                    def dockerCmd = "docker run -p 8080:8080 -d ${IMAGE_NAME}"
                    sshagent(['ec2-server-key']) {
                        sh "ssh -o StrictHostKeyChecking=no ec2-user@13.48.44.49 ${dockerCmd}"
                    }
                }
            }
        }
    }
}
