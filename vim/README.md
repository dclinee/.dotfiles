# Vim 模块

Vim 9+ 兼容的模块化配置，聚焦轻量级体验和多语言开发。

## Neovim Lua 模块（LazyVim 风格叠加层）

项目额外提供了基于 **LazyVim 框架设计理念** 的 Neovim Lua 模块（`vim/lua/`），
作为可选增强层无缝叠加在 Vimscript 基础配置之上。

- **零破坏性**：不修改任何 Vimscript 文件
- **可一键关闭**：`~/.vimrc.local` 中 `let g:dotfiles_enable_lua_modules = 0`
- **可切换插件管理**：`g:dotfiles_use_lazy_nvim = 1` 启用 lazy.nvim
- **完整文档**：见 [lua/dotfiles_modules/](https://github.com/dclinee/.dotfiles/tree/main/vim/lua/dotfiles_modules) 目录与 [lua/user/README.md](https://github.com/dclinee/.dotfiles/blob/main/vim/lua/user/README.md)

## 目录结构

```
vim/
├── .vimrc                # 主入口（按排序加载子模块）
├── install.sh            # Vim 安装脚本
├── core/                 # 核心配置
│   ├── 00_basic.vim      # 基础选项（缩进、换行、备份）
│   └── 01_keybindings.vim # 快捷键绑定
├── plugins/
│   └── plugins.vim       # 插件定义（vim-plug）
├── ftplugin/             # 文件类型专属配置
│   ├── python.vim        # Python (4 空格缩进)
│   ├── javascript.vim    # JS/TS (2 空格缩进)
│   ├── go.vim            # Go (tabs + 4 空格显示宽)
│   ├── rust.vim          # Rust (4 空格缩进)
│   ├── yaml.vim          # YAML (2 空格缩进)
│   └── make.vim          # Makefile (tabs)
├── after/ftplugin/       # 最后加载，用于覆盖系统自带 ftplugin
│   └── markdown.vim      # Markdown (2 空格 + 80 列折行)
├── platform/             # 平台特定配置
│   ├── linux.vim         # Linux 专属（剪贴板、字体）
│   ├── macos.vim         # macOS 专属（剪贴板：macos_clipboard）
│   └── windows.vim       # Windows 专属（编码兼容、字体）
└── lua/                  # Neovim Lua 模块（LazyVim 风格叠加层）
    ├── dotfiles_modules/  # 配置层 (options/keymaps/autocmds) + 插件 spec
    └── user/              # 用户自定义扩展（不入库）
```

## Vim 9+ 兼容性

| 问题 | 处理方式 |
|------|----------|
| `\` 行连续语法 | 统一使用单行或替代方式，避免反斜杠 |
| colorscheme 缺失 | 使用 `silent! colorscheme` 不阻塞启动 |
| 插件安装静默 | 输出重定向到 `/dev/null`，超时 30s |
| 文件加载顺序 | 按字母/数字排序，避免依赖问题 |

## 缩进规范

| 文件类型 | 缩进方式 | 缩进宽度 |
|----------|----------|----------|
| Python | 空格 | 4 |
| Rust | 空格 | 4 |
| JavaScript | 空格 | 2 |
| TypeScript | 空格 | 2 |
| Go | Tab | 4 空格显示 |
| Makefile | Tab | 8 空格显示 |
| Shell | 空格 | 4 |
| YAML | 空格 | 2 |
| Markdown | 空格 | 2 |

> 上表由 `ftplugin/*.vim` 实现（python / javascript / go / rust / make / yaml）；
> markdown 放在 `after/ftplugin/`（系统自带的 markdown ftplugin 会把 shiftwidth 设回 4）。
> 未单列的类型沿用全局默认（4 空格 + `expandtab`，`textwidth=0` 不硬换行）。

## 核心特性

### 📦 插件管理（vim-plug）

```vim
call plug#begin('~/.vim/plugged')
" 配色
Plug 'morhetz/gruvbox'
" 注释
Plug 'preservim/nerdcommenter'
" 补全
Plug 'neoclide/coc.nvim', {'branch': 'release'}
" Git 集成
Plug 'tpope/vim-fugitive'
" 文件浏览器
Plug 'preservim/nerdtree'
call plug#end()
```

### ⌨️ 快捷键

Leader 是 `<Space>`，`,` 是本地 Leader（`maplocalleader`）。完整分组见 [MODULES.md](MODULES.md)。

| 快捷键 | 功能 |
|--------|------|
| `<Space>` / `,` | Leader / 本地 Leader |
| `<Space>fs` / `<Space>fS` | 保存当前文件 / 保存全部 |
| `<Space>ff` | 文件搜索（fzf 可用时 `:Files`，否则原生 `:find`） |
| `<Space>sg` | 全文搜索（fzf + ripgrep 可用时 `:Rg`，否则 vimgrep） |
| `<Space>bn` / `<Space>bp` | 下一个 / 上一个 Buffer |
| `<Space>n` / `<Space>pt` | 切换 NERDTree |
| `<Space>cc` / `<Space>cu` | 注释 / 反注释（nerdcommenter 默认映射，随 Leader） |
| `Ctrl-h/j/k/l` | 移动到左/下/上/右窗口 |
| `%%` | 命令行中展开当前文件路径（Vim 内置行为） |

### 🎨 配色

- 优先 `tokyonight-vim`，未安装时回退 `gruvbox`
- 自动降级: 两者都不可用时 `colorscheme default`，不阻塞启动

### 🔤 搜索优化

- 搜索默认忽略大小写 (`ignorecase smartcase`)
- 输入大写字符时自动改为精确匹配
- 搜索结果高亮，取消搜索后自动清除

## 安装

```bash
cd ~/.dotfiles
./vim/install.sh
# 首次启动 Vim 自动安装插件
vim +PlugInstall +qa
```

安装脚本功能：
1. 检测系统包管理器，安装 Vim / GVim
2. 自动安装 vim-plug 插件管理器（国内镜像回退）
   - Vim 路径: `~/.vim/autoload/plug.vim`
   - Neovim 路径: `~/.local/share/nvim/site/autoload/plug.vim`（独立安装）
3. 创建 `.vimrc` → `~/.vimrc` 符号链接
4. 检测 Neovim 时生成 `~/.config/nvim/init.vim`（复用 Vim 配置）
5. 启动 Vim 自动执行 `:PlugInstall`

> **注意**: Vim 和 Neovim 的插件 autoload 路径不同。如果 Neovim 启动时报
> `E117: Unknown function: plug#begin`，重新执行 `./vim/install.sh` 即可修复。

## 性能注意

当前 `plugins/plugins.vim` 里的插件全部是启动时加载，没有使用 `on` / `for` 懒加载。
唯一会在启动阶段阻塞的是首次安装分支：

- `plugins.vim` 的 vim-plug 自举段：检测到 `plug.vim` 缺失时下载，然后执行
  `PlugInstall --sync | source $MYVIMRC` 一次性装完全部插件；插件目录就绪后
  该分支不再触发，后续启动没有这段阻塞。
- 想进一步提速可给 `Plug` 加 `{ 'on': [...] }` / `{ 'for': [...] }` 自行按需懒加载。
- 启动时间分析：`vim --startuptime vim.log`
