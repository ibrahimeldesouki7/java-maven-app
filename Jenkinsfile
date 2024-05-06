pipeline    {
    agent any
    stages {
        stage("test") {
                steps {
                    script {
                        echo "Testing the Application ..."
                        echo "Executing pipeline for current branch"
                        echo "Testing the integration ..."
                    }
                }
        }

        stage('build') {
                steps {
                    script {
                        echo "Building the Application ..."
                    }
                }
        }

        stage("deploy") {
            steps {
                script {
                    echo "Deploying the Application ..."
                }
            }
        }    
    }
}

