" Run with: vim -Nu NONE -i NONE -n -es -S tests/tilde-paths.vim
set nocompatible
let s:root = expand('<sfile>:p:h:h')
execute 'set runtimepath^=' . fnameescape(s:root)
runtime plugin/NERD_tree.vim
let s:fixture = tempname()
call mkdir(s:fixture . '/~dir', 'p')
call mkdir(s:fixture . '/ordinary', 'p')
call mkdir(s:fixture . '/~dir/nested', 'p')
call writefile(['child'], s:fixture . '/~dir/child.txt')
call writefile(['nested'], s:fixture . '/~dir/nested/deep.txt')
call writefile(['ordinary'], s:fixture . '/ordinary/child.txt')
call writefile(['tilde'], s:fixture . '/~file')
execute 'cd' fnameescape(s:fixture)

try
    NERDTree
    call search('\V~dir', 'w')
    execute "normal \<CR>"
    call assert_true(search('\Vchild.txt', 'w') > 0, 'tilde directory contains child')
    call search('\V~file', 'w')
    let v:errmsg = ''
    execute "normal \<CR>"
    call assert_equal('', v:errmsg)
    call assert_equal('tilde', getline(1))
    call assert_equal(resolve(s:fixture . '/~file'), resolve(expand('%:p')))

    NERDTreeClose
    execute 'edit' fnameescape(s:fixture . '/~dir/child.txt')
    let v:errmsg = ''
    NERDTreeFind
    call assert_equal('', v:errmsg)
    call assert_match('child.txt', getline('.'))
    NERDTreeClose

    execute 'edit' fnameescape(s:fixture . '/~dir/nested/deep.txt')
    let v:errmsg = ''
    NERDTreeFind
    call assert_equal('', v:errmsg)
    call assert_match('deep.txt', getline('.'))
    NERDTreeClose

    execute 'edit' fnameescape(s:fixture . '/ordinary/child.txt')
    let v:errmsg = ''
    NERDTreeFind
    call assert_equal('', v:errmsg)
    call assert_match('child.txt', getline('.'))
finally
    call delete(s:fixture, 'rf')
endtry

if !empty(v:errors)
    call writefile(v:errors, '/dev/stderr')
    cquit
endif
qa!
