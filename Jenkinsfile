pipeline {
    agent any
    parameters {
//        string(name: 'APP-VERSION', defaultVersion: '1.2.0', description: 'version to deploy on pod')
        choice(name:'VERSION', choices: ['1.1.0', '1.2.0', '1.3.0'], description: '')
        booleanParam(name: 'executeTests', defaultValue: 'true', description: '')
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
            when {
                expression {
                    params.executeTests
                }
            }
            steps {
                echo 'testing the application ...'
            }
        }
        stage("deploy") {
            steps {
                script {
                    echo 'deploying the application ...'
                    echo "deploying version ${params.VERSION}"
                }
            }
        }
    }   
}