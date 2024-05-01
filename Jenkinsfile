pipeline    {
    agent any
    tools {
        maven 'Maven'
    }
    environment {
            NEW_VERSION = 'z.z.z'
    }
    stages {
            stage("build jar") {
                steps {
                    script {
                        echo "building the Application ..."
                        sh "mvn package"
                    }
                }
            }

            stage("build image") {
                steps {
                    script {
                        echo "building the docker image ..."
                        withCredentials([
                            usernamePassword(credentialsId: 'docker-hub-repo', usernameVariable: 'USER', passwordVariable: 'PWD')]) {
                                sh 'docker build -t itotti10/demo-app:jma-2.0 .'
                                sh "echo $PASS | docker login -u $USER --password-stdin"
                                sh 'docker push itotti10/demo-app:jma-2.0'
                            }
                    }
                }
            }

        stage("deploy") {
            steps {
                script {
                    echo "deploying the Application ..."
                }
            }
        }
    }
}
