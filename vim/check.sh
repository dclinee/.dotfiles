#!/usr/bin/env bash
# vim/check.sh — Vim / Neovim 环境体检
set -euo pipefail
source "$(dirname "$0")/_common.sh"

check_init

# 1. Vim 本体
if has_vim; then
  check_ok "vim: $(vim --version | head -1)"
else
  check_fail "vim: 未安装"
fi

# 2. ~/.vimrc 软链是否指向仓库
if [[ -L "${HOME}/.vimrc" ]]; then
  if [[ "$(readlink "${HOME}/.vimrc")" == "${VIM_DIR}/.vimrc" ]]; then
    check_ok ".vimrc 软链指向仓库"
  else
    check_warn ".vimrc 软链指向其他位置: $(readlink "${HOME}/.vimrc")"
  fi
elif [[ -f "${HOME}/.vimrc" ]]; then
  check_warn "~/.vimrc 是普通文件而非软链，仓库配置可能未生效"
else
  check_warn ".vimrc 软链不存在"
fi

# 3. 运行时目录（对应 undofile / backup / swap）
missing_dirs=()
for d in undo backup swap; do
  [[ -d "${HOME}/.cache/vim/${d}" ]] || missing_dirs+=("${d}")
done
if [[ ${#missing_dirs[@]} -eq 0 ]]; then
  check_ok "缓存目录完整: ~/.cache/vim/{undo,backup,swap}"
else
  check_warn "缓存目录缺失: ${missing_dirs[*]}（重新执行 ./vim/install.sh）"
fi

# 4. vim-plug（Vim 与 Neovim 的 autoload 路径不同）
if [[ -f "${HOME}/.vim/autoload/plug.vim" ]]; then
  check_ok "vim-plug (Vim): ~/.vim/autoload/plug.vim"
else
  check_fail "vim-plug (Vim) 缺失，插件不会加载（E117: Unknown function: plug#begin）"
fi

# 5. Neovim 相关：本体 / 入口包装 / Lua 模块 / vim-plug 路径
if has_cmd nvim; then
  check_ok "nvim: $(nvim --version | head -1)"

  if [[ -f "${HOME}/.local/share/nvim/site/autoload/plug.vim" ]]; then
    check_ok "vim-plug (Neovim): ~/.local/share/nvim/site/autoload/plug.vim"
  else
    check_fail "vim-plug (Neovim) 缺失，Neovim 会报 E117"
  fi

  if [[ -f "${HOME}/.config/nvim/init.lua" ]]; then
    check_fail "~/.config/nvim/init.lua 与 init.vim 冲突，只应保留 init.vim"
  elif [[ -f "${HOME}/.config/nvim/init.vim" ]]; then
    check_ok "Neovim 入口: ~/.config/nvim/init.vim"
  else
    check_warn "Neovim 入口包装缺失（重新执行 ./vim/install.sh）"
  fi

  # Lua 模块只在 require 层面验证可加载性，不触发 setup / 插件安装
  if [[ -d "${VIM_DIR}/lua/dotfiles_modules" ]]; then
    if nvim --headless -u NONE \
      -c "execute 'set runtimepath^=' . fnameescape('${VIM_DIR}')" \
      -c 'lua require("dotfiles_modules")' \
      -c 'qa' > /dev/null 2>&1; then
      check_ok "Lua 模块可加载: dotfiles_modules"
    else
      check_fail "Lua 模块加载失败（module 'dotfiles_modules' not found 或语法错误）"
    fi
  else
    check_skip "未找到 lua/dotfiles_modules，跳过 Lua 模块检查"
  fi
else
  check_skip "未安装 Neovim，跳过 nvim 相关检查"
fi

# 6. ftplugin 覆盖（与 README 缩进规范表对应）
# markdown 放在 after/ftplugin/：系统自带 ftplugin 会 setlocal shiftwidth=4
missing_ft=()
for ft in python javascript go rust make yaml; do
  [[ -f "${VIM_DIR}/ftplugin/${ft}.vim" ]] || missing_ft+=("${ft}")
done
[[ -f "${VIM_DIR}/after/ftplugin/markdown.vim" ]] || missing_ft+=("markdown")
if [[ ${#missing_ft[@]} -eq 0 ]]; then
  check_ok "ftplugin 覆盖完整: 7 种文件类型"
else
  check_warn "ftplugin 缺失: ${missing_ft[*]}"
fi

check_summary
