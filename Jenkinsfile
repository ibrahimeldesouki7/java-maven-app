#!/usr/bin/env groovy

@Library('jenkins_shared_library') _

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
                        buildImage()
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
