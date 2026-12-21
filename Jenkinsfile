def runCommand(String command, boolean returnStatus = false) {
    if (isUnix()) {
        return sh(script: command, returnStatus: returnStatus)
    }
    return bat(script: command, returnStatus: returnStatus)
}

pipeline {
    agent any
    options {
        disableConcurrentBuilds()
    }
    environment {
        TLS_TOOLS = "burger-tls-tools:${env.BUILD_NUMBER}"
        HTTPS_IMAGE = "burger-https:${env.BUILD_NUMBER}"
    }
    stages {
        stage('Tools') {
            steps {
                script {
                    docker.build(env.TLS_TOOLS, 'tools')
                }
            }
        }
        stage('Certificates') {
            steps {
                script {
                    runCommand('docker volume create burger-ca')
                    runCommand('docker volume create burger-tls')
                    runCommand("docker run --rm -v burger-ca:/ca -v burger-tls:/tls ${env.TLS_TOOLS} sh /tools/create.sh")
                }
            }
        }
    }
}
