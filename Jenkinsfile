def gv

pipeline {
    agent any
//     parameters {
//         string(name: 'APP-VERSION', defaultVersion: '1.2.0', description: 'version to deploy on pod')
//         choice(name:'VERSION', choices: ['1.1.0', '1.2.0', '1.3.0'], description: '')
//         booleanParam(name: 'executeTests', defaultValue: 'true', description: '')
//     }
    tools {
        maven 'maven-3.9'
    }
    stages {
//         stage("init") {
//                     steps {
//                         script {
//                             gv = load "script.groovy"
//                         }
//                     }
//                 }
        stage("build jar") {
            steps {
                script {
                    echo 'building the application ...'
                    sh "mvn package"
                }
            }
        }
        stage("build image") {
            steps {
                script {
                    echo 'building the Docker image ...'
                    withCredentials([usernamePassword(credentialsId: 'Dockerhub-repo', passwordVariable: 'PASS', usernameVariable: 'USER')
                    ])  {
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
                    echo "Deploying the application ..."
                }
            }
        }
    }   
}