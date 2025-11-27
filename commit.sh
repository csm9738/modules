#!/bin/bash

# commit.sh - GitScope 커밋 규칙 추천 모듈

# 색상 정의
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'
BOLD='\033[1m'

# 커밋 타입 정의 (환경변수에서 가져오거나 기본값 사용)
COMMIT_TYPES=${GITSCOPE_COMMIT_TYPES:-"feat:새로운 기능,fix:버그 수정,docs:문서 수정,style:코드 포맷팅,refactor:코드 리팩토링,test:테스트 추가,chore:기타 작업"}

# Git 저장소 확인
[ -d .git ] || { echo "Git 저장소가 아닙니다" >&2; exit 1; }

# 커밋 타입 목록 출력
show_types() {
    echo -e "\n${BOLD}${BLUE}=== 커밋 타입 선택 ===${NC}\n"
    
    local i=1
    IFS=',' read -ra TYPES <<< "$COMMIT_TYPES"
    for type in "${TYPES[@]}"; do
        IFS=':' read -r prefix desc <<< "$type"
        printf "${CYAN}%d)${NC} ${GREEN}%-12s${NC} %s\n" "$i" "$prefix" "$desc"
        ((i++))
    done
    echo
}

# 변경된 파일 표시
show_status() {
    echo -e "${BOLD}${YELLOW}변경된 파일:${NC}"
    git status --short
    echo
}

# 대화형 커밋
interactive_commit() {
    # 변경사항 확인
    if git diff --cached --quiet; then
        echo "스테이징된 파일이 없습니다."
        echo -e "${YELLOW}git add 를 먼저 실행하세요${NC}"
        exit 1
    fi
    
    # 변경된 파일 표시
    show_status
    
    # 커밋 타입 선택
    show_types
    read -p "타입 번호를 선택하세요 (1-${#TYPES[@]}): " choice
    
    # 선택 검증
    if [[ ! "$choice" =~ ^[0-9]+$ ]] || [ "$choice" -lt 1 ] || [ "$choice" -gt "${#TYPES[@]}" ]; then
        echo "잘못된 선택입니다"
        exit 1
    fi
    
    # 선택된 타입 가져오기
    local selected_type="${TYPES[$((choice-1))]}"
    IFS=':' read -r prefix desc <<< "$selected_type"
    
    # 커밋 메시지 입력
    echo -e "\n${BOLD}선택된 타입:${NC} ${GREEN}$prefix${NC} - $desc"
    read -p "커밋 메시지를 입력하세요: " message
    
    if [ -z "$message" ]; then
        echo "커밋 메시지가 비어있습니다"
        exit 1
    fi
    
    # 커밋 실행
    local full_message="$prefix: $message"
    echo -e "\n${CYAN}커밋 메시지:${NC} $full_message"
    read -p "커밋하시겠습니까? (y/n): " confirm
    
    if [[ "$confirm" =~ ^[Yy]$ ]]; then
        git commit -m "$full_message"
        echo -e "${GREEN}✓ 커밋 완료!${NC}"
    else
        echo "커밋이 취소되었습니다"
    fi
}

# 빠른 커밋 (타입과 메시지를 인자로 받음)
quick_commit() {
    local type="$1"
    local message="$2"
    
    # 스테이징 확인
    if git diff --cached --quiet; then
        echo "스테이징된 파일이 없습니다."
        exit 1
    fi
    
    # 커밋 실행
    git commit -m "$type: $message"
    echo -e "${GREEN}✓ 커밋 완료!${NC}"
}

# 커밋 규칙 표시
show_convention() {
    echo -e "\n${BOLD}${BLUE}=== GitScope 커밋 컨벤션 ===${NC}\n"
    
    IFS=',' read -ra TYPES <<< "$COMMIT_TYPES"
    for type in "${TYPES[@]}"; do
        IFS=':' read -r prefix desc <<< "$type"
        printf "${GREEN}%-12s${NC} %s\n" "$prefix:" "$desc"
    done
    
    echo -e "\n${BOLD}사용 예시:${NC}"
    echo "  feat: 사용자 로그인 기능 추가"
    echo "  fix: 비밀번호 검증 버그 수정"
    echo "  docs: README 업데이트"
    echo
}

# 사용법
usage() {
    cat << EOF
사용법: commit.sh [command] [options]

명령어:
  (없음)              대화형 커밋 (권장)
  quick <type> <msg>  빠른 커밋
  convention          커밋 규칙 보기

예제:
  commit.sh
  commit.sh quick feat "로그인 기능 추가"
  commit.sh convention

환경변수:
  GITSCOPE_COMMIT_TYPES  커밋 타입 설정 (기본값 제공)
EOF
    exit 0
}

# 메인
case "$1" in
    quick)
        [ $# -lt 3 ] && { echo "사용법: commit.sh quick <type> <message>" >&2; exit 1; }
        quick_commit "$2" "$3"
        ;;
    convention|conv)
        show_convention
        ;;
    -h|--help)
        usage
        ;;
    "")
        interactive_commit
        ;;
    *)
        echo "알 수 없는 명령어: $1"
        usage
        ;;
esac