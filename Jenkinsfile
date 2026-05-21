pipeline {
    agent any

    environment {
        DOCKER_REGISTRY = credentials('docker-registry-credentials')
        DOCKER_IMAGE = 'financial-health-calculator'
        DOCKER_HUB_REPO = 'fabioagc/financial-health-calculator'
        RECIPIENT_EMAIL = credentials('recipient-email')
        SMTP_SERVER = 'smtp.gmail.com'
        SMTP_PORT = '587'
        SENDER_EMAIL = credentials('sender-email')
        SENDER_PASSWORD = credentials('sender-password')
        JENKINS_BUILD_STATUS = 'UNKNOWN'
        ARTIFACTS_DIR = 'artifacts'
        REPORTS_DIR = 'reports'
    }

    options {
        buildDiscarder(logRotator(numToKeepStr: '10'))
        timestamps()
        timeout(time: 1, unit: 'HOURS')
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
                script {
                    echo "Building branch: ${env.GIT_BRANCH}"
                    echo "Build number: ${env.BUILD_NUMBER}"
                }
            }
        }

        stage('Setup') {
            steps {
                script {
                    echo "========== SETUP STAGE =========="
                    // Create directories for artifacts
                    sh 'mkdir -p ${ARTIFACTS_DIR} ${REPORTS_DIR}'

                    // Display environment info
                    sh 'python --version'
                    sh 'node --version'
                    sh 'npm --version'
                    sh 'docker --version'
                }
            }
        }

        stage('Install Dependencies') {
            steps {
                script {
                    echo "========== INSTALLING DEPENDENCIES =========="

                    // Install Python dependencies
                    dir('server') {
                        sh '''
                            python -m venv venv || true
                            . venv/bin/activate || true
                            pip install --upgrade pip
                            pip install -r requirements.txt
                            pip install pytest pytest-asyncio pytest-cov
                        '''
                    }

                    // Install Node dependencies
                    dir('client') {
                        sh 'npm ci'
                    }
                }
            }
        }

        stage('Test Backend') {
            steps {
                script {
                    echo "========== EXECUTING BACKEND TESTS =========="
                    dir('server') {
                        sh '''
                            . venv/bin/activate || true

                            # Run pytest with coverage
                            pytest tests/ \
                                --tb=short \
                                --junit-xml=../reports/junit-backend.xml \
                                --cov=. \
                                --cov-report=xml:../reports/coverage.xml \
                                --cov-report=html:../reports/coverage-report \
                                --cov-report=term || true
                        '''
                    }
                }
            }
        }

        stage('Test Frontend') {
            steps {
                script {
                    echo "========== EXECUTING FRONTEND BUILD =========="
                    dir('client') {
                        sh '''
                            npm run build
                        '''
                    }
                }
            }
        }

        stage('Build Application') {
            steps {
                script {
                    echo "========== BUILD/PACKAGING STAGE =========="

                    // Build Docker image
                    sh '''
                        docker build -t ${DOCKER_IMAGE}:${BUILD_NUMBER} .
                        docker build -t ${DOCKER_IMAGE}:latest .

                        echo "Docker image built successfully"
                        docker images | grep ${DOCKER_IMAGE}
                    '''

                    // Create package archive
                    sh '''
                        tar -czf ${ARTIFACTS_DIR}/application-${BUILD_NUMBER}.tar.gz \
                            server/ client/ Dockerfile requirements.txt send_email.py \
                            --exclude='server/venv' \
                            --exclude='client/node_modules' \
                            --exclude='client/dist' \
                            --exclude='.git'

                        echo "Package created: ${ARTIFACTS_DIR}/application-${BUILD_NUMBER}.tar.gz"
                        ls -lh ${ARTIFACTS_DIR}/
                    '''
                }
            }
        }

        stage('Archive Artifacts') {
            steps {
                script {
                    echo "========== ARCHIVING ARTIFACTS =========="

                    // Copy test reports
                    sh '''
                        if [ -d "reports" ]; then
                            cp -r reports/* ${ARTIFACTS_DIR}/ || true
                        fi

                        # List artifacts
                        echo "Artifacts created:"
                        ls -lh ${ARTIFACTS_DIR}/
                    '''
                }
            }
        }

        stage('Send Notification') {
            when {
                expression { currentBuild.result == null || currentBuild.result == 'SUCCESS' }
            }
            steps {
                script {
                    echo "========== SENDING SUCCESS NOTIFICATION =========="

                    sh '''
                        export JENKINS_BUILD_STATUS="SUCCESS"
                        export JENKINS_BUILD_NUMBER="${BUILD_NUMBER}"
                        export JENKINS_BUILD_URL="${BUILD_URL}"
                        export JENKINS_JOB_NAME="${JOB_NAME}"
                        export RECIPIENT_EMAIL="${RECIPIENT_EMAIL}"
                        export SENDER_EMAIL="${SENDER_EMAIL}"
                        export SENDER_PASSWORD="${SENDER_PASSWORD}"
                        export SMTP_SERVER="${SMTP_SERVER}"
                        export SMTP_PORT="${SMTP_PORT}"

                        python send_email.py
                    '''
                }
            }
        }
    }

    post {
        always {
            script {
                echo "========== POST BUILD ACTIONS =========="

                // Archive all reports
                archiveArtifacts artifacts: '${ARTIFACTS_DIR}/**/*', allowEmptyArchive: true

                // Publish JUnit results if they exist
                junit testResults: 'reports/**/*.xml', allowEmptyResults: true

                // Publish coverage if available
                publishHTML([
                    reportDir: 'reports/coverage-report',
                    reportFiles: 'index.html',
                    reportName: 'Coverage Report',
                    keepAll: true
                ])
            }
        }

        failure {
            script {
                echo "========== SENDING FAILURE NOTIFICATION =========="

                sh '''
                    export JENKINS_BUILD_STATUS="FAILURE"
                    export JENKINS_BUILD_NUMBER="${BUILD_NUMBER}"
                    export JENKINS_BUILD_URL="${BUILD_URL}"
                    export JENKINS_JOB_NAME="${JOB_NAME}"
                    export RECIPIENT_EMAIL="${RECIPIENT_EMAIL}"
                    export SENDER_EMAIL="${SENDER_EMAIL}"
                    export SENDER_PASSWORD="${SENDER_PASSWORD}"
                    export SMTP_SERVER="${SMTP_SERVER}"
                    export SMTP_PORT="${SMTP_PORT}"

                    python send_email.py
                '''
            }
        }

        cleanup {
            script {
                echo "========== CLEANUP =========="

                // Clean up Docker images
                sh '''
                    docker system prune -f || true
                '''
            }
        }
    }
}
