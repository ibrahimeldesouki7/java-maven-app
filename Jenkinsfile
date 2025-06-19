#!/usr/bin/env groovy

pipeline    {
    agent any
    stages {
        stage("test") {
                steps {
                    script {
                        echo "Testing the Application ..."
                        echo "WOW %%"
//                        echo "Executing pipeline for current branch $BRANCH_NAME"
                    }
                }

        }

        stage('build') {
                steps {
                    script {
                        echo "building the Application ..."
                    }
                }
        }

        stage("deploy") {
            steps {
                script {
                    def dockerCmd = 'docker run -p 3080:3080 -d itotti10/demo-app:1.0.0-SNAPSHOT'
//                     sshagent(['ec2-server-key']) {
//                         sh "ssh -o StrictHostKeyChecking=no ec2-user@51.20.9.129 ${dockerCmd}"
//                     }
                }
            }
        }    
    }
}

