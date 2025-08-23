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
    }

    stages {
        stage('increment version') {
            steps {
                script {
                    echo "incrementing the app version ..."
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

        stage('build app') {
            steps {
                script {
                    echo "Building the Application ..."
                    sh 'mvn clean package'
                }
            }
        }

        stage('build image') {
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
            environment {
                AWS_ACCESS_KEY_ID = credentials('jenkins-aws-access-key-id')
                AWS_SECRET_ACCESS_KEY = credentials('jenkins-aws-secret-access-key')
                AWS_DEFAULT_REGION = 'eu-central-1'
                APP_NAME = 'java-maven-app'
            }
            steps {
                script {
                    echo "Deleting old Deployment if it exists ..."
                    sh '''
                        kubectl get deployment $APP_NAME && \
                        kubectl delete deployment $APP_NAME || echo "No old deployment found"
                    '''
                }
            }
        }

        stage('Deploy to EKS') {
            environment {
                AWS_ACCESS_KEY_ID     = credentials('jenkins-aws-access-key-id')
                AWS_SECRET_ACCESS_KEY = credentials('jenkins-aws-secret-access-key')
                AWS_DEFAULT_REGION    = 'eu-central-1'
                APP_NAME              = 'java-maven-app'
            }
            steps {
                script {
                    echo "Deploying image ${DOCKER_REPO}:${IMAGE_NAME} to Kubernetes ..."

                    // Apply deployment and service YAML (optional if you want to patch only)
                    sh 'envsubst < kubernetes/deployment.yaml | kubectl apply -f -'
                    sh 'envsubst < kubernetes/service.yaml | kubectl apply -f -'

                    // Ensure the correct image is set
                    sh "kubectl set image deployment/$APP_NAME $APP_NAME=${DOCKER_REPO}:${IMAGE_NAME}"

                    // Patch imagePullSecrets in case it changed
                    sh "kubectl patch deployment $APP_NAME -p '{\"spec\":{\"template\":{\"spec\":{\"imagePullSecrets\":[{\"name\":\"aws-registry-key\"}]}}}}'"

                    // Trigger rollout to apply changes immediately
                    sh "kubectl rollout restart deployment $APP_NAME"
                }
            }
        }

        stage('commit version update') {
            steps {
                script {
                    withCredentials([usernamePassword(credentialsId: 'gitlab-credentials', passwordVariable: 'PASS', usernameVariable: 'USER')]) {
                        sh '''
                            git config --global user.email "jenkins@example.com"
                            git config --global user.name "jenkins"
                            git checkout -B ${BRANCH_NAME}
                            git remote set-url origin https://$USER:$PASS@gitlab.com/group14822410/java-maven-app.git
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
