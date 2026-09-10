
" Tinted-theming color scheme, requires termguicolors.
"
" silent! so neovim keeps working without complaining if the color scheme is
" missing.
set termguicolors
silent! colorscheme theme

" Absolute line number next to cursor.
set number
" Relative line numbers.
set relativenumber

" Jump to the last known cursor position, except in a commit message, where it
" belonged to a different commit. silent! covers a mark that is unset or that
" points past the end of a file which has since shrunk.
autocmd BufReadPost * autocmd BufWinEnter <buffer> ++once
    \ if &ft !~# 'commit' | silent! normal! g`" | endif

" Show existing tab with 4 spaces width.
set tabstop=4
" When indenting with '>', use 4 spaces width.
set shiftwidth=4
" On pressing tab, insert spaces.
set expandtab
