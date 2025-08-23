#!/usr/bin/env groovy

pipeline {
    agent any

    tools {
        maven 'maven-3.9'
    }

    environment {
        AWS_REGION         = "eu-central-1"
        DOCKER_REPO_SERVER = "851725619424.dkr.ecr.${AWS_REGION}.amazonaws.com"
        DOCKER_REPO        = "${DOCKER_REPO_SERVER}/java-maven-app"
    }

    stages {

        stage('Increment version') {
            steps {
                script {
                    echo "Incrementing the app version..."
                    sh '''
                        mvn build-helper:parse-version versions:set \
                          -DnewVersion=\\${parsedVersion.majorVersion}.\\${parsedVersion.minorVersion}.\\${parsedVersion.nextIncrementalVersion} \
                          versions:commit
                    '''
                    def matcher = readFile('pom.xml') =~ '<version>(.+)</version>'
                    def version = matcher[0][1]
                    env.IMAGE_NAME = "$version-$BUILD_NUMBER"
                }
            }
        }

        stage('Build application') {
            steps {
                script {
                    echo "Building the application..."
                    sh 'mvn clean package'
                }
            }
        }

        stage('Build & push Docker image') {
            steps {
                script {
                    echo "Building and pushing Docker image..."
                    withCredentials([usernamePassword(credentialsId: 'ecr-credentials', usernameVariable: 'USER', passwordVariable: 'PASS')]) {
                        sh "docker build -t ${DOCKER_REPO}:${IMAGE_NAME} ."
                        sh "echo $PASS | docker login -u $USER --password-stdin ${DOCKER_REPO_SERVER}"
                        sh "docker push ${DOCKER_REPO}:${IMAGE_NAME}"
                    }
                }
            }
        }

        stage('Deploy to Kubernetes') {
            environment {
                AWS_ACCESS_KEY_ID     = credentials('jenkins-aws-access-key-id')
                AWS_SECRET_ACCESS_KEY = credentials('jenkins-aws-secret-access-key')
                APP_NAME = "java-maven-app"
            }
            steps {
                script {
                    echo "Deploying ${APP_NAME}:${IMAGE_NAME} to Kubernetes..."
                    // Apply Deployment and Service YAML with env substitution
                    sh 'envsubst < kubernetes/deployment.yaml | kubectl apply -f -'
                    sh 'envsubst < kubernetes/service.yaml | kubectl apply -f -'
                }
            }
        }

        stage('Commit version update') {
            steps {
                script {
                    withCredentials([usernamePassword(credentialsId: 'gitlab-credentials', usernameVariable: 'USER', passwordVariable: 'PASS')]) {
                        sh """
                            git config --global user.email "jenkins@example.com"
                            git config --global user.name "jenkins"
                            git checkout -B ${BRANCH_NAME}
                            git remote set-url origin https://\$USER:\$PASS@gitlab.com/group14822410/java-maven-app.git
                            git add .
                            git commit -m "ci: version bump" || echo "No changes to commit"
                            git pull --rebase origin ${BRANCH_NAME}
                            git push origin HEAD:${BRANCH_NAME}
                        """
                    }
                }
            }
        }

    }
}
