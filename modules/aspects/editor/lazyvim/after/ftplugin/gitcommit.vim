" Commit message formatting rules, for every gitcommit buffer.
setlocal textwidth=72
setlocal colorcolumn=+1
setlocal formatoptions+=t
" flag anything past column 50 on the subject line (line 1)
match ErrorMsg /\%1l\%>50v./
