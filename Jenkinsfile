#!/usr/bin/env groovy

pipeline {
    agent any
    tools {
        maven 'Maven'
    }
    environment {
        DOCKER_REPO_SERVER = '851725619424.dkr.ecr.eu-north-1.amazonaws.com'
        DOCKER_REPO = "${DOCKER_REPO_SERVER}/my-app"
    }
    stages {
        stage ('increment version') {
            steps {
                script {
                   echo "incrementing the app version ..."
//                   sh 'mvn build-helper:parse-version versions:set \
//                       -DnewVersion=\\\${parsedVersion.majorVersion}.\\\${parsedVersion.minorVersion}.\\\${parsedVersion.nextIncrementalVersion} \
//                       versions:commit'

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

        stage("build image") {
            steps {
                script {
                    echo "building the docker image ..."
                    withCredentials([usernamePassword(credentialsId: 'ecr-credentials', passwordVariable: 'PASS', usernameVariable: 'USER')]) {
                        sh "docker build -t ${DOCKER_REPO}:${IMAGE_NAME} ."
                        sh "echo $PASS | docker login -u $USER --password-stdin ${DOCKER_REPO_SERVER}"
                        sh "docker push ${DOCKER_REPO}:${IMAGE_NAME}"
                    //sh  "docker buildx build --output type=image,push=true,push-destination=itotti10/demo-app --tag itotti10/demo-app:1.5-SNAPSHOT ."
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

/*      stage("deploy") {
            environment {
                AWS_ACCESS_KEY_ID = credentials('jenkins-aws-access-key-id')
                AWS_SECRET_ACCESS_KEY = credentials('jenkins-aws-secret-access-key')
                APP_NAME = 'java-maven-app'
            }
            steps {
                script {
                    echo "deploying the Docker image to EC2 ..."
                    sh 'envsubst < kubernetes/deployment.yaml | kubectl apply -f -'
                    sh 'envsubst < kubernetes/service.yaml | kubectl apply -f -'
                }
            }
        }
*/
        stage("commit version update") {
            steps {
                script {
                    withCredentials([usernamePassword(credentialsId: 'gitlab-credentials', passwordVariable: 'PASS', usernameVariable: 'USER')]) {
                        sh """
                           git config --global user.email "jenkins@example.com"
                           git config --global user.name "jenkins"
                           git status
                           git branch
                           git config --list
                           git remote set-url origin https://\$USER:\$PASS@gitlab.com/group14822410/java-maven-app.git
                           git add .
                           git commit -m "ci: version bump"
                           git pull remote k8s
                           git push origin HEAD:k8s
                        """
                    }
                }
            }
        }    
    }
}

