@echo off
asm6 -l sm2main.asm
asm6 -l sm2data2.asm
asm6 -l sm2data3.asm
asm6 -l sm2data4.asm
asm6 -l neswrap.asm smb2j.nes
del sm2main.bin
del sm2data2.bin
del sm2data3.bin
del sm2data4.bin
pause