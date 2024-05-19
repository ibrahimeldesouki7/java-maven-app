#!/usr/bin/env groovy

library identifier: 'jenkins-shared-library@master', retriever:modernSCM(
    [$class: 'GitSCMSource',
    remote: 'https://gitlab.com/group14822410/jenkins-shared-library.git',
    credentialsId: 'gitlab-credentials'
    ]
)

pipeline {
    agent any
    tools {
        maven 'Maven'
    }
    environment {
        IMAGE_NAME = 'itotti10/demo-app:java-maven-2.0'
    }
    stages {
        stage('build app') {
            steps {
                script {
                    echo "Building the Application ..."
                    buildJar()
                }
            }
        }

        stage("build image") {
            steps {
                script {
                    echo "building the Docker image ..."
                    //buildImage(env.IMAGE_NAME)
                    //dockerLogin()
                    //dockerPush(env.IMAGE_NAME)
                }
            }
        }

        stage("deploy") {
                steps {
                    script {
                        echo 'deploying the Docker images to EC2 ...'
                        def shellCmd = "bash ./server-cmds.sh ${IMAGE_NAME}"
                        sshagent(['ec2-server-key']) {
                            sh "scp -o StrictHostKeyChecking=no server-cmds.sh ec2-user@13.60.85.163:/home/ec2-user"
                            sh "scp -o StrictHostKeyChecking=no docker-compose.yaml ec2-user@13.60.85.163:/home/ec2-user"
                            sh "ssh -o StrictHostKeyChecking=no ec2-user@13.60.85.163 ${shellCmd}"
                        }
                    }
                }
        }    
    }
}