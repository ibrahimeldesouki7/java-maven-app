def buildJar() {
    echo "building the Application ..."
    sh "mvn package"
}

def buildImage() {
    echo "building the docker image ..."
    withCredentials([
        usernamePassword(credentialsId: 'docker-hub-repo', usernameVariable: 'USER', passwordVariable: 'PWD')]) {
            sh 'docker build -t itotti10/demo-app:jma-2.0 .'
            sh "echo $PASS | docker login -u $USER --password-stdin"
            sh 'docker push itotti10/demo-app:jma-2.0'
        }
}

def deployApp() {
    echo "deploying the Application ..."
}

return this