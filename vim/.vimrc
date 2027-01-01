" ===================================
" Vim 配置主入口
" ===================================

" 设置 cmdheight=2 防止第三方插件错误阻塞启动
" 这是 LazyVim 风格的设置
set cmdheight=2

" 基础配置目录：按本文件真实位置（软链解析后）推导，避免硬编码家目录布局；
" 若 .vimrc 不是软链（例如被手工复制），回退到默认仓库位置
let g:dotfiles_vim_dir = fnamemodify(resolve(expand('<sfile>:p')), ':h')
if !isdirectory(g:dotfiles_vim_dir . '/core')
  let g:dotfiles_vim_dir = expand('~/.dotfiles/vim')
endif

" 将 dotfiles/vim 与其 after/ 加入 runtimepath：
" - 前者让 ftplugin/ 等子目录生效
" - 后者置于 rtp 末尾，保证 after/ftplugin 能覆盖系统自带的同名 ftplugin
let &runtimepath = g:dotfiles_vim_dir . ',' . &runtimepath . ',' . g:dotfiles_vim_dir . '/after'

" 先加载插件配置（确保插件在核心配置之前加载）
if filereadable(g:dotfiles_vim_dir . '/plugins/plugins.vim')
  execute 'source ' . fnameescape(g:dotfiles_vim_dir . '/plugins/plugins.vim')
endif

" 加载核心配置
for f in sort(split(glob(g:dotfiles_vim_dir . '/core/*.vim'), '\n'))
  execute 'source' f
endfor

" 加载平台特定配置
if has('macunix')
  let s:platform_file = 'macos.vim'
elseif has('win32')
  let s:platform_file = 'windows.vim'
else
  let s:platform_file = 'linux.vim'
endif
if filereadable(g:dotfiles_vim_dir . '/platform/' . s:platform_file)
  execute 'source ' . fnameescape(g:dotfiles_vim_dir . '/platform/' . s:platform_file)
endif

" ===================================
" 加载本地自定义配置（不会被仓库覆盖）
" 若要禁用 Lua 模块或切换插件管理器，在此文件中提前设置变量：
"   let g:dotfiles_enable_lua_modules = 0  " 完全禁用 Neovim Lua 叠加层
"   let g:dotfiles_use_lazy_nvim    = 1  " 启用 lazy.nvim 管理 plugins/*.lua（默认继续使用 vim-plug）
"   let g:dotfiles_lsp_provider     = 'nvim'  " 切换到 nvim-lspconfig（默认 coc.nvim）
" ===================================
if filereadable(expand('~/.vimrc.local'))
  source ~/.vimrc.local
endif

" ===================================
" Neovim Lua 模块（LazyVim 风格叠加层，零破坏性可选加载）
" - 仅 Neovim (has('nvim')) 下加载
" - 通过 let g:dotfiles_enable_lua_modules = 0 一键完全禁用
" - 现有 Vimscript 配置 (core/plugins/ftplugin/platform) 完全不受影响
" ===================================
if !exists('g:dotfiles_enable_lua_modules')
  let g:dotfiles_enable_lua_modules = 1
endif
if g:dotfiles_enable_lua_modules != 0 && has('nvim') && isdirectory(g:dotfiles_vim_dir . '/lua')
  try
    " 注：&runtimepath 已在 L13 将 g:dotfiles_vim_dir 加入；lua/ 子目录在其下，Neovim 会按标准查找 lua/ 子目录，无需重复插入
    lua << EOF
      local ok, err = pcall(function()
        local m = require('dotfiles_modules')
        if m and type(m.setup) == 'function' then
          m.setup()
        end
      end)
      if not ok then
        vim.schedule(function()
          vim.notify(
            '[dotfiles] Lua 模块加载失败（已安全跳过）: ' .. tostring(err) ..
            '\n在 ~/.vimrc.local 中设置 let g:dotfiles_enable_lua_modules = 0 可关闭',
            vim.log.levels.WARN,
            { title = 'dotfiles_modules' }
          )
        end)
      end
EOF
  catch
    " 任何异常都不阻塞启动（保持 Vim 9 + 旧环境兼容）
    echohl WarningMsg
    echom '[dotfiles] Lua 模块初始化异常，已安全跳过（不受影响）'
    echohl None
  endtry
endif
