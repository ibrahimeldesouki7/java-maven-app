#!/usr/bin/env groovy

library identifier: 'jenkins_shared_library@main', retriever:modernSCM(
    [$class: 'GitSCMSource',
    remote: 'https://gitlab.com/group14822410/jenkins_shared_library.git',
    credentialsId: 'GitLab-credentials'
    ]
)


pipeline {
    agent any
    tools {
        maven 'maven-3.9'
    }
    environment {
        IMAGE_REPO = 'itotti10/demo-app'
        BRANCH_NAME = "feature/test2"
    }
    stages {
        stage ('increment version') {
            steps {
                script {
                   echo 'incrementing the app version ...'
                   sh '''mvn build-helper:parse-version versions:set \
                       -DnewVersion=\\\${parsedVersion.majorVersion}.\\\${parsedVersion.minorVersion}.\\\${parsedVersion.nextIncrementalVersion} \
                       versions:commit'''

                   def matcher = readFile('pom.xml') =~ '<version>(.+)</version>'
                   def version = matcher[0][1]
                   env.IMAGE_NAME = "${IMAGE_REPO}:$version-$BUILD_NUMBER"
                }
            }
        }

        stage('build app') {
            steps {
                script {
                    echo "Building the Application ..."
                    buildJar()
                }
            }
        }

        stage('build image') {
            steps {
                script {
                    echo "building the docker image ..."
                    buildImage (env.IMAGE_NAME)
                    dockerLogin()
                    dockerPush (env.IMAGE_NAME)
                }
            }
        }

        stage('deploy') {
            steps {
                script {
                    echo 'Deploying Docker Compose file to EC2....'

                    def ec2Instance = "ec2-user@13.60.20.176"
                    def shellCmd = "bash ./server-cmds.sh ${IMAGE_NAME}"

                    // Jenkins securely creates and transfers a temporary .env file with secrets to the remote server for deployment, then deletes it locally for security.
                    // Load the password securely from Jenkins credentials
                    withCredentials([string(credentialsId: 'POSTGRES_PASSWORD', variable: 'PG_PASS')]) {

                        // Write a secure .env file dynamically
                        writeFile file: '.env', text: '''
                            IMAGE=${IMAGE_NAME}
                            POSTGRES_PASSWORD=${PG_PASS}
                            '''

                        sshagent(['ec2-server-key']) {
                            // Copy files to the EC2 instance
                            sh "scp -o StrictHostKeyChecking=no .env ${ec2Instance}:/home/ec2-user/"
                            sh "scp -o StrictHostKeyChecking=no server-cmds.sh ${ec2Instance}:/home/ec2-user/"
                            sh "scp -o StrictHostKeyChecking=no docker-compose.yaml ${ec2Instance}:/home/ec2-user/"

                            // Execute the script remotely
                            sh "ssh -o StrictHostKeyChecking=no ${ec2Instance} ${shellCmd}"
                        }

                        // Clean up local .env (optional)
                        sh 'rm -f .env'
                    }
                }
            }
        }

        stage('commit version update') {
            steps {
                script {
                    withCredentials([usernamePassword(credentialsId: 'GitLab-credentials', passwordVariable: 'PASS', usernameVariable: 'USER')]) {
                        sh '''
                            git config --global user.email "jenkins@example.com"
                            git config --global user.name "jenkins"
                            git remote set-url origin https://\$USER:\$PASS@gitlab.com/group14822410/java-maven-app.git

                            # Try to check out the real branch. If dirty, stash first.
                            git stash
                            git fetch origin
                            git checkout -B ${BRANCH_NAME} origin/${BRANCH_NAME}
                            git stash pop || echo "No stash to pop or nothing to apply"

                            # Now changes are back, and we're on the correct branch.
                            git add .
                            git commit -m "ci: version bump" || echo "No changes to commit"
                            git pull --rebase origin ${BRANCH_NAME}
                            git push origin ${BRANCH_NAME}
                        '''
                        // (|| git checkout -b ${BRANCH_NAME} origin/${BRANCH_NAME}") This ensures that even if the pipeline starts in a detached state, we go back to the correct working branch
                        // (|| echo "No changes to commit") let Jenkins skip if there's nothing to commit
                    }
                }
            }
        }
    }
}





