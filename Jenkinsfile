pipeline    {
    agent any
    environment {
        NEW_VERSION = '1.3.0'
    }
    parameters {
        choice(name: 'VERSION', choices: ['1.1.0', '1.2.0', '1.3.0'], description: '')
        booleanParam(name: 'executeTests', defaultValue: true, description: '')
    }
    stages {
        stage("build") {
            when {
                expression {
                    BRANCH_NAME == 'jenkins-job'
                }
            }
            steps {
                echo 'building the Application ...'
                echo "building version ${NEW_VERSION}"
            }
        }

        stage("test") {
            when {
                expression {
                    params.executeTests
                }
            }
            steps {
                echo 'testing the Application ...'
            }
        }

        stage("deploy") {
            steps{
                echo 'deploying the Application ...'
                echo "deploy version ${params.VERSION}"
                withCredentials([
                    usernamePassword(credentialsId: 'server-credentials', usernameVariable: USER, passwordVariable: PWD)
                ]) {
                    sh "Username:${USER} & Password:${PWD}"
                }
            }
        }
    }
}