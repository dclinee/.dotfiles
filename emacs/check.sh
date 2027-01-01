#!/usr/bin/env bash
# emacs/check.sh — Emacs 环境体检
set -euo pipefail
source "$(dirname "$0")/_common.sh"

check_init

# 1. Emacs 本体
if has_emacs; then
  check_ok "emacs: $(emacs --version | head -1)"
else
  check_fail "emacs: 未安装"
fi

# 2. 配置目录（探测顺序与 install.sh 保持一致：XDG 优先，回退传统路径）
emacs_config_dir=""
if [[ -d "${HOME}/.config/emacs" ]]; then
  emacs_config_dir="${HOME}/.config/emacs"
elif [[ -d "${HOME}/.emacs.d" ]]; then
  emacs_config_dir="${HOME}/.emacs.d"
fi

if [[ -n "${emacs_config_dir}" ]]; then
  check_ok "配置目录: ${emacs_config_dir}"
else
  check_fail "配置目录不存在（~/.config/emacs 或 ~/.emacs.d）"
fi

# 3. 软链是否指向仓库
if [[ -n "${emacs_config_dir}" ]]; then
  configs=(
    "${emacs_config_dir}/init.el|${EMACS_DIR}/init.el"
    "${emacs_config_dir}/early-init.el|${EMACS_DIR}/early-init.el"
    "${emacs_config_dir}/lisp|${EMACS_DIR}/lisp"
    "${emacs_config_dir}/site-lisp|${EMACS_DIR}/site-lisp"
  )
  check_symlinks "${configs[@]}"
fi

# 4. 仓库侧配置文件完整性
if [[ -f "${EMACS_DIR}/init.el" ]]; then
  check_ok "仓库 init.el 存在"
else
  check_fail "仓库 init.el 缺失"
fi

module_count=$(find "${EMACS_DIR}/lisp" -maxdepth 1 -name 'init-*.el' 2>/dev/null | wc -l | tr -d ' ')
if [[ "${module_count}" -gt 0 ]]; then
  check_ok "lisp 模块: ${module_count} 个 init-*.el"
else
  check_fail "lisp/ 下未找到 init-*.el"
fi

check_summary
