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
        APP_NAME           = "java-maven-app"
        REPLICAS           = "1"
    }

    stages {
        stage('Increment version') {
            steps {
                script {
                    echo "Incrementing app version..."
                    sh '''
                        mvn build-helper:parse-version versions:set \
                          -DnewVersion=\\${parsedVersion.majorVersion}.\\${parsedVersion.minorVersion}.\\${parsedVersion.nextIncrementalVersion} \
                          versions:commit
                    '''

                    def matcher = readFile('pom.xml') =~ '<version>(.+)</version>'
                    def version = matcher[0][1]
                    env.IMAGE_NAME = "${version}-${BUILD_NUMBER}"
                }
            }
        }

        stage('Build app') {
            steps {
                script {
                    echo "Building the application..."
                    sh 'mvn clean package'
                }
            }
        }

        stage('Build & Push Docker Image') {
            steps {
                withCredentials([[$class: 'AmazonWebServicesCredentialsBinding', credentialsId: 'jenkins-aws-creds']]) {
                    script {
                        echo "Building and pushing Docker image ${DOCKER_REPO}:${IMAGE_NAME} ..."
                        sh """
                            aws ecr get-login-password --region ${AWS_REGION} \
                                | docker login --username AWS --password-stdin ${DOCKER_REPO_SERVER}

                            docker build -t ${DOCKER_REPO}:${IMAGE_NAME} .
                            docker push ${DOCKER_REPO}:${IMAGE_NAME}
                        """
                    }
                }
            }
        }

        stage('Clean old deployment') {
            steps {
                withCredentials([[$class: 'AmazonWebServicesCredentialsBinding', credentialsId: 'jenkins-aws-creds']]) {
                    script {
                        echo "Deleting old Deployment if it exists ..."
                        sh '''
                            kubectl get deployment $APP_NAME && \
                            kubectl delete deployment $APP_NAME || echo "No old deployment found"
                        '''
                    }
                }
            }
        }

        stage('Deploy to EKS') {
            steps {
                withCredentials([[$class: 'AmazonWebServicesCredentialsBinding', credentialsId: 'jenkins-aws-creds']]) {
                    script {
                        echo "Deploying ${DOCKER_REPO}:${IMAGE_NAME} to Kubernetes..."
                        sh '''
                            # Apply deployment and service YAML with envsubst
                            envsubst < kubernetes/deployment.yaml | kubectl apply -f -
                            envsubst < kubernetes/service.yaml | kubectl apply -f -

                            # Ensure correct image and pull secret
                            kubectl set image deployment/$APP_NAME $APP_NAME=${DOCKER_REPO}:${IMAGE_NAME}
                            kubectl patch deployment $APP_NAME -p '{"spec":{"template":{"spec":{"imagePullSecrets":[{"name":"aws-registry-key"}]}}}}'
                            kubectl rollout restart deployment $APP_NAME
                        '''
                    }
                }
            }
        }

        stage('Commit version update') {
            steps {
                script {
                    withCredentials([usernamePassword(credentialsId: 'gitlab-credentials', usernameVariable: 'USER', passwordVariable: 'PASS')]) {
                        sh '''
                            git config --global user.email "jenkins@example.com"
                            git config --global user.name "jenkins"
                            git checkout -B jenkins-job
                            git remote set-url origin https://$USER:$PASS@gitlab.com/group14822410/java-maven-app.git
                            git add .
                            git commit -m "ci: version bump" || echo "No changes to commit"
                            git push origin HEAD:jenkins-job
                        '''
                    }
                }
            }
        }
    }
}
