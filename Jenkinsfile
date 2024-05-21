pipeline    {
    agent any
    stages {
        stage("test") {
                steps {
                    script {
                        echo "Testing the Application ..."
                        echo "Executing pipeline for branch $BRANCH_NAME"
                    }
                }
        }

        stage('build') {
                when {
                    expression {
                        JOB_NAME == 'my-pipeline'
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
                        JOB_NAME == 'my-pipeline'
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
