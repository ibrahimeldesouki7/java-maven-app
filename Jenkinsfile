pipeline    {
    agent any
    stages {
        stage("test") {
                steps {
                    script {
                        echo "Testing the Application ..."
                        echo "Executing pipeline for branch $BRANCH_NAME"
                        echo "Testing the integration ..."
                    }
                }
        }

        stage('build') {
                when {
                    expression {
                        env.BRANCH_NAME == 'master'
                    }
                }
                steps {
                    script {
                        echo "Building the Application ..."
                    }
                }
        }

        stage("deploy") {
                when {
                    expression {
                        env.BRANCH_NAME == 'master'
                    }
                }
            steps {
                script {
                    echo "Deploying the Application ..."
                }
            }
        }    
    }
}

