unmap <Space>

nmap <Space><Space> <Nop>

exmap yazi obcommand yazi-explorer:open
nmap <Space>e :yazi<CR>

exmap yazisearch obcommand yazi-explorer:search-file
nmap <Space>ff :yazisearch<CR>

exmap yazitext obcommand yazi-explorer:search-text
nmap <Space>ft :yazitext<CR>

exmap yazirecent obcommand yazi-explorer:open-recent
nmap <Space>fr :yazirecent<CR>

exmap yazidir obcommand yazi-explorer:search-dir
nmap <Space>fd :yazidir<CR>

exmap yazibm obcommand yazi-explorer:open-bookmarks
nmap <Space>fm :yazibm<CR>

