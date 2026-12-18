# Sintese do core ZX-Uno MC 1000 com Xilinx ISE 14.7 (xtclsh).
# Uso: xtclsh tools/sintetiza.tcl
# Pre-requisito: tools/busca_componentes.sh ja executado.
# Gera build/zxuno_mc1000.bit; a conversao para .zx1 usa a
# ferramenta bit2bin do projeto ZX-Uno (ver manual de instalacao).
set proj build/zxuno_mc1000.xise
file mkdir build
project new $proj
project set family "Spartan6"
project set device "XC6SLX9"
project set package "TQG144"
project set speed "-2"
project set top_level_module_type "HDL"
project set synthesis_tool "XST (VHDL/Verilog)"
project set simulator "ISim (VHDL/Verilog)"
foreach f [glob src/vendor/t80/*.vhd] { xfile add $f }
foreach f [glob src/vendor/mc6847/*.vhd] { xfile add $f }
xfile add src/ay8910.vhd
xfile add src/ps2_keyboard.vhd
xfile add src/rom_a.vhd
xfile add src/mc1000_core.vhd
xfile add src/zxuno_mc1000_top.vhd
xfile add src/zxuno_mc1000_v4.ucf
project set top "zxuno_mc1000_top"
project set "Create Binary Configuration File" "true" -process "Generate Programming File"
process run "Generate Programming File"
project close
puts "Bitstream em build/ (zxuno_mc1000_top.bit ou similar)."
