$pdf_mode = 4;

set_tex_cmds( '-synctex=1 %O %S' );

$bibtex_use = 2;

$clean_ext = 'aux bbl blg fdb_latexmk fls lof log lot out synctex.gz toc';

$success_cmd = 'latexmk -c %S';
