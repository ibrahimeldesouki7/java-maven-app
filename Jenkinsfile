#!/usr/bin/env groovy

pipeline {
    agent any

    tools {
        maven 'maven-3.9'
    }

    environment {
        AWS_REGION         = 'eu-central-1'
        DOCKER_REPO_SERVER = "851725619424.dkr.ecr.${AWS_REGION}.amazonaws.com"
        DOCKER_REPO        = "${DOCKER_REPO_SERVER}/java-maven-app"
        APP_NAME           = 'java-maven-app'
    }

    stages {

        stage('Increment Version') {
            steps {
                script {
                    echo 'Incrementing the app version...'
                    sh '''
                        mvn build-helper:parse-version versions:set \
                            -DnewVersion=${parsedVersion.majorVersion}.${parsedVersion.minorVersion}.${parsedVersion.nextIncrementalVersion} \
                            versions:commit
                    '''
                    def matcher = readFile('pom.xml') =~ '<version>(.+)</version>'
                    def version = matcher[0][1]
                    env.IMAGE_NAME = "${version}-${BUILD_NUMBER}"
                }
            }
        }

        stage('Build App') {
            steps {
                script {
                    echo 'Building the application...'
                    sh 'mvn clean package'
                }
            }
        }

        stage('Build & Push Image') {
            steps {
                script {
                    echo "Building Docker image: ${DOCKER_REPO}:${IMAGE_NAME}"
                    withCredentials([[$class: 'AmazonWebServicesCredentialsBinding', credentialsId: 'jenkins-aws-creds']]) {
                        sh '''
                            aws ecr get-login-password --region ${AWS_REGION} | \
                            docker login --username AWS --password-stdin ${DOCKER_REPO_SERVER}
                            docker build -t ${DOCKER_REPO}:${IMAGE_NAME} .
                            docker push ${DOCKER_REPO}:${IMAGE_NAME}
                        '''
                    }
                }
            }
        }

        stage('Deploy to Kubernetes') {
            environment {
                AWS_ACCESS_KEY_ID     = credentials('jenkins-aws-access-key-id')
                AWS_SECRET_ACCESS_KEY = credentials('jenkins-aws-secret-access-key')
            }
            steps {
                script {
                    echo "Deploying image ${DOCKER_REPO}:${IMAGE_NAME} to Kubernetes..."
                    sh 'envsubst < kubernetes/deployment.yaml | kubectl apply -f -'
                    sh 'envsubst < kubernetes/service.yaml | kubectl apply -f -'
                }
            }
        }

        stage('Commit Version Update') {
            steps {
                script {
                    withCredentials([usernamePassword(credentialsId: 'gitlab-credentials', passwordVariable: 'PASS', usernameVariable: 'USER')]) {
                        sh '''
                            git config --global user.email "jenkins@example.com"
                            git config --global user.name "jenkins"
                            git checkout -B ${BRANCH_NAME}
                            git remote set-url origin https://${USER}:${PASS}@gitlab.com/group14822410/java-maven-app.git
                            git add pom.xml
                            git commit -m "ci: version bump" || echo "No changes to commit"
                            git push origin HEAD:jenkins-job
                        '''
                    }
                }
            }
        }
    }
}
