set -euo pipefail
IMAGE=$1
CLUSTER=rp-cloudship-dev-cluster
SERVICE=rp-cloudship-dev-svc

aws ecs describe-task-definition --task-definition rp-cloudship-dev --query taskDefinition |
  jq --arg img "$IMAGE" '.containerDefinitions[0].image = $img
    | del(.taskDefinitionArn, .revision, .status, .requiresAttributes, .compatibilities, .registeredAt, .registeredBy)' > taskdef.json

NEW=$(aws ecs register-task-definition --cli-input-json file://taskdef.json --query taskDefinition.taskDefinitionArn --output text)
aws ecs update-service --cluster $CLUSTER --service $SERVICE --task-definition "$NEW" > /dev/null
aws ecs wait services-stable --cluster $CLUSTER --services $SERVICE

LIVE=$(aws ecs describe-services --cluster $CLUSTER --services $SERVICE --query 'services[0].taskDefinition' --output text)
[ "$LIVE" = "$NEW" ] || { echo "Deployment rolled back"; exit 1; }
echo "Deployed successfully"
