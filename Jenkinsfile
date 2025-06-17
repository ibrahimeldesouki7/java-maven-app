pipeline {
    agent any
    tools {
        maven 'maven-3.9'
    }
    stages {
        stage("build") {
            steps {
                script {
                    echo 'building the application ...'
                    sh "mvn install"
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
                    withCredentials ([
                        usernamePassword(credentialsId: 'server-credentials', usernameVariable: 'USER', passwordVariable: 'PWD')
                    ])  {
                        echo "$USER and $PWD"
                    }
                }
            }
        }
    }   
}