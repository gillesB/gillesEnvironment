set nocompatible              " be iMproved, required

" a vimrc disables the defaults, load them again (backspace, wildmenu, ...)
if filereadable(expand('$VIMRUNTIME/defaults.vim'))
  source $VIMRUNTIME/defaults.vim
endif

" security: do not let opened files set options
set nomodeline

" short Esc delay, important inside tmux
set ttimeoutlen=50

let mapleader = "\<Space>"

" ---------------------------------------------------------------- Plugins
filetype off                  " required by Vundle

" set the runtime path to include Vundle and initialize
set rtp+=~/.vim/bundle/Vundle.vim
call vundle#begin()
" let Vundle manage Vundle, required
Plugin 'VundleVim/Vundle.vim'
Plugin 'christoomey/vim-tmux-navigator'
Plugin 'ctrlpvim/ctrlp.vim'
Plugin 'tpope/vim-surround'
" All of your Plugins must be added before the following line
call vundle#end()            " required

" activates filetype detection and syntax highlighting
filetype plugin indent on    " required
syntax enable

" ---------------------------------------------------------------- Options
set number relativenumber

" relative numbers only in the active window and outside of insert mode
augroup numbertoggle
  autocmd!
  autocmd BufEnter,FocusGained,InsertLeave,WinEnter * if &number | set relativenumber | endif
  autocmd BufLeave,FocusLost,InsertEnter,WinLeave   * if &number | set norelativenumber | endif
augroup END

set ignorecase
set smartcase
set incsearch hlsearch
" clear search highlighting
nnoremap <silent> <leader>/ :nohlsearch<CR>

" switch buffers without saving
set hidden
" show and switch to buffer with a shortcut
nnoremap gb :ls<CR>:b<Space>

" persistent undo, kept private because it contains copies of the text
set undofile
set undodir=~/.vim/undo

" swap and backup files in private directories, not in the project folders
set backup
set directory=~/.vim/swap//
set backupdir=~/.vim/backup//

for s:dir in ['~/.vim/undo', '~/.vim/swap', '~/.vim/backup']
  if !isdirectory(expand(s:dir))
    call mkdir(expand(s:dir), 'p', 0700)
  endif
endfor

" splits open below and to the right
set splitbelow splitright

" share the system clipboard (needs vim built with +clipboard, e.g. vim-gtk3)
set clipboard=unnamedplus

" save a file that was opened without root permissions
cnoremap w!! w !sudo tee % >/dev/null
nnoremap <leader>w :w<CR>

set cursorline

" ---------------------------------------------------------------- Colors
" highlight overrides are lost when a colorscheme is (re)loaded, so they are
" applied on the ColorScheme event
function! s:UserColors() abort
  highlight BadWhitespace ctermbg=red guibg=darkred
  highlight CursorLine    cterm=NONE
  highlight CursorLineNr  ctermbg=NONE ctermfg=Black
  highlight Pmenu         ctermfg=White
  highlight SpellBad      cterm=underline ctermfg=red ctermbg=NONE
endfunction

augroup usercolors
  autocmd!
  autocmd ColorScheme * call s:UserColors()
  " Change color when entering Insert Mode, revert when leaving it
  autocmd InsertEnter * highlight CursorLineNr ctermbg=Green ctermfg=NONE
  autocmd InsertLeave * highlight CursorLineNr ctermbg=NONE ctermfg=Black
augroup END
call s:UserColors()

" ---------------------------------------------------------------- Filetypes
augroup userfiletypes
  autocmd!
  " PEP8
  autocmd FileType python setlocal tabstop=4 softtabstop=4 shiftwidth=4
        \ textwidth=79 expandtab autoindent

  " Flag unnecessary whitespace (once per window)
  autocmd FileType python,c
        \ if !exists('w:bad_whitespace') |
        \   let w:bad_whitespace = matchadd('BadWhitespace', '\s\+$') |
        \ endif

  " Git commit: start in INSERT mode
  autocmd FileType gitcommit
        \ if !v:vim_did_enter | autocmd VimEnter * ++once startinsert | endif

  " Spell checking
  autocmd FileType tex,markdown setlocal spell spelllang=de
  autocmd FileType tex,markdown,asciidoc setlocal complete+=kspell
  autocmd FileType gitcommit setlocal spell complete+=kspell

  " no undo, backup or swap files for sensitive paths
  autocmd BufNewFile,BufReadPre /tmp/*,/dev/shm/*,*.gpg,*pass*,*.key
        \ setlocal noundofile nobackup noswapfile
augroup END
