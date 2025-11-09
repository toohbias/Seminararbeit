set PATH=%PATH%;C:\Program Files (x86)\GnuWin32\bin
for %%f in (.\*.pbm) do pnmtopng %%f > .\png\%%~nf.png
