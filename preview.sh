#!/bin/bash

# preview.sh - GitScope 파일 미리보기 모듈

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'
BOLD='\033[1m'

# 환경변수 기본값
PREVIEW_LINES=${GITSCOPE_PREVIEW_LINES:-20}

# 에러 메시지 출력 및 종료
error_exit() {
    echo -e "${RED}오류: $1${NC}" >&2
    exit 1
}

# Git 저장소 확인
[ -d .git ] || error_exit "Git 저장소가 아닙니다"

# 커밋 유효성 검증
validate_commit() {
    git rev-parse --quiet --verify "$1" >/dev/null 2>&1 || error_exit "유효하지 않은 커밋: $1"
}

# 헤더 출력
print_header() {
    echo -e "\n${BOLD}${BLUE}=== $1 ===${NC}\n"
}

# 변경된 파일 목록
show_files() {
    validate_commit "$1"
    print_header "커밋 $1 - 변경된 파일"
    
    git diff-tree --no-commit-id --name-status -r "$1" | while read status file; do
        case "$status" in
            A) echo -e "${GREEN}[+] $file${NC}" ;;
            M) echo -e "${YELLOW}[M] $file${NC}" ;;
            D) echo -e "${RED}[-] $file${NC}" ;;
            *) echo -e "${CYAN}[?] $file${NC}" ;;
        esac
    done
}

# 특정 파일 미리보기
show_file() {
    validate_commit "$1"
    git cat-file -e "$1:$2" 2>/dev/null || error_exit "파일을 찾을 수 없음: $2"
    
    print_header "$2 @ $1"
    git show "$1:$2" | head -n "$PREVIEW_LINES" | nl -ba -w 4 -s '  '
    
    local total=$(git show "$1:$2" | wc -l)
    echo -e "\n${CYAN}($PREVIEW_LINES / $total 줄)${NC}"
}

# Diff 미리보기
show_diff() {
    validate_commit "$1"
    print_header "Diff: $1"
    
    git show --stat "$1"
    echo
    git show --color=always "$1" | head -n "$PREVIEW_LINES"
}

# 사용법
usage() {
    cat << EOF
사용법: preview.sh <command> <commit> [file]

명령어:
  list <commit>        변경된 파일 목록
  file <commit> <file> 특정 파일 내용
  diff <commit>        커밋 diff

예제:
  preview.sh list abc123
  preview.sh file abc123 src/main.c
  preview.sh diff abc123
EOF
    exit 0
}

# 메인
case "$1" in
    list) [ $# -lt 2 ] && error_exit "커밋 해시 필요"; show_files "$2" ;;
    file) [ $# -lt 3 ] && error_exit "커밋과 파일 경로 필요"; show_file "$2" "$3" ;;
    diff) [ $# -lt 2 ] && error_exit "커밋 해시 필요"; show_diff "$2" ;;
    *) usage ;;
esac
