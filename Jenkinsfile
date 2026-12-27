pipeline {
  agent { label 'fa23-bse-002-linux' }

  options {
    timestamps()
    disableConcurrentBuilds()
  }

  triggers { githubPush() }

  environment {
    IMAGE         = "assignment-portal:${BUILD_NUMBER}"
    PORTAL_IMAGE  = "assignment-portal:${BUILD_NUMBER}"
    TEST_RUN      = "portal-test-run-${BUILD_NUMBER}"
    TEST_COMPOSE  = "portal-test-compose-${BUILD_NUMBER}"
  }

  stages {
    stage('Docker Check') {
      steps {
        sh 'docker version'
        sh 'docker compose version'
      }
    }

    stage('Build') {
      steps {
        sh 'rm -rf reports && mkdir reports'
        sh 'docker build -t "$IMAGE" .'
        sh 'docker tag "$IMAGE" "assignment-portal:$GIT_COMMIT"'
      }
    }

    stage('Test with Docker') {
      steps {
        sh '''
          docker run --name "$TEST_RUN" "$IMAGE" \
            npm run test:ci
        '''
      }
      post {
        always {
          sh '''
            docker cp "$TEST_RUN:/app/reports/junit.xml" \
              reports/docker.xml || true
            docker rm -f "$TEST_RUN" || true
          '''
        }
      }
    }

    stage('Test with Compose') {
      steps {
        sh 'docker compose run -T --name "$TEST_COMPOSE" test'
      }
      post {
        always {
          sh '''
            docker cp "$TEST_COMPOSE:/app/reports/junit.xml" \
              reports/compose.xml || true
            docker rm -f "$TEST_COMPOSE" || true
          '''
        }
      }
    }

    stage('Push Image') {
      steps {
        withCredentials([usernamePassword(
            credentialsId: 'dockerhub-creds',
            usernameVariable: 'DH_USER',
            passwordVariable: 'DH_TOKEN')]) {
          sh '''
            export DOCKER_CONFIG="$WORKSPACE/.docker-login"
            REMOTE="$DH_USER/assignment-portal:$GIT_COMMIT"
            echo "$DH_TOKEN" |
              docker login -u "$DH_USER" --password-stdin
            docker tag "$IMAGE" "$REMOTE"
            docker push "$REMOTE"
            docker logout
          '''
        }
      }
    }

    stage('Deploy') {
      steps {
        sh 'docker compose up -d --no-build portal'
      }
    }

    stage('Health Check') {
      steps {
        sh '''
          ID=$(docker compose ps -q portal)
          for i in $(seq 1 30); do
            STATE=$(docker inspect -f \
              '{{.State.Health.Status}}' "$ID")
            echo "Attempt $i: $STATE"
            [ "$STATE" = healthy ] && break
            sleep 3
          done
          [ "$STATE" = healthy ]
          curl -fsS http://host.docker.internal:5000/health
        '''
      }
    }
  }

  post {
    always {
      junit testResults: 'reports/*.xml',
            allowEmptyResults: true
      sh 'rm -rf "$WORKSPACE/.docker-login"'
    }
  }
}
