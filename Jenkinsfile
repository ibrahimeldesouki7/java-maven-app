#!/usr/bin/env groovy

library identifier: 'jenkins-shared-library@master', retriever:modernSCM(
    [$class: 'GitSCMSource',
    remote: 'https://gitlab.com/group14822410/jenkins-shared-library.git',
    credentialsId: 'gitlab_credentials'
    ]
)

pipeline    {
    agent any
    tools {
        maven 'Maven'
    }
    environment {
        IMAGE_NAME = 'itotti10/demo-app:1.0.0-SNAPSHOT'
    }
    stages {
        stage("build jar") {
                steps {
                    script {
                        echo 'building the Application Jar ...'
                        buildJar()
                    }
                }
        }

        stage("build and push image") {
                steps {
                    script {
                        echo 'building Docker image ...'
                        buildImage(env.IMAGE_NAME)
                        dockerLogin()
                        dockerPush(env.IMAGE_NAME)
                    }
                }
        }

        stage("deploy") {
                steps {
                    script {
                        echo 'deploying the Docker images to EC2 ...'
                        def dockerCmd = "docker run -p 8080:8080 -d ${IMAGE_NAME} "
                        sshagent(['ec2-server-key']) {
                            sh "ssh -o StrictHostKeyChecking=no ec2-user@13.60.80.176 ${dockerCmd}"
                        }
                    }
                }
        }    
    }
}
