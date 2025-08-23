#!/usr/bin/env groovy

pipeline {
    agent any

    tools {
        maven 'maven-3.9'
    }

    environment {
        AWS_REGION        = "eu-central-1"
        DOCKER_REPO_SERVER = "851725619424.dkr.ecr.eu-central-1.amazonaws.com"
        DOCKER_REPO        = "${DOCKER_REPO_SERVER}/java-maven-app"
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
                script {
                    echo "building the docker image ..."

                    withCredentials([[$class: 'AmazonWebServicesCredentialsBinding', credentialsId: 'jenkins-aws-creds']]) {
                        sh """
                            aws ecr get-login-password --region eu-central-1 \
                              | docker login --username AWS --password-stdin ${DOCKER_REPO_SERVER}

                            docker build -t ${DOCKER_REPO}:${IMAGE_NAME} .
                            docker push ${DOCKER_REPO}:${IMAGE_NAME}
                        """
                    }
                }
            }
        }

//         stage('deploy') {
//             environment {
//                 AWS_ACCESS_KEY_ID     = credentials('jenkins-aws-access-key-id')
//                 AWS_SECRET_ACCESS_KEY = credentials('jenkins-aws-secret-access-key')
//                 APP_NAME              = 'java-maven-app'
//             }
//             steps {
//                 script {
//                     echo "Deploying image ${DOCKER_REPO}:${IMAGE_NAME}"
//                     sh 'envsubst < kubernetes/deployment.yaml | kubectl apply -f -'
//                     sh 'envsubst < kubernetes/service.yaml | kubectl apply -f -'
//                 }
//             }
//         }

            stage('deploy') {
                environment {
                    AWS_ACCESS_KEY_ID     = credentials('jenkins-aws-access-key-id')
                    AWS_SECRET_ACCESS_KEY = credentials('jenkins-aws-secret-access-key')
                    APP_NAME              = 'java-maven-app'
                }
                steps {
                    script {
                        echo "Deploying image ${DOCKER_REPO}:${IMAGE_NAME}"
                        sh """
                            export APP_NAME=${APP_NAME}
                            export DOCKER_REPO=${DOCKER_REPO}
                            export IMAGE_NAME=${IMAGE_NAME}
                            envsubst < kubernetes/deployment.yaml > deployment-final.yaml
                            cat deployment-final.yaml
                            kubectl apply -f deployment-final.yaml

                            envsubst < kubernetes/service.yaml > service-final.yaml
                            cat service-final.yaml
                            kubectl apply -f service-final.yaml
                        """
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
