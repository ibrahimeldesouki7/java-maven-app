#!/usr/bin/env groovy

library identifier: 'jenkins_shared_library@main', retriever:modernSCM(
    [$class: 'GitSCMSource',
    remote: 'https://gitlab.com/group14822410/jenkins_shared_library.git',
    credentialsId: 'gitlab-credentials'
    ]
)

def gv

pipeline    {
    agent any
    tools {
        maven 'maven-3.9'
    }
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
                        buildImage 'itotti10/demo-app:jma-2.5'
                        dockerLogin()
                        dockerPush 'itotti10/demo-app:jma-2.5'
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
