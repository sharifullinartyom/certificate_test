pipeline {
    agent any

    parameters {
        booleanParam(name: 'DESTROY', defaultValue: false, description: 'terraform destroy')
    }

    environment {
        TF_VAR_yc_sa_key_file = credentials('yc-sa-key')
        TF_VAR_yc_cloud_id    = credentials('yc-cloud-id')
        TF_VAR_yc_folder_id   = credentials('yc-folder-id')
        TF_VAR_ssh_public_key = credentials('ssh-public-key')

        AWS_ACCESS_KEY_ID     = credentials('s3-access-key')
        AWS_SECRET_ACCESS_KEY = credentials('s3-secret-key')

        SSH_KEY_PATH = credentials('ssh-private-key')

        TF_CLI_CONFIG_FILE = '/var/jenkins_home/.terraformrc'

        VM_USER  = 'user1'
        TF_DIR   = 'terraform'
        REPO_URL = 'https://github.com/sharifullinartyom/certificate_test.git'
    }

    stages {
        stage('Checkout') {
            steps {
                git branch: 'main', url: "${REPO_URL}"
                sh 'ls -la terraform/ ansible/'
            }
        }

        stage('Check tools') {
            steps {
                sh '''
                    terraform version | head -n 1
                    command -v ansible-playbook || { echo 'NO ansible-playbook'; exit 1; }
                    command -v envsubst || { echo 'NO envsubst'; exit 1; }
                    test -f "$TF_CLI_CONFIG_FILE" || { echo "NO $TF_CLI_CONFIG_FILE (terraform mirror)"; exit 1; }
                '''
            }
        }

        stage('Terraform Init') {
            steps {
                dir("${TF_DIR}") {
                    sh 'terraform init -input=false'
                }
            }
        }

        stage('Terraform Plan') {
            when { expression { !params.DESTROY } }
            steps {
                dir("${TF_DIR}") {
                    sh 'terraform plan -input=false -out=tfplan'
                }
            }
        }

        stage('Terraform Apply') {
            when { expression { !params.DESTROY } }
            steps {
                dir("${TF_DIR}") {
                    sh 'terraform apply -input=false -auto-approve tfplan'
                }
            }
        }

        stage('Ansible build & deploy') {
            when { expression { !params.DESTROY } }
            steps {
                script {
                    dir('terraform') {
                        env.BUILDER_IP  = sh(script: 'terraform output -raw builder_ip',  returnStdout: true).trim()
                        env.DEPLOYER_IP = sh(script: 'terraform output -raw deployer_ip', returnStdout: true).trim()
                        echo "builder=${env.BUILDER_IP} deployer=${env.DEPLOYER_IP}"
                    }
                    dir('ansible') {
                        sh '''
                            envsubst < inventory.ini.j2 > inventory.ini
                            cat inventory.ini
                            ansible-playbook -i inventory.ini playbooks/build.yml
                            ansible-playbook -i inventory.ini playbooks/deploy.yml
                        '''
                    }
                }
            }
        }

        stage('Terraform Destroy') {
            when { expression { params.DESTROY } }
            steps {
                dir("${TF_DIR}") {
                    sh 'terraform destroy -input=false -auto-approve'
                }
            }
        }
    }

    post {
        always {
            dir("${TF_DIR}") {
                sh 'rm -f tfplan || true'
            }
        }
    }
}
