def buildJar() {
    echo 'building the application ...'
    sh 'mvn package'
}

def buildImage() {
    echo 'building the Docker image ...'
    withCredentials([usernamePassword(credentialsId: 'Dockerhub-repo', passwordVariable: 'PASS', usernameVariable: 'USER')
    ]) {
        sh 'docker build -t itotti10/demo-app:jma-2.1 .'
        sh "echo $PASS | docker login -u $USER --password-stdin"
        sh 'docker push itotti10/demo-app:jma-2.1'
    }
}

def deployApp() {
    echo 'deploying the application ...'
}

return this