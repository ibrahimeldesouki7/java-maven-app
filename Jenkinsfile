#!/usr/bin/env groovy

@Library('jenkins-shared-library')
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
                        buildImage 'itotti10/demo-app:jma-5.0'
                        dockerLogin()
                        dockerPush 'itotti10/demo-app:jma-5.0'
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

