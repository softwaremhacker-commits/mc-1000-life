#!/usr/bin/env python3
"""PL48 netlist definition. Single source of truth for schematic + PCB.
Nets: ASCII names, _N = active low. Pin value None = no-connect.
"""
COMPS = []   # dicts: ref,value,footprint,lib,sym,pins{str:net|None},desc,anchor

def add(ref, value, footprint, lib, sym, pins, desc="", anchor=None):
    assert not any(c["ref"] == ref for c in COMPS), ref
    COMPS.append(dict(ref=ref, value=value, footprint=footprint, lib=lib, sym=sym,
                      pins={str(k): v for k, v in pins.items()}, desc=desc, anchor=anchor))

DIP14 = "Package_SO:SOIC-14_3.9x8.7mm_P1.27mm"
DIP16 = "Package_SO:SOIC-16_3.9x9.9mm_P1.27mm"
DIP20 = "Package_SO:SOIC-20W_7.5x12.8mm_P1.27mm"
DIP28W = "Package_DIP:DIP-28_W15.24mm"
R0805 = "Resistor_SMD:R_0805_2012Metric"
C0805 = "Capacitor_SMD:C_0805_2012Metric"
GND, P5, P5IN, P5PS2, P3 = "GND", "+5V", "+5V_IN", "+5V_PS2", "+3V3"
A = [f"A{i}" for i in range(16)]
D = [f"D{i}" for i in range(8)]

# ---------------- J1 expansion connector 50 vias (model: 2x25 pin socket) ----
j1 = {1: P5IN, 2: "A11", 3: None, 4: "A12", 5: "A8", 6: "A13", 7: "A14", 8: "A15",
      9: None, 10: "D4", 11: "D3", 12: "D5", 13: "D6", 14: "D2", 15: "D7",
      16: None, 17: None, 18: P5, 19: "D0", 20: "D1", 21: None, 22: None, 23: None,
      24: "MREQ_N", 25: "IORQ_N", 26: "RD_N", 27: "WR_N", 28: None, 29: None,
      30: None, 31: "RESET_N", 32: None, 33: None, 34: "DSB64", 35: None,
      36: "RFSH_N", 37: "A0", 38: "A1", 39: "A2", 40: "A3", 41: "A4", 42: "A5",
      43: "A6", 44: "A7", 45: "ROMCE_N", 46: GND, 47: "A9", 48: None, 49: "A10", 50: GND}
add("J1", "EXP_50V_MC1000", "Connector_PinSocket_2.54mm:PinSocket_2x25_P2.54mm_Horizontal",
    "Connector_Generic", "Conn_02x25_Odd_Even", j1,
    "Conector edge femea 50 vias (modelo 2x25; conferir mecanica/pino1)")

# ---------------- U1 SRAM 62256 / U8 ROM 27C512 ----------------
def mem28(extra):
    p = {1: None, 2: "A12", 3: "A7", 4: "A6", 5: "A5", 6: "A4", 7: "A3", 8: "A2",
         9: "A1", 10: "A0", 11: "D0", 12: "D1", 13: "D2", 14: GND, 15: "D3", 16: "D4",
         17: "D5", 18: "D6", 19: "D7", 20: None, 21: "A10", 22: None, 23: "A11",
         24: "A9", 25: "A8", 26: "A13", 27: None, 28: P5}
    p.update(extra); return p
# SRAM 62256 DIP-28 largo (600 mil) em soquete: pinagem JEDEC padrao
add("U1", "62256_DIP28", "Package_DIP:DIP-28_W15.24mm_Socket", "PL48", "62256_DIP",
    mem28({1: "A14", 20: "CS_RAM_N", 22: "RD_N", 27: "WR_N"}),
    "SRAM 32Kx8 DIP-28 largo <=100ns em soquete (62256)")

# Flash SST39SF040 PLCC-32 em soquete THT: usa 64 KiB (A16-A18=GND),
# A14=BANKSEL0, A15=BANKSEL1 (4 bancos de 16 KiB), /WE=+5V (so leitura)
add("U8", "SST39SF040_PLCC32", "Package_LCC:PLCC-32_THT-Socket", "PL48", "SST39SF040",
    {1: GND, 2: GND, 3: "BANKSEL1", 4: "A12", 5: "A7", 6: "A6", 7: "A5",
     8: "A4", 9: "A3", 10: "A2", 11: "A1", 12: "A0", 13: "D0", 14: "D1",
     15: "D2", 16: GND, 17: "D3", 18: "D4", 19: "D5", 20: "D6", 21: "D7",
     22: "CE_ROM_N", 23: "A10", 24: GND, 25: "A11", 26: "A9", 27: "A8",
     28: "A13", 29: "BANKSEL0", 30: GND, 31: P5, 32: P5},
    "Flash SST39SF040 PLCC-32 em soquete, ROM B 64KiB paginada")

# ---------------- 74HC688 comparators ----------------
def hc688(p_nets, q_nets, en, out):
    # pins:1 /G,2 P0,3 Q0,4 P1,5 Q1,6 P2,7 Q2,8 P3,9 Q3,10 GND,11 P4,12 Q4,
    #      13 P5,14 Q5,15 P6,16 Q6,17 P7,18 Q7,19 P=Q,20 VCC
    p = {1: en, 10: GND, 19: out, 20: P5}
    pp = [2, 4, 6, 8, 11, 13, 15, 17]; qq = [3, 5, 7, 9, 12, 14, 16, 18]
    for i in range(8):
        p[pp[i]] = p_nets[i]; p[qq[i]] = q_nets[i]
    return p
add("U2", "74HC688", DIP20, "74xx", "74HC688",
    hc688(A[:8], [P5 if i == 7 else GND for i in range(8)], "IORQ_N", "EQ80_N"),
    "Comparador porta $80")
add("U10", "74HC688", DIP20, "74xx", "74HC688",
    hc688([GND] + A[1:8], [P5 if i == 3 else GND for i in range(8)], "IORQ_N", "PCS_N"),
    "Comparador portas $08/$09 CH376S")
add("U14", "74HC688", DIP20, "74xx", "74HC688",
    hc688(A[:8], [P5 if i in (1, 3) else GND for i in range(8)], "IORQ_N", "EQ0A_N"),
    "Comparador porta $0A banco ROM")
add("U17", "74HC688", DIP20, "74xx", "74HC688",
    hc688([GND, GND, GND] + A[3:8], [P5 if i == 3 else GND for i in range(8)],
          "IORQ_N", "IOSEL_N"),
    "Comparador bloco $08-$0F (A7-A3=00001)")

# ---------------- 74HC74 latches ----------------
def hc74(d1, clk1, pre1, clr1, q1, d2, clk2, pre2, clr2, q2):
    return {1: clr1, 2: d1, 3: clk1, 4: pre1, 5: q1, 6: None, 7: GND, 8: None,
            9: q2, 10: pre2, 11: clk2, 12: d2, 13: clr2, 14: P5}
add("U3", "74HC74", DIP14, "74xx", "74HC74",
    hc74("D0", "CLK80", "RESET_N", P5, "BANK", GND, GND, P5, P5, None),
    "Latch BANK porta $80 (2o FF ocioso)")
add("U15", "74HC74", DIP14, "74xx", "74HC74",
    hc74("D0", "CLK_BANK", P5, "RESET_N", "BANKSEL0",
         "D1", "CLK_BANK", P5, "RESET_N", "BANKSEL1"), "Latch banco ROM porta $0A")
add("U23", "74HC74", DIP14, "74xx", "74HC74",
    hc74("D0", "CLK_PS2", P5, "RESET_N", "PS2_PULL_DATA",
         "D1", "CLK_PS2", P5, "RESET_N", "PS2_PULL_CLK"), "Latch PS/2 porta $0B")

# ---------------- gates: 86/00/32/04/08/30 ----------------
def quad(a1, b1, y1, a2, b2, y2, a3, b3, y3, a4, b4, y4):
    # 74xx quad 2-in gate pinout: 1A1 2B1 3Y1 4A2 5B2 6Y2 7GND 8Y3 9A3 10B3 11Y4 12A4 13B4 14VCC
    return {1: a1, 2: b1, 3: y1, 4: a2, 5: b2, 6: y2, 7: GND, 8: y3, 9: a3, 10: b3,
            11: y4, 12: a4, 13: b4, 14: P5}
add("U4", "74HC86", DIP14, "74xx", "74HC86",
    quad("A15", "A14", "FAIXA", "MREQ_N", P5, "MREQ_H", "RD_N", P5, "RD_H",
         "RESET_N", P5, "RST_H"), "XOR faixa + inversores")
add("U5", "74HC00", DIP14, "74xx", "74HC00",
    quad("A15", "NA14", "X_JAN1", "X_JAN1", "X_JAN1", "JANELA2",
         "JANELA2", "NA13", "NJANELA", "EQ0A_N", "EQ0A_N", "EQ0A_H"), "NAND janela (d=inv p/ U16)")
add("U16", "74HC00", DIP14, "74xx", "74HC00",
    quad("WR_N", "WR_N", "WR_H", "EQ0A_H", "WR_H", "X_BANKCLK",
         "X_BANKCLK", "X_BANKCLK", "CLK_BANK", GND, GND, None),
    "Clock latch banco (usa EQ0A_H do U5d)")
add("U6", "74HC32", DIP14, "74xx", "74HC32",
    quad("EQ80_N", "WR_N", "X_CLK80", "MREQ_N", "NSEL", "CS_RAM1",
         "CS_RAM1", "RFSH_H", "CS_RAM2", "CS_RAM2", "NROMCE", "CS_RAM_N"), "OR clock80 + /CS RAM")
add("U7", "74HC04", DIP14, "74xx", "74HC04",
    {1: "A14", 2: "NA14", 3: "A13", 4: "NA13", 5: "BANK", 6: "NBANK", 7: GND,
     8: "CLK80", 9: "X_CLK80", 10: "RFSH_H", 11: "RFSH_N", 12: "NROMCE",
     13: "ROMCE_N", 14: P5}, "Inversores decode RAM")
add("U9", "74HC30", DIP14, "74xx", "74HC30",
    {1: "A15", 2: "A14", 3: "MREQ_H", 4: "RD_H", 5: "RFSH_N", 6: "ROMCE_N", 7: GND,
     8: "CE_ROM_N", 9: None, 10: None, 11: P5, 12: P5, 13: None, 14: P5},
    "NAND8 /CE ROM (pinos 9,10,13 NC)")
add("U19", "74HC32", DIP14, "74xx", "74HC32",
    quad("Y3_N", "WR_N", "X_CLK_PS2", "Y4_N", "WR_N", "X_CLK_CENTD",
         "Y5_N", "WR_N", "X_CLK_CENTC", "Y6_N", "WR_N", "X_CLK_IDX"), "OR clocks escrita $0B-$0E")
add("U20", "74HC04", DIP14, "74xx", "74HC04",
    {1: "X_CLK_PS2", 2: "CLK_PS2", 3: "X_CLK_CENTD", 4: "CLK_CENTD",
     5: "X_CLK_CENTC", 6: "CLK_CENTC", 7: GND, 8: "JANELA", 9: "NJANELA",
     10: "NINIBE", 11: "INIBE", 12: "CLK_IDX", 13: "X_CLK_IDX", 14: P5},
    "Inversores clocks + janela/inibe")
add("U21", "74HC32", DIP14, "74xx", "74HC32",
    quad("Y3_N", "RD_N", "OE_PS2RD_N", "Y6_N", "RD_N", "OE_IDXRD_N",
         "Y4_N", "RD_N", "X_OE_STAT1", "Y5_N", "RD_N", "X_OE_STAT2"), "OR enables leitura")
add("U22", "74HC08", DIP14, "74xx", "74HC08",
    quad("X_OE_STAT1", "X_OE_STAT2", "OE_STAT_N", "JANELA", "NBANK", "INIBE",
         "FAIXA", "NINIBE", "SEL", GND, GND, None), "AND status/SEL")
add("U26", "74HC04", DIP14, "74xx", "74HC04",
    {1: "CENT_CTRL0", 2: "CENT_STROBE_L", 3: "CENT_CTRL1", 4: "CENT_AUTOFD_L",
     5: "CENT_CTRL2", 6: "CENT_INIT_L", 7: GND, 8: "NSEL", 9: "SEL",
     10: None, 11: GND, 12: "CENT_SELECTIN_L", 13: "CENT_CTRL3", 14: P5},
    "Inversores controle Centronics + /SEL")

# ---------------- U18 74HC138 ----------------
add("U18", "74HC138", DIP16, "74xx", "74HC138",
    {1: "A0", 2: "A1", 3: "A2", 4: "IOSEL_N", 5: GND, 6: P5, 7: "Y7_N", 8: GND,
     9: "Y6_N", 10: "Y5_N", 11: "Y4_N", 12: "Y3_N", 13: None, 14: None, 15: None, 16: P5},
    "Decoder $0B-$0F (Y3-Y7); Y0-Y2 NC")

# ---------------- Centronics latches/buffers ----------------
add("U24", "74HC374", DIP20, "74xx", "74HC374",
    {1: GND, 2: "CENT_L0", 3: "D0", 4: "D1", 5: "CENT_L1", 6: "CENT_L2", 7: "D2",
     8: "D3", 9: "CENT_L3", 10: GND, 11: "CLK_CENTD", 12: "CENT_L4", 13: "D4",
     14: "D5", 15: "CENT_L5", 16: "CENT_L6", 17: "D6", 18: "D7", 19: "CENT_L7", 20: P5},
    "Latch dados Centronics $0C")
def hc175(d, q, clk):
    # 1 /CLR 2 Q1 3 /Q1 4 D1 5 D2 6 /Q2 7 Q2 8 GND 9 CLK 10 Q3 11 /Q3 12 D3 13 D4 14 /Q4 15 Q4 16 VCC
    return {1: "RESET_N", 2: q[0], 3: None, 4: d[0], 5: d[1], 6: None, 7: q[1], 8: GND,
            9: clk, 10: q[2], 11: None, 12: d[2], 13: d[3], 14: None, 15: q[3], 16: P5}
add("U25", "74HC175", DIP16, "74xx", "74HC175",
    hc175(D[:4], [f"CENT_CTRL{i}" for i in range(4)], "CLK_CENTC"),
    "Latch controle Centronics $0D")
add("U29", "74HC175", DIP16, "74xx", "74HC175",
    hc175(["D0", "D1", "D2", GND], ["IDX0", "IDX1", "IDX2", None], "CLK_IDX"),
    "Latch indice UART $0E")
def hc244(oe1, oe2, ins, outs):
    # ins/outs lists of 8: [1A1..1A4, 2A1..2A4]
    return {1: oe1, 2: ins[0], 3: outs[7], 4: ins[1], 5: outs[6], 6: ins[2],
            7: outs[5], 8: ins[3], 9: outs[4], 10: GND, 11: ins[4], 12: outs[3],
            13: ins[5], 14: outs[2], 15: ins[6], 16: outs[1], 17: ins[7],
            18: outs[0], 19: oe2, 20: P5}
add("U27", "74HC244", DIP20, "74xx", "74HC244",
    hc244("OE_STAT_N", "OE_STAT_N",
          ["CENT_BUSY", "CENT_ACK_N", "CENT_PE", "CENT_SELECT", "CENT_ERROR_N",
           "UART_INT", GND, GND],
          ["D7", "D6", "D5", "D4", "D3", "D2", "D1", "D0"]),
    "Buffer status Centronics (leitura $0C/$0D)")
add("U28", "74HC244", DIP20, "74xx", "74HC244",
    hc244("OE_PS2RD_N", "OE_IDXRD_N",
          ["PS2_DATA", "PS2_CLK", GND, GND, "IDX0", "IDX1", "IDX2", "UART_INT"],
          ["D0", "D1", None, None, "D0", "D1", "D2", "D7"]),
    "Buffer leitura PS/2 ($0B) e indice UART ($0E)")

# ---------------- Modulo CH376S (header 2x8) + deslocamento de nivel ----
# Modulo pronto com USB-A e slot SD, interface paralela 8 bits no header:
# impares D0-D7; pares GND,GND,+5V,/INT,A0,/CS,/RD,/WR.
# O chip do modulo pode estar a 3,3V (regulador onboard) ou 5V: o
# barramento passa por 74LVC245 (VCC=3V3, entradas tolerantes a 5V) e os
# controles por 74LVC125 (VCC=3V3), funcionando nos dois casos.
add("U11", "MODULO_CH376S_2x8", "Connector_PinSocket_2.54mm:PinSocket_2x08_P2.54mm_Vertical",
    "PL48", "CH376S_MODULO",
    {1: "CH_D0", 2: GND, 3: "CH_D1", 4: GND, 5: "CH_D2", 6: P5,
     7: "CH_D3", 8: "CH_INT_N", 9: "CH_D4", 10: "CH_A0", 11: "CH_D5",
     12: "CH_CS_N", 13: "CH_D6", 14: "CH_RD_N", 15: "CH_D7", 16: "CH_WR_N"},
    "Modulo CH376S USB+SD paralelo em header femea 2x8")
add("U33", "74LVC245", DIP20, "74xx", "74LVC245",
    {1: "RD_N", 2: "D0", 3: "D1", 4: "D2", 5: "D3", 6: "D4", 7: "D5",
     8: "D6", 9: "D7", 10: GND, 11: "CH_D7", 12: "CH_D6", 13: "CH_D5",
     14: "CH_D4", 15: "CH_D3", 16: "CH_D2", 17: "CH_D1", 18: "CH_D0",
     19: "PCS_N", 20: P3},
    "Nivel dados CH376S (VCC=3V3, DIR=/RD, /OE=/PCS)")
add("U12", "74LVC125", "Package_SO:SOIC-14_3.9x8.7mm_P1.27mm", "74xx", "74LVC125",
    {1: GND, 2: "PCS_N", 3: "CH_CS_N", 4: GND, 5: "RD_N", 6: "CH_RD_N",
     7: GND, 8: "CH_WR_N", 9: "WR_N", 10: GND, 11: "A0", 12: "CH_A0",
     13: GND, 14: P3}, "Nivel controles CH376S (VCC=3V3)")
add("U13", "AMS1117-3.3", "Package_TO_SOT_SMD:SOT-223-3_TabPin2",
    "Regulator_Linear", "AMS1117-3.3", {1: GND, 2: P3, 3: P5}, "Regulador 3V3 SOT-223")

# ---------------- UART + MAX232 x2 ----------------
# UART 16C550 DIP-40 (TL16C550CN / PC16550D, pinagem identica) em soquete
add("U30", "16C550_DIP40", "Package_DIP:DIP-40_W15.24mm_Socket", "PL48", "UART16C550_DIP40",
    {1: "D0", 2: "D1", 3: "D2", 4: "D3", 5: "D4", 6: "D5", 7: "D6", 8: "D7",
     9: "UART_BAUD", 10: "UART_SIN", 11: "UART_SOUT", 12: P5, 13: P5,
     14: "Y7_N", 15: "UART_BAUD", 16: "UART_XIN", 17: "UART_XOUT",
     18: "WR_N", 19: GND, 20: GND, 21: "RD_N", 22: GND, 23: None,
     24: None, 25: GND, 26: "IDX2", 27: "IDX1", 28: "IDX0", 29: None,
     30: "UART_INT", 31: None, 32: "UART_RTS_N", 33: "UART_DTR_N", 34: None,
     35: "RST_H", 36: "UART_CTS_N", 37: "UART_DSR_N", 38: "UART_DCD_N",
     39: "UART_RI_N", 40: P5},
    "UART 16C550 DIP-40 em soquete, polling, cristal 11,0592MHz")
def max232(t1in, t1out, r1in, r1out, t2in, t2out, r2in, r2out, tag):
    return {1: f"{tag}_C1P", 2: f"{tag}_VP", 3: f"{tag}_C1N", 4: f"{tag}_C2P",
            5: f"{tag}_C2N", 6: f"{tag}_VN", 7: t2out, 8: r2in, 9: r2out, 10: t2in,
            11: t1in, 12: r1out, 13: r1in, 14: t1out, 15: GND, 16: P5}
add("U31", "MAX232_UMW", DIP16, "Interface_UART", "MAX232",
    max232("UART_SOUT", "RS_TXD", "RS_RXD", "UART_SIN",
           "UART_RTS_N", "RS_RTS", "RS_CTS", "UART_CTS_N", "MX1"),
    "MAX232 #1 TX/RX/RTS/CTS")
add("U32", "MAX232_UMW", DIP16, "Interface_UART", "MAX232",
    max232("UART_DTR_N", "RS_DTR", "RS_DSR", "UART_DSR_N",
           GND, None, "RS_DCD", "UART_DCD_N", "MX2"),
    "MAX232 #2 DTR/DSR/DCD (T2 livre)")

# ---------------- Connectors IO ----------------
cent = {1: "CENT_PIN_STROBE", 10: "CENT_ACK_N", 11: "CENT_BUSY", 12: "CENT_PE",
        13: "CENT_SELECT", 14: "CENT_PIN_AUTOFD", 15: "CENT_ERROR_N",
        16: "CENT_PIN_INIT", 17: "CENT_PIN_SELECTIN"}
for i in range(8):
    cent[2 + i] = f"CENT_PIN_D{i}"
for i in range(18, 26):
    cent[i] = GND
add("J2", "DB25_F_Centronics",
    "Connector_Dsub:DSUB-25_Female_Horizontal_P2.77x2.84mm_EdgePinOffset9.40mm",
    "Connector", "DB25_Receptacle", cent, "DB25 femea Centronics")
add("J3", "DB9_M_RS232_DTE",
    "Connector_Dsub:DSUB-9_Male_Horizontal_P2.77x2.84mm_EdgePinOffset9.40mm",
    "PL48", "DB9_Plug",
    {1: "RS_DCD", 2: "RS_RXD", 3: "RS_TXD", 4: "RS_DTR", 5: GND, 6: "RS_DSR",
     7: "RS_RTS", 8: "RS_CTS", 9: "RS_RI"}, "DB9 macho DTE")
add("J4", "MiniDIN6_PS2", "PL48:MiniDIN6_Generico", "PL48", "MiniDIN6",
    {1: "PS2_DATA", 2: None, 3: GND, 4: P5PS2, 5: "PS2_CLK", 6: None, 7: GND},
    "Mini-DIN6 PS/2 generico THT (7=shield; medir exemplar)")

# ---------------- FETs / diodes / LED / crystals / fuses ----------------
add("Q1", "2N7002", "Package_TO_SOT_SMD:SOT-23", "Transistor_FET", "2N7002",
    {1: "PS2_PULL_DATA", 2: GND, 3: "PS2_DATA"}, "Open-drain DATA PS/2 (G,S,D)")
add("Q2", "2N7002", "Package_TO_SOT_SMD:SOT-23", "Transistor_FET", "2N7002",
    {1: "PS2_PULL_CLK", 2: GND, 3: "PS2_CLK"}, "Open-drain CLK PS/2")
add("Q3", "2N7002", "Package_TO_SOT_SMD:SOT-23", "Transistor_FET", "2N7002",
    {1: "RI_GATE", 2: GND, 3: "UART_RI_N"}, "Inversor RI RS-232")
for ref, net, desc in [("D2", "PS2_DATA", "Clamp ESD DATA"), ("D3", "PS2_CLK", "Clamp ESD CLK"),
                       ("D4", "RI_GATE", "Clamp gate RI")]:
    add(ref, "BAV99", "Package_TO_SOT_SMD:SOT-23", "PL48", "BAV99",
        {1: GND, 2: P5, 3: net}, desc + " (SOT-23: 1=A1 2=K2 3=K1/A2)")
add("Y2", "11.0592MHz", "Crystal:Crystal_SMD_5032-2Pin_5.0x3.2mm_HandSoldering", "Device", "Crystal",
    {1: "UART_XIN", 2: "UART_XOUT"}, "Cristal SMD 11,0592MHz 5032 CL 15-20pF")
add("F1", "PTC_750mA_hold", "Fuse:Fuse_1812_4532Metric", "Device", "Polyfuse",
    {1: P5IN, 2: P5}, "Polyfuse principal 750mA hold baixa R")
add("F2", "PTC_500mA_hold", "Fuse:Fuse_1812_4532Metric", "Device", "Polyfuse",
    {1: P5, 2: P5PS2}, "Polyfuse PS/2 500mA hold")

# ---------------- Passives ----------------
_r = [0]; _c = [0]
def R(value, n1, n2, desc="", anchor=None):
    _r[0] += 1
    add(f"R{_r[0]}", value, R0805, "Device", "R", {1: n1, 2: n2}, desc, anchor)
    return f"R{_r[0]}"
def C(value, n1, n2, desc="", anchor=None, fp=C0805):
    _c[0] += 1
    add(f"C{_c[0]}", value, fp, "Device", "C", {1: n1, 2: n2}, desc, anchor)
    return f"C{_c[0]}"

R("10k", "DSB64", GND, "Pull-down DSB64", "J1")
R("4k7", P3, "CH_INT_N", "Pull-up INT# modulo CH376S p/ 3V3", "U11")
for i in range(8):
    R("47R", f"CENT_L{i}", f"CENT_PIN_D{i}", f"Serie Centronics D{i}", "J2")
for net, src in [("CENT_PIN_STROBE", "CENT_STROBE_L"), ("CENT_PIN_AUTOFD", "CENT_AUTOFD_L"),
                 ("CENT_PIN_INIT", "CENT_INIT_L"), ("CENT_PIN_SELECTIN", "CENT_SELECTIN_L")]:
    R("47R", src, net, "Serie controle Centronics", "J2")
for net in ["CENT_BUSY", "CENT_ACK_N", "CENT_PE", "CENT_SELECT", "CENT_ERROR_N"]:
    R("4k7", P5, net, f"Pull-up status {net}", "J2")
R("4k7", P5PS2, "PS2_DATA", "Pull-up DATA PS/2", "J4")
R("4k7", P5PS2, "PS2_CLK", "Pull-up CLK PS/2", "J4")
R("10k", "UART_INT", GND, "Pull-down INTR UART", "U30")
R("100k", "RS_RI", "RI_GATE", "Divisor RI", "J3")
R("47k", "RI_GATE", GND, "Divisor RI", "Q3")
R("10k", P5, "UART_RI_N", "Pull-up /RI UART", "U30")

C("100uF/16V", P5, GND, "Bulk entrada", "F1", "Capacitor_THT:CP_Radial_D8.0mm_P3.50mm")
C("10uF", P5, GND, "Entrada regulador 3V3", "U13")
C("22uF_Ta", P3, GND, "Saida regulador 3V3 (tantalo)", "U13",
  "Capacitor_Tantalum_SMD:CP_EIA-3216-18_Kemet-A")
C("22pF", "UART_XIN", GND, "Cristal 11,0592MHz", "Y2")
C("22pF", "UART_XOUT", GND, "Cristal 11,0592MHz", "Y2")
C("10uF", P5PS2, GND, "Bulk PS/2", "J4")
for tag, anchor in [("MX1", "U31"), ("MX2", "U32")]:
    C("1uF", f"{tag}_C1P", f"{tag}_C1N", "MAX232 C1", anchor)
    C("1uF", f"{tag}_C2P", f"{tag}_C2N", "MAX232 C2", anchor)
    C("1uF", f"{tag}_VP", GND, "MAX232 V+", anchor)
    C("1uF", f"{tag}_VN", GND, "MAX232 V-", anchor)

# Decoupling 100nF per IC (U12 on +3V3, U13 excluded - has bulk caps)
for ref in ["U1", "U2", "U3", "U4", "U5", "U6", "U7", "U8", "U9", "U10", "U11", "U14",
            "U15", "U16", "U17", "U18", "U19", "U20", "U21", "U22", "U23", "U24",
            "U25", "U26", "U27", "U28", "U29", "U30", "U31", "U32"]:
    C("100nF", P5, GND, f"Desacoplamento {ref}", ref)
C("100nF", P3, GND, "Desacoplamento U12", "U12")
C("100nF", P3, GND, "Desacoplamento U33", "U33")
C("100nF", P3, GND, "Saida regulador HF", "U13")

# Test points (single pad, in schematic as Conn_01x01)
for ref, net in [("TP1", "BANKSEL0"), ("TP2", "BANKSEL1"), ("TP3", "CH_INT_N"),
                 ("TP4", "UART_INT"), ("TP5", P5), ("TP6", GND)]:
    add(ref, f"TP_{net}", "TestPoint:TestPoint_Pad_D1.5mm",
        "Connector_Generic", "Conn_01x01", {1: net}, "Ponto de teste")

if __name__ == "__main__":
    nets = {}
    for c in COMPS:
        for pin, net in c["pins"].items():
            if net:
                nets.setdefault(net, []).append(f"{c['ref']}.{pin}")
    print(f"{len(COMPS)} components, {len(nets)} nets")
    for n in sorted(nets):
        if len(nets[n]) == 1:
            print("SINGLE-PIN NET:", n, nets[n])
