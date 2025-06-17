pipeline {
    agent any
    environment {
        NEW_VERSION = '1.3.0'
//        SERVER_CREDENTIALS = credentials('server-credentials')
    }
    stages {
        stage("build") {
            steps {
                script {
                    echo 'building the application ...'
                    echo "building version ${NEW_VERSION}"
                    echo 'building version ${NEW_VERSION}'
                }
            }
        }
        stage("test") {
            steps {
                script {
                    echo 'testing the application ...'
                }
            }
        }
        stage("deploy") {
            steps {
                script {
                    echo 'deploying the application ...'
                    echo "deploying with ${SERVER_CREDENTIALS}"
                    withCredentials ([
                        usernamePassword(credentialsId: 'server-credentials', usernameVariable: USER, passwordVariable: PWD)
                    ])  {
                        echo "$USER and $PWD"
                    }
                }
            }
        }
    }   
}