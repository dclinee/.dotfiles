#!/usr/bin/env bash
# editorconfig/check.sh — EditorConfig 环境体检
set -euo pipefail
source "$(dirname "$0")/_common.sh"

check_init

# 1. 仓库源文件
if [[ -f "${DOTFILES_ROOT}/.editorconfig" ]]; then
  check_ok "仓库 .editorconfig 存在"
else
  check_fail "仓库 .editorconfig 缺失"
fi

# 2. ~/.editorconfig 软链
configs=("${HOME}/.editorconfig|${DOTFILES_ROOT}/.editorconfig")
check_symlinks "${configs[@]}"

# 3. 根标记（缺失时编辑器会继续向上查找父目录配置）
if grep -q '^root *= *true' "${DOTFILES_ROOT}/.editorconfig" 2>/dev/null; then
  check_ok "包含 root = true"
else
  check_warn "缺少 root = true（编辑器可能继续向上查找配置）"
fi

check_summary
