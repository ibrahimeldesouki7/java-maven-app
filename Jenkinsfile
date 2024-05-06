#!/usr/bin/env groovy

library identifier: 'jenkins-shared-library@master', retriever:modernSCM(
    [$class: 'GitSCMSource',
    remote: 'https://gitlab.com/group14822410/jenkins-shared-library.git',
    credentialsId: 'gitlab_credentials'
    ]
)

def gv

pipeline    {
    agent any
    stages {
        stage("init") {
                steps {
                    script {
                        gv = load "script.groovy"
                    }
                }

        }
        stage("build jar") {
                steps {
                    script {
                        buildJar()
                    }
                }
        }

        stage("build and push image") {
                steps {
                    script {
                        buildImage 'itotti10/demo-app:jma-6.0'
                        dockerLogin()
                        dockerPush 'itotti10/demo-app:jma-6.0'
                    }
                }
        }

        stage("deploy") {
                steps {
                    script {
                        gv.deployApp()
                    }
                }
        }    
    }
}

