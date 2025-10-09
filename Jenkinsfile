pipeline {
    agent any
    environment {
        REMOTE_USER = "ubuntu"
        ANSIBLE_SERVER = "54.93.247.81"
    }
    stages {
        stage('Create AWS credentials file on remote') {
            steps {
                withCredentials([
                    string(credentialsId: 'aws_access_key_id', variable: 'AWS_ACCESS_KEY_ID'),
                    string(credentialsId: 'aws_secret_access_key', variable: 'AWS_SECRET_ACCESS_KEY')
                ]) {
                    sshagent(['ansible_server_key']) {
                        sh """
                        ssh -o StrictHostKeyChecking=no ${REMOTE_USER}@${ANSIBLE_SERVER} 'mkdir -p ~/.aws && chmod 700 ~/.aws'
                
                        ssh -o StrictHostKeyChecking=no ${REMOTE_USER}@${ANSIBLE_SERVER} "echo '[default]' > ~/.aws/credentials"
                        ssh -o StrictHostKeyChecking=no ${REMOTE_USER}@${ANSIBLE_SERVER} "echo 'aws_access_key_id=${AWS_ACCESS_KEY_ID}' >> ~/.aws/credentials"
                        ssh -o StrictHostKeyChecking=no ${REMOTE_USER}@${ANSIBLE_SERVER} "echo 'aws_secret_access_key=${AWS_SECRET_ACCESS_KEY}' >> ~/.aws/credentials"
                        ssh -o StrictHostKeyChecking=no ${REMOTE_USER}@${ANSIBLE_SERVER} "chmod 600 ~/.aws/credentials"
                        """
                    }
                }
            }
        }
        stage("copy files to ansible server") {
            steps {
                script {
                    echo "copying all necessary files to ansible control node"
                    sshagent(['ansible_server_key']) {
                        sh 'scp -o StrictHostKeyChecking=no ansible/* ubuntu@$ANSIBLE_SERVER:/home/ubuntu'
                        withCredentials([sshUserPrivateKey(credentialsId: 'ec2_server_key', keyFileVariable: 'keyfile', usernameVariable: 'user')]) {
                            sh 'scp $keyfile ubuntu@$ANSIBLE_SERVER:/home/ubuntu/ssh-key.pem'
                        }
                    }
                }
            }
        }
        stage("execute ansible playbook") {
            steps {
                script {
                    echo "calling/executing ansible playbook to configure ec2 instances"
                    def remote = [:]
                    remote.name = "ansible_server"
                    remote.host = ANSIBLE_SERVER
                    remote.allowAnyHosts = true
                    withCredentials([sshUserPrivateKey(credentialsId: 'ansible_server_key', keyFileVariable: 'keyfile', usernameVariable: 'user')]) {
                        remote.user = user
                        remote.identityFile = keyfile
                        sshScript remote: remote , script: "prepare-ansible-server.sh"
                        sshCommand remote: remote , command: "ansible-playbook -i inventory_aws_ec2.yaml my_playbook.yaml"
                    }
                }
            }
        }
    }   
}