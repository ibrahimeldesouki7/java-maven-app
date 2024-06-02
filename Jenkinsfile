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
    parameters {
        choice(name:'TAG', choices:['1.0.0-SNAPSHOT', '1.1.0-SNAPSHOT'], description: '')
    }
    environment {
        IMAGE = "itotti10/demo-app:${TAG}"
    }
    
    stages {
        stage ('increment version') {
            steps {
                script {
                   versionIncrement()
                }
            }
        }

        stage('build app') {
            steps {
                script {
                    echo "Building the Application ${params.TAG} ..."
                    buildJar()
                }
            }
        }

        stage("build image") {
            steps {
                script {
                    echo "building the Docker image ..."
                    dockerLogin()
                    // (we put dockerLogin() before buildImage() because we use "buildx" that will build & push the image)
                    buildImage(env.IMAGE_NAME)
                    // dockerPush(env.IMAGE_NAME)
                    echo "$env.IMAGE_NAME"
                }
            }
        }

        stage("deploy") {
            steps {
                script {
                    deployApp "$params.TAG"
                }
            }
        }

        stage("commit version update") {
            steps {
                script {
                    versionUpdate()
                }
            }
        }    
    }
}