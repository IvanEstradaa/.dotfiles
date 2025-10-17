" Already in nvim "
nnoremap Y y$
set incsearch
set hlsearch
"""""""""""""""""""

" Transparent bg SourcePost
autocmd VimEnter * highlight Normal ctermbg=NONE guibg=NONE
			\ | highlight LineNr     ctermbg=NONE guibg=NONE
			\ | highlight SignColumn ctermbg=NONE guibg=NONE

set number
set relativenumber
set tabstop=2
set shiftwidth=2
set showtabline=2
set signcolumn=yes
set nowrap
set ignorecase
set smartindent
set termguicolors
set undofile
set splitright
set splitbelow

let mapleader = " "

" Netrw " https://shapeshed.com/vim-netrw/
let g:netrw_banner = 0
let g:netrw_liststyle = 3
let g:netrw_browse_split = 4
let g:netrw_winsize = 15
"let g:netrw_altv = 0 " keep?
"function! ToggleVexplore()
"  for w in range(1, winnr('$')) " Check if netrw is already open in any window
"    if getbufvar(winbufnr(w), '&filetype') ==# 'netrw'
"      execute w . 'wincmd c'
"      return
"    endif
"  endfor
"  Vexplore " Open netrw
"endfunction
"nnoremap <Leader>e :call ToggleVexplore()<CR>
nnoremap <Leader>e :Lexplore<CR>

" Yank system clipboard & delete to null register "
noremap <leader>y "+y
noremap <leader>d "_d

" Move selected lines "
vnoremap J :m '>+1<CR>gv=gv
vnoremap K :m '<-2<CR>gv=gv

" Tabs "
nnoremap <leader>tt :tabnew <CR>
nnoremap <leader>x :close <CR>
nnoremap <leader>tn :tabnext <CR>
nnoremap <leader>tp :tabprevious <CR>
for i in range(1, 9)
  execute 'noremap <Leader>' . i . ' :tabnext ' . i . '<CR>'
endfor

" Better scroll & search movement "
nnoremap <c-d> <c-d>zz
nnoremap <c-u> <c-u>zz
nnoremap n nzzzv
nnoremap N Nzzzv

" Move between panes "
nnoremap <c-j> <c-w>j
nnoremap <c-k> <c-w>k
nnoremap <c-h> <c-w>h
nnoremap <c-l> <c-w>l
