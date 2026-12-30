#!/usr/bin/env bash

# ======================
# Wezterm 配置安装器
# ======================

set -euo pipefail
LOG_FILE="/tmp/dotfiles_wezterm_install_$(date +%Y%m%d_%H%M%S).log"

# 加载模块公共库
source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

# 开始安装
echo_title "Wezterm 配置安装器"
printf '安装日志将保存到: %s\n' "${LOG_FILE}"

# 创建必要的目录
echo_step "创建必要目录..."
if is_dry_run; then
  echo_detail "[dry-run] 跳过目录创建"
else
  mkdir -p "${WEZTERM_DIR}/core" "${WEZTERM_DIR}/platform" 2>/dev/null
  echo_success "目录创建完成"
fi

# 检查 Wezterm 是否安装
check_wezterm_install() {
  if ! command -v wezterm > /dev/null; then
    echo_warning "Wezterm 未安装，将只创建配置链接"
    echo_warning "请手动安装 Wezterm:"
    echo_warning "  Linux: sudo apt install wezterm / sudo dnf install wezterm"
    echo_warning "  macOS: brew install --cask wezterm"
    echo_warning "  Windows: winget install WezTerm.WezTerm"
    return 1
  else
    echo_success "Wezterm 已安装: $(wezterm --version)"
    return 0
  fi
}

# 创建配置链接
create_wezterm_link() {
  echo_step "创建 Wezterm 配置链接..."

  local link_path="${HOME}/.wezterm.lua"
  local target_path="${WEZTERM_DIR}/wezterm.lua"

  if is_dry_run; then
    echo_detail "[dry-run] 将链接: ${link_path} → ${target_path}"
    return 0
  fi

  # safe_symlink 统一处理：正确链接跳过、旧文件/错误链接备份重建
  safe_symlink "${target_path}" "${link_path}"

  # 验证链接
  echo_step "验证配置链接..."
  ls -la "${link_path}"
}

# 主安装流程
main() {
  # 检查 Wezterm 安装（即使未安装也继续创建配置链接）
  check_wezterm_install || true

  # 创建配置链接
  create_wezterm_link

  echo_title "安装完成"
  printf "${GREEN}${CHECK} ${BOLD}Wezterm 配置安装完成！${RESET}\n"
  printf "${BOLD}${YELLOW}${ARROW} 配置文件位置:${RESET} %s/wezterm.lua\n" "${WEZTERM_DIR}"
  printf "${BOLD}${YELLOW}${ARROW} 链接位置:${RESET} %s/.wezterm.lua\n" "${HOME}"
  printf "${BOLD}${YELLOW}${ARROW} 启动 Wezterm:${RESET} wezterm\n"
  echo_separator
}

# 执行主流程
main