#!/usr/bin/env groovy

library identifier: 'jenkins_sha_library_for_TF_project@main', retriever: modernSCM(
    [$class: 'GitSCMSource',
     remote: 'https://gitlab.com/group14822410/jenkins_sha_library_for_tf_project.git',
     credentialsId: 'gitlab-credentials'
    ]
)

pipeline {
    agent any
    tools {
        maven 'Maven'
    }
    environment {
        IMAGE_NAME = "itotti10/demo-app:${env.BUILD_NUMBER}"
    }
    stages {
        stage('Build App') {
            steps {
                buildJar()
            }
        }
        stage('Build & Push Docker Image') {
            steps {
                echo "Building and pushing Docker image: ${env.IMAGE_NAME}"
                dockerLogin()
                buildImage(env.IMAGE_NAME)
                dockerPush(env.IMAGE_NAME)
            }
        }
        stage('Provision Server') {
            environment {
                AWS_ACCESS_KEY_ID     = credentials('jenkins-aws-access-key-id')
                AWS_SECRET_ACCESS_KEY = credentials('jenkins-aws-secret-access-key')
                TF_VAR_env_prefix     = 'test'
            }
            steps {
                dir('Terraform') {
                    sh 'terraform init -reconfigure'
                    sh 'terraform apply --auto-approve'
                    script {
                        env.EC2_PUBLIC_IP = sh(
                            script: "terraform output -raw ec2_public_ip",
                            returnStdout: true
                        ).trim()
                    }
                }
            }
        }
        stage('Deploy') {
            environment {
                DOCKER_CREDS = credentials('docker-hub-cred')
            }
            steps {
                echo "Waiting for EC2 instance to initialize..."
                sleep(time: 90, unit: "SECONDS")

                echo "Deploying Docker image ${IMAGE_NAME} to EC2 (${env.EC2_PUBLIC_IP})"

                script {
                    // Create .env file with secrets
                    writeFile file: '.env', text: """
                        IMAGE=${IMAGE_NAME}
                        DOCKER_USER=${DOCKER_CREDS_USR}
                        DOCKER_PWD=${DOCKER_CREDS_PSW}
                    """.stripIndent()

                    def ec2Instance = "ec2-user@${env.EC2_PUBLIC_IP}"

                    sshagent(['server-ssh-key']) {
                        // Add server fingerprint to known_hosts (instead of disabling host key checking)
                        sh """
                            mkdir -p ~/.ssh
                            ssh-keyscan -H ${env.EC2_PUBLIC_IP} >> ~/.ssh/known_hosts
                        """

                        sh "scp .env server-cmds.sh docker-compose.yaml ${ec2Instance}:/home/ec2-user"
                        sh "ssh ${ec2Instance} 'bash ./server-cmds.sh'"
                    }

                    // Clean up sensitive file locally
                    sh 'rm -f .env'
                }
            }
        }
    }
    // The post {failure} block → triggers only if the pipeline fails.
    // so if the pipeline fails, post {failure} block will automatically clean up any Terraform resources
    // that may have been created, to avoid leaving unused infrastructure running
    post {
        failure {
            echo "Pipeline failed, cleaning up Terraform resources..."
            dir('Terraform') {
                withEnv([
                    "AWS_ACCESS_KEY_ID=${env.AWS_ACCESS_KEY_ID}",
                    "AWS_SECRET_ACCESS_KEY=${env.AWS_SECRET_ACCESS_KEY}"
                ]) {
                    sh 'terraform init -reconfigure'
                    sh 'terraform destroy --auto-approve || true'
                }
            }
        }
    }
}


// old deploy stage as nana did in the course
// library identifier: 'jenkins-shared-library@master', retriever: modernSCM(
//     [$class: 'GitSCMSource',
//      remote: 'https://gitlab.com/group14822410/jenkins-shared-library.git',
//      credentialsId: 'gitlab-credentials'
//     ]
// )
//
// pipeline {
//     agent any
//     tools {
//         maven 'Maven'
//     }
//     environment {
//         IMAGE_NAME = 'itotti10/demo-app'
//     }
//     stages {
//         stage('build app') {
//             steps {
//                script {
//                   echo 'building application jar...'
//                   buildJar()
//                }
//             }
//         }
//         stage('build image') {
//             steps {
//                 script {
//                    echo 'building docker image...'
//                    buildImage(env.IMAGE_NAME)
//                    dockerLogin()
//                    dockerPush(env.IMAGE_NAME)
//                 }
//             }
//         }
//         stage('provision server') {
//             environment {
//                 AWS_ACCESS_KEY_ID = credentials('jenkins-aws-access-key-id')
//                 AWS_SECRET_ACCESS_KEY = credentials('jenkins-aws-secret-access-key')
//                 TF_VAR_env_prefix = 'test'
//             }
//             steps {
//                 script {
//                     dir('Terraform') {
//                         sh "terraform init"
//                         sh "terraform apply --auto-approve"
//                         EC2_PUBLIC_IP = sh(
//                             script: "terraform output ec2_public_ip",
//                             returnStdout: true
//                         ).trim()
//                     }
//                 }
//             }
//         }
//         stage('deploy') {
//             environment {
//                 DOCKER_CREDS = credentials('docker-hub-repo')
//             }
//             steps {
//                 script {
//                    echo "waiting for EC2 server to initialize"
//                    sleep(time: 90, unit: "SECONDS")
//
//                    echo 'deploying docker image to EC2...'
//                    echo "${EC2_PUBLIC_IP}"
//
//                    def shellCmd = "bash ./server-cmds.sh ${IMAGE_NAME} ${DOCKER_CREDS_USR} ${DOCKER_CREDS_PSW}"
//                    def ec2Instance = "ec2-user@${EC2_PUBLIC_IP}"
//
//                    sshagent(['server-ssh-key']) {
//                        sh "scp -o StrictHostKeyChecking=no server-cmds.sh ${ec2Instance}:/home/ec2-user"
//                        sh "scp -o StrictHostKeyChecking=no docker-compose.yaml ${ec2Instance}:/home/ec2-user"
//                        sh "ssh -o StrictHostKeyChecking=no ${ec2Instance} ${shellCmd}"
//                    }
//                 }
//             }
//         }
//     }
// }
