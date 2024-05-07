#!/usr/bin/env groovy

pipeline    {
    agent any
    tools {
        maven 'Maven'
    }
    stages {
        stage("increment version") {
            steps {
                script {
                    echo "incrementing the app version ..."
                    sh 'mvn build-helper:parse-version versions:set \
                        -DnewVersion=\\\${parsedVersion.majorVersion}.\\\${parsedVersion.minorVersion}.\\\${parsedVersion.nextIncrementedVersion} versions:commit'

                    def matcher = readFile('pom.xml') =~ '<version> (.+) </version>'
                    def version = matcher [0] [1]
                    env.IMAGE_NAME = "$version-$BUILD_NUMBER"
                }
            }
        }

        stage('build app') {
            steps {
                script {
                    echo "Building the Application ..."
                    sh 'mvn clean package'
                }
            }
        }

        stage("build image") {
            steps {
                script {
                    echo "building the Docker image ..."
                    withCredentials([usernamePassword(credentialsId: 'docker-hub-repo', passwordVariable: 'PASS', usernameVariable: 'USER')]) {
                        sh "docker build -t itotti10/demo-app:${IMAGE_NAME}"
                        sh "echo $PASS | docker login -u $USER --password-stdin"
                        sh "docker push itotti10/demo-app:${IMAGE_NAME}"
                    }
                }
            }
        }

        stage("deploy") {
            steps {
                script {
                    echo "Deploy the Docker image to EC2 ..."
                }
            }
        }    
    }
}
