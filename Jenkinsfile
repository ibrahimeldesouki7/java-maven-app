#!/usr/bin/env groovy

@Library('jenkins_shared_lib') _

def gv

pipeline {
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
        stage("build image") {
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

#!/usr/bin/env groovy

@Library('jenkins_shared_library')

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
