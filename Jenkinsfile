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
    parameters {
        choice(name:'TAG', choices: ['1.1.0', '1.2.0', '1.3.0'], description: '')
    }
    environment {
        IMAGE_REPO = 'itotti10/demo-app'
        BRANCH_NAME = "feature/test2"
    }
    stages {
        stage ('increment version') {
            steps {
                script {
                    versionIncrement()
                }
            }
        }

        stage('build app') {
            steps {
                script {
                    echo "Building the Application ${params.TAG}..."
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
                    echo "$env.IMAGE_NAME"
                }
            }
        }

        stage('deploy') {
            steps {
                script {
                    deployApp "Sparams.TAG"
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
                           git status
                           git branch
                           git checkout ${BRANCH_NAME} || git checkout -b ${BRANCH_NAME} origin/${BRANCH_NAME}
                           git pull origin ${BRANCH_NAME} --rebase
                           git remote set-url origin https://\$USER:\$PASS@gitlab.com/group14822410/java-maven-app.git
                           git add .
                           git commit -m "ci: version bump" || echo "No changes to commit"
                           git push origin HEAD:${BRANCH_NAME}
                        '''
                        // (|| git checkout -b ${BRANCH_NAME} origin/${BRANCH_NAME}") This ensures that even if the pipeline starts in a detached state, we go back to the correct working branch
                        // (|| echo "No changes to commit") let Jenkins skip if there's nothing to commit
                    }
                }
            }
        }
    }
}





