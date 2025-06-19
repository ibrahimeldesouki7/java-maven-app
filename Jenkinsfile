#!/usr/bin/env groovy

pipeline {
    agent any
    tools {
        maven 'maven-3.9'
    }
    stages {
        stage ('increment version') {
            steps {
                script {
                    echo "incrementing the app version ..."
                    sh 'mvn build-helper:parse-version versions:set \
                      -DnewVersion=\\\${parsedVersion.majorVersion}.\\\${parsedVersion.minorVersion}.\\\${parsedVersion.nextIncrementalVersion} \
                      versions:commit'

                    def matcher = readFile('pom.xml') =~ '<version>(.+)</version>'
                    def version = matcher[0][1]
                    env.IMAGE_NAME = "$version-$BUILD_NUMBER"
                }
            }
        }

        stage('build app') {
            steps {
                script {
                    echo "Building the Application ...."
                    sh 'mvn clean package'
                }
            }
        }

        stage("build image") {
            steps {
                script {
                    echo "building the docker image ..."
                    withCredentials([usernamePassword(credentialsId: 'Dockerhub-repo', passwordVariable: 'PASS', usernameVariable: 'USER')]) {
                        sh '''
                            docker build -t itotti10/demo-app:${IMAGE_NAME} .
                            echo "$PASS" | docker login -u "$USER" --password-stdin
                            docker push itotti10/demo-app:${IMAGE_NAME}
                        '''

//                         sh '''
//                              docker buildx create --name mybuilder --use
//                              docker buildx inspect --bootstrap
//                              echo "PASS" | docker login -u "$USER" --password-stdin
//                              docker buildx build --platform linux/amd64 -t itotti10/demo-app:${IMAGE_NAME} --push .
//                         '''
                    // sh  "docker buildx build --output type=image,push=true,push-destination=itotti10/demo-app --tag itotti10/demo-app:1.5-SNAPSHOT ."
                    // docker buildx build --output type=image -t $imageName:${script.TAG} .    (for building the docker images)
                    // docker buildx build --output type=image -t itotti/trail:1.0.0-SNAPSHOT . (for example)
                    // docker buildx build -t itotti10/demo-app:1.0.2-SNAPSHOT  --push .        (for building & pushing the Docker image)
                    // docker buildx build --output type=image,push=true,push-destination=itotti10/demo-app --tag itotti10/demo-app:1.5-SNAPSHOT .
                    // (for build & push in one buildx command) (but we should execute "docker login" command before that)
                    // script.sh "docker build -t $imageName ."   (without buildx command)
                    }
                }
            }
        }

        stage("deploy") {
//             environment {
//                 AWS_ACCESS_KEY_ID = credentials('jenkins-aws-access-key-id')
//                 AWS_SECRET_ACCESS_KEY = credentials('jenkins-aws-secret-access-key')
//                 APP_NAME = 'java-maven-app'
//             }
            steps {
                script {
                    echo "deploying the Docker image to EC2 ..."
//                     sh 'envsubst < kubernetes/deployment.yaml | kubectl apply -f -'
//                     sh 'envsubst < kubernetes/service.yaml | kubectl apply -f -'
                }
            }
        }

        stage("commit version update") {
            steps {
                script {
                    withCredentials([usernamePassword(credentialsId: 'GitLab-credentials', passwordVariable: 'PASS', usernameVariable: 'USER')]) {
                        sh """
                           git config --global user.email "jenkins@example.com"
                           git config --global user.name "jenkins"
                           git status
                           git branch
                           git config --list
                           git remote set-url origin https://\$USER:\$PASS@gitlab.com/group14822410/java-maven-app.git
                           git checkout $BRANCH_NAME
                           git add .
                           git commit -m "ci: version bump"
                           git push origin HEAD:jenkins_job
                        """
                    }
                }
            }
        }
    }
}
