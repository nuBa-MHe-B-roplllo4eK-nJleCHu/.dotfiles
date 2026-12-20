" =====================================================================
" 1. BASIC SETTINGS
" =====================================================================

colorscheme sorbet

set nocompatible
filetype plugin indent on
syntax on

set encoding=utf-8
set fileencoding=utf-8
set backspace=indent,eol,start
set autoread
set updatetime=300
set timeoutlen=500
set ttimeout
set ttimeoutlen=10

" Use Space as <Leader>
nnoremap <Space> <Nop>
let mapleader = " "


" =====================================================================
" 2. INTERFACE & APPEARANCE
" =====================================================================

set number relativenumber
set scrolloff=0
set sidescrolloff=0
set showcmd

" Command-line completion menu
set wildmenu
set wildmode=longest:full,full
set wildignorecase

" Soft wrapping
set wrap
set linebreak
set breakindent


" =====================================================================
" 3. TABS & INDENTATION
" =====================================================================

set expandtab
set tabstop=8
set shiftwidth=2
set softtabstop=2
set shiftround
set autoindent


" =====================================================================
" 4. SEARCH
" =====================================================================

set ignorecase
set smartcase
set incsearch
set hlsearch

" Clear search highlight and redraw screen
nnoremap <silent> <C-l> :nohlsearch<CR><C-l>


" =====================================================================
" 5. FILES, BUFFERS & PERSISTENT UNDO
" =====================================================================

set hidden
set nobackup
set nowritebackup
set noswapfile

if has('persistent_undo')
  let s:undo_dir = expand('~/.vim/undodir')
  if !isdirectory(s:undo_dir)
    call mkdir(s:undo_dir, 'p', 0700)
  endif
  set undofile
  let &undodir = s:undo_dir
endif


" =====================================================================
" 6. SPLITS
" =====================================================================

set splitbelow
set splitright


" =====================================================================
" 7. CLIPBOARD & MOUSE
" =====================================================================

set mouse=a

if has('clipboard')
  set clipboard^=unnamed,unnamedplus
endif


" =====================================================================
" 8. RUSSIAN KEYBOARD LAYOUT (Langmap)
" =====================================================================

" Allow Normal mode commands with Russian layout active
set langmap=ФИСВУАПРШОЛДЬТЩЗЙКЫЕГМЦЧНЯ;ABCDEFGHIJKLMNOPQRSTUVWXYZ,фисвуапршолдьтщзйкыегмцчня;abcdefghijklmnopqrstuvwxyz


" =====================================================================
" 9. KEYMAPS
" =====================================================================

nnoremap <Leader>w :w<CR>
nnoremap <Leader>q :q<CR>

" Make Y behave like D and C (yank to end of line)
nnoremap Y y$

" Move by visual lines unless a count is given (e.g., 5j)
nnoremap <expr> j v:count ? 'j' : 'gj'
nnoremap <expr> k v:count ? 'k' : 'gk'

" Move selected lines up/down in Visual mode
vnoremap J :m '>+1<CR>gv=gv
vnoremap K :m '<-2<CR>gv=gv

" Keep visual selection after indenting
vnoremap < <gv
vnoremap > >gv

" Keep cursor centered during vertical jumps and search
nnoremap <C-d> <C-d>zz
nnoremap <C-u> <C-u>zz
nnoremap n nzzzv
nnoremap N Nzzzv

" Paste over selection without overwriting the yank register
xnoremap p "_dP


" =====================================================================
" 10. AUTOCOMMANDS
" =====================================================================

" Strip trailing whitespace while preserving cursor position and search history
function! StripTrailingWhitespaces()
  let l:save = winsaveview()
  keeppatterns %s/\s\+$//e
  call winrestview(l:save)
endfunction

augroup CommonAutocmds
  autocmd!

  " Restore last cursor position when reopening a file (except Git commit messages)
  autocmd BufReadPost * if line("'\"") > 1 && line("'\"") <= line("$") && &ft !~# 'commit' | exe "normal! g`\"" | endif

  " Strip trailing whitespace on save
  autocmd BufWritePre * call StripTrailingWhitespaces()
augroup END
