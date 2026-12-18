#!/usr/bin/env python3
"""Gera src/rom_a.vhd (ROM A embutida em BRAM) a partir das imagens
mc1000.ic17 (metade baixa, $C000-$DFFF) e mc1000.ic12 (metade alta,
$E000-$FFFF) do projeto MC 1000 Life.

Uso: gera_rom_a.py mc1000.ic17 mc1000.ic12 > src/rom_a.vhd
"""
import sys

def main():
    lo = open(sys.argv[1], 'rb').read()
    hi = open(sys.argv[2], 'rb').read()
    rom = lo + hi
    assert len(rom) == 16384, len(rom)
    out = []
    out.append('-- ROM A do MC-1000 (16 KiB) embutida em BRAM.')
    out.append('-- Gerado por tools/gera_rom_a.py das imagens vigentes')
    out.append('-- mc1000.ic17 + mc1000.ic12 do projeto MC 1000 Life.')
    out.append('library ieee;')
    out.append('use ieee.std_logic_1164.all;')
    out.append('use ieee.numeric_std.all;')
    out.append('')
    out.append('entity rom_a is')
    out.append('  port (')
    out.append('    clk  : in  std_logic;')
    out.append('    addr : in  std_logic_vector(13 downto 0);')
    out.append('    data : out std_logic_vector(7 downto 0)')
    out.append('  );')
    out.append('end rom_a;')
    out.append('')
    out.append('architecture rtl of rom_a is')
    out.append('  type rom_t is array (0 to 16383) of std_logic_vector(7 downto 0);')
    out.append('  signal rom : rom_t := (')
    for i in range(0, 16384, 16):
        chunk = ','.join('x"%02X"' % b for b in rom[i:i+16])
        sep = ',' if i < 16384 - 16 else ''
        out.append('    ' + chunk + sep)
    out.append('  );')
    out.append('begin')
    out.append('  process (clk)')
    out.append('  begin')
    out.append('    if rising_edge(clk) then')
    out.append('      data <= rom(to_integer(unsigned(addr)));')
    out.append('    end if;')
    out.append('  end process;')
    out.append('end rtl;')
    print('\n'.join(out))

if __name__ == '__main__':
    main()
