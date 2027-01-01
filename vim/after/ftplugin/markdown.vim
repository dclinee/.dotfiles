" ===================================
" Markdown 文件类型配置
" 与 README 缩进规范一致：2 空格；正文按 80 列软换行
"
" 放在 after/ftplugin/ 是因为系统自带的 markdown ftplugin 会 setlocal shiftwidth=4，
" after/ 目录在 runtimepath 末尾之后加载，能确保这里的设置最终生效
" ===================================

setlocal tabstop=2
setlocal softtabstop=2
setlocal shiftwidth=2
setlocal expandtab

" 写作场景需要 80 列折行（全局默认 textwidth=0，见 core/00_basic.vim）
setlocal textwidth=80
setlocal wrap
setlocal linebreak

" 列表项续行按缩进对齐
setlocal formatoptions+=n
