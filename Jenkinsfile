pipeline {
    agent any

    options {
        disableConcurrentBuilds()
        skipDefaultCheckout()
    }

    triggers {
        pollSCM('H/2 * * * *')
    }

    environment {
        DOCKER_CLI = 'docker'
        IMAGE_NAME = 'iot-monitoring-dashboard'
        CONTAINER_NAME = 'iot-dashboard'
        HOST_PORT = '5003'
        DOCKER_NETWORK = 'iot-ci'
        MQTT_BROKER = '192.168.232.253'
        MQTT_PORT = '1883'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Test') {
            steps {
                sh '''
                    "$DOCKER_CLI" build \
                      --target test \
                      -t "$IMAGE_NAME:test-$BUILD_NUMBER" .
                '''
            }
        }

        stage('Build') {
            steps {
                sh '''
                    "$DOCKER_CLI" build \
                      -t "$IMAGE_NAME:$BUILD_NUMBER" .
                '''
            }
        }

        stage('Deploy') {
            steps {
                sh '''
                    "$DOCKER_CLI" rm -f "$CONTAINER_NAME" || true

                    "$DOCKER_CLI" run -d \
                      --name "$CONTAINER_NAME" \
                      --network "$DOCKER_NETWORK" \
                      -p "127.0.0.1:$HOST_PORT:5000" \
                      -e "MQTT_BROKER=$MQTT_BROKER" \
                      -e "MQTT_PORT=$MQTT_PORT" \
                      --restart unless-stopped \
                      "$IMAGE_NAME:$BUILD_NUMBER"
                '''
            }
        }

        stage('Verify') {
            steps {
                sh '''
                    sleep 3

                    curl --fail \
                      --retry 10 \
                      --retry-delay 2 \
                      --retry-all-errors \
                      --connect-timeout 5 \
                      --max-time 10 \
                      "http://$CONTAINER_NAME:5000/health"

                    curl --fail \
                      --retry 5 \
                      --retry-delay 2 \
                      --retry-all-errors \
                      --connect-timeout 5 \
                      --max-time 10 \
                      "http://$CONTAINER_NAME:5000/api/sensors"
                '''
            }
        }
    }

    post {
        success {
            echo 'IoT Monitoring Dashboard deployed successfully.'
        }

        failure {
            echo 'Pipeline failed. Check console output.'

            sh '''
                "$DOCKER_CLI" ps -a --filter "name=$CONTAINER_NAME" || true
                "$DOCKER_CLI" logs --tail 50 "$CONTAINER_NAME" || true
            '''
        }
    }
}
