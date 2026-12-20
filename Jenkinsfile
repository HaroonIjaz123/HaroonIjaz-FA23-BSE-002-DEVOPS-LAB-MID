pipeline {
    agent { label 'fa23-bse-002-linux' }

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    triggers {
        // Check GitHub for new commits every 2 minutes
        pollSCM('H/2 * * * *')
    }

    environment {
        RECEIVER_URL = 'http://host.docker.internal:5001/report'
        REPORT_TOKEN = credentials('fa23-bse-002-report-token')
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
                sh 'git log -1 --pretty="Commit: %h | Author: %an | Message: %s"'
            }
        }
        stage('Environment Check') {
            steps {
                echo "Job name    : ${env.JOB_NAME}"
                echo "Build number: ${env.BUILD_NUMBER}"
                echo "Agent name  : ${env.NODE_NAME}"
                sh 'hostname && whoami && node --version && npm --version && pwd'
            }
        }
        stage('Install Dependencies') {
            steps {
                sh 'npm ci'
            }
        }
        stage('Test') {
            steps {
                // A failing test marks the build FAILED but lets later stages run
                catchError(buildResult: 'FAILURE', stageResult: 'FAILURE') {
                    sh '''#!/bin/bash
set -o pipefail
npm test 2>&1 | tee test-output.txt
'''
                }
            }
        }
        stage('Generate Report') {
            steps {
                sh '''
npm run build-report
cat test-report.json
'''
            }
        }
        stage('Archive Artifacts') {
            steps {
                archiveArtifacts artifacts: 'test-output.txt, test-report.json', allowEmptyArchive: true, fingerprint: true
            }
        }
        stage('Send Report') {
            steps {
                sh 'npm run send-report'
            }
        }
    }
}