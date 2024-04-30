def buildApp() {
    echo 'building the Application ...'
    echo "building version ${NEW_VERSION}"
}

def testApp() {
    when {
        expression {
            params.executeTests
        }
    }
    echo 'testing the Application ...'
}

def deployApp() {
    echo 'deploying the Application ...'
    echo "deploy version ${params.VERSION}"
    withCredentials([
            usernamePassword(credentialsId: 'server-credentials', usernameVariable: 'USERNAME', passwordVariable: 'PWD')]) {
        echo "username is $USERNAME"
        echo "pass is $PWD"
    }
}

return this