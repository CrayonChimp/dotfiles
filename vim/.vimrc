" Hybrid line numbers
set number
set relativenumber

" Highlight current line
set cursorline

" Keep cursor away from screen edges
set scrolloff=5
set sidescrolloff=5

" Show status information
set ruler
set laststatus=2
set showcmd
set showmode

" Indentation
set autoindent
set smartindent
set expandtab
set tabstop=4
set shiftwidth=4
set softtabstop=4
set smarttab

highlight LineNr guifg=#888888 ctermfg=247
highlight CursorLineNr guifg=#888888 ctermfg=247 gui=bold cterm=bold
