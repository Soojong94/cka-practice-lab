#!/bin/bash
# Problem 001: PV/PVC 생성 및 Pod 마운트
# Domain: Storage
# 이 스크립트는 문제 풀이를 위한 사전 환경을 구성합니다.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../../shared/common.sh"

NAMESPACE="cka-q001"

# 1. 클러스터 연결 확인
check_cluster

# 2. 네임스페이스 초기화
init_namespace "$NAMESPACE"

# 3. 문제에 필요한 리소스 생성
# 이미 동작 중인 웹 서버 Pod (볼륨 마운트 없이)
kubectl apply -n "$NAMESPACE" -f - <<EOF || fail_with_cleanup "$NAMESPACE" "리소스 생성 실패"
apiVersion: apps/v1
kind: Deployment
metadata:
  name: safari
  labels:
    app: safari
spec:
  replicas: 1
  selector:
    matchLabels:
      app: safari
  template:
    metadata:
      labels:
        app: safari
    spec:
      containers:
      - name: httpd
        image: httpd:2-alpine
        ports:
        - containerPort: 80
EOF

# 4. 리소스 Ready 대기
#    처음 실행하는 PC는 httpd 이미지를 내려받느라 1분 이상 걸릴 수 있음
echo -e "${YELLOW}[INFO] safari Pod 준비 대기 중 (처음 실행이면 이미지 다운로드로 1~2분 걸릴 수 있음)...${NC}"
if ! kubectl -n "$NAMESPACE" wait --for=condition=Available deployment/safari --timeout=180s >/dev/null 2>&1; then
  echo -e "${YELLOW}[INFO] safari Pod가 아직 준비되지 않았습니다. 문제 풀이는 그대로 진행해도 됩니다.${NC}"
  echo "  - 이미지 다운로드 중이면 잠시 후 Running이 됩니다: kubectl -n $NAMESPACE get pods"
  echo "  - ImagePullBackOff/ErrImagePull이면 인터넷(프록시) 연결이나 Docker Hub 접속을 확인하세요."
  kubectl -n "$NAMESPACE" get pods 2>/dev/null
fi

# 5. 완료 메시지
print_setup_complete "$NAMESPACE" "problems/001"
