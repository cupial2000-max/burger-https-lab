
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
parameters {
    booleanParam(name: 'RENEW_CERT', defaultValue: false, description: 'Wystaw nowy certyfikat i klucz serwera')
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
                    runCommand("docker run --rm -e RENEW_CERT=${params.RENEW_CERT} -v burger-ca:/ca -v burger-tls:/tls ${env.TLS_TOOLS} sh /tools/create.sh")
                }
            }
        }
stage('Validity') {
    steps {
        script {
            runCommand("docker run --rm -v burger-tls:/tls:ro ${env.TLS_TOOLS} openssl verify -CAfile /tls/ca.crt /tls/server.crt")
            runCommand("docker run --rm -v burger-tls:/tls:ro ${env.TLS_TOOLS} openssl x509 -in /tls/server.crt -noout -checkend 864000")

            runCommand("docker run --rm -v burger-tls:/tls:ro ${env.TLS_TOOLS} openssl x509 -in /tls/ca.crt -noout -checkend 864000")
        }
    }
}
        stage('Key Pair') {
    steps {
        script {
           runCommand("docker run --rm -v burger-tls:/tls:ro ${env.TLS_TOOLS} sh /tools/check-key.sh /tls/server.crt /tls/server.key")
        }
    }
}
        stage('Publish') {
            steps {
                script {
                    docker.build(env.HTTPS_IMAGE, 'site')

                    if (runCommand('docker network inspect burger-tls-net', true) != 0) {
                        runCommand('docker network create burger-tls-net')
                    }

                    runCommand("docker run --rm -v burger-tls:/tls:ro ${env.HTTPS_IMAGE} httpd -t")
                    runCommand('docker rm -f burger-https', true)

                    runCommand("docker run -d --name burger-https --network burger-tls-net -p 127.0.0.1:8443:8443 -v burger-tls:/tls:ro ${env.HTTPS_IMAGE}")
                }
            }
        }

        stage('Trust') {
            steps {
                script {
                    // Polaczenie z zaufanym wystawca
                    runCommand("docker run --rm --network burger-tls-net -v burger-tls:/tls:ro ${env.TLS_TOOLS} curl --cacert /tls/ca.crt --fail --silent --show-error --retry 5 --retry-connrefused --retry-delay 1 --max-time 5 https://burger-https:8443/")

                    // Polaczenie bez certyfikatu CA
                    def withoutTrust = runCommand("docker run --rm --network burger-tls-net ${env.TLS_TOOLS} curl --fail --silent --show-error --max-time 5 https://burger-https:8443/", true)

                    if (withoutTrust != 60) {
                        error("Oczekiwano bledu certyfikatu 60, otrzymano ${withoutTrust}")
                    }

                    echo 'Klient odrzucil certyfikat nieznanego wystawcy.'
                }
            }
        }
stage('Hostname') {
    steps {
        script {
            runCommand("docker run --rm -v burger-tls:/tls:ro ${env.TLS_TOOLS} openssl x509 -in /tls/server.crt -noout -ext subjectAltName")
def wrongName = runCommand("docker run --rm --network burger-tls-net -v burger-tls:/tls:ro ${env.TLS_TOOLS} curl --cacert /tls/ca.crt --connect-to inna-nazwa.test:8443:burger-https:8443 --fail --silent --show-error --max-time 5 https://inna-nazwa.test:8443/", true)
if (wrongName != 60) {
    error("Oczekiwano odrzucenia nazwy, otrzymano kod ${wrongName}")
}
echo 'Klient odrzucil nazwe nieobecna w certyfikacie.'
        }
    }
}
        
    }
}
