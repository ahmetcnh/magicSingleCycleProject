* =========================================================
* tb_8-bitADDER.sp  -- Testbench for .subckt bitADDER
* Based on your extracted netlists:
*   INVX1.spice defines: .subckt cells/INVX1 ...
*   FULLADDER instantiates: INVX1
* So we add wrapper: INVX1 -> cells/INVX1
* Also tie both GND and Gnd to 0.
* =========================================================

.option scale=0.12u
.option numdgt=6
.option reltol=1e-3 vabstol=1e-9 iabstol=1e-12
.options gmin=1e-12 rshunt=1e12

* -------- Parameters
.param VDD=2.5
.param TSTEP=10n
.param NB=4
.param CIN=0
.param TSTOP = {NB*256*TSTEP}
.param VTH = {VDD/2}

* -------- Includes (your list + NOR2X1 needed by FULLADDER)
.include "./models/tsmc_cmos025"
*.include "./spice/tsmc_cmos025"     ; <-- eger model dosyan buradaysa bunu kullan

.include "./spice/INVX1.spice"
.include "./spice/XOR2X1.spice"
.include "./spice/NAND2X1.spice"
.include "./spice/NOR2X1.spice"
.include "./spice/FULLADDER.spice"
.include "./spice/8-bitADDER.spice"

* =========================================================
* WRAPPERS (CRITICAL FIX)
* Your INVX1.spice defines: cells/INVX1
* But FULLADDER calls: INVX1
* So provide INVX1 wrapper.
* =========================================================
.subckt INVX1 VDD GND A Y
Xcore VDD GND A Y cells/INVX1
.ends INVX1

* Optional: if any block calls invx1 (lowercase), cover it too
.subckt invx1 VDD GND A Y
Xcore2 VDD GND A Y cells/INVX1
.ends invx1

* -------- Supplies
VDDsrc VDD 0 {VDD}

* Important: your netlists use BOTH "GND" and "Gnd"
RGND0  GND 0 1m
RGND1  Gnd 0 1m

* -------- Time-based integer codes for A and B
BAcode ACODE 0 V={ mod(floor(time/TSTEP), 256) }
BBcode BCODE 0 V={ mod(floor(time/(256*TSTEP)), 256) }

* -------- Convert integer codes to bit voltages (0 or VDD)
BVa0 a0 0 V={ VDD*mod(floor(V(ACODE)/1),2) }
BVa1 a1 0 V={ VDD*mod(floor(V(ACODE)/2),2) }
BVa2 a2 0 V={ VDD*mod(floor(V(ACODE)/4),2) }
BVa3 a3 0 V={ VDD*mod(floor(V(ACODE)/8),2) }
BVa4 a4 0 V={ VDD*mod(floor(V(ACODE)/16),2) }
BVa5 a5 0 V={ VDD*mod(floor(V(ACODE)/32),2) }
BVa6 a6 0 V={ VDD*mod(floor(V(ACODE)/64),2) }
BVa7 a7 0 V={ VDD*mod(floor(V(ACODE)/128),2) }

BVb0 b0 0 V={ VDD*mod(floor(V(BCODE)/1),2) }
BVb1 b1 0 V={ VDD*mod(floor(V(BCODE)/2),2) }
BVb2 b2 0 V={ VDD*mod(floor(V(BCODE)/4),2) }
BVb3 b3 0 V={ VDD*mod(floor(V(BCODE)/8),2) }
BVb4 b4 0 V={ VDD*mod(floor(V(BCODE)/16),2) }
BVb5 b5 0 V={ VDD*mod(floor(V(BCODE)/32),2) }
BVb6 b6 0 V={ VDD*mod(floor(V(BCODE)/64),2) }
BVb7 b7 0 V={ VDD*mod(floor(V(BCODE)/128),2) }

* Carry-in
BVcin c0 0 V={ VDD*CIN }

* -------- DUT
* .subckt bitADDER VDD GND a0..a7 b0..b7 s0..s7 c7 c0
XUUT VDD GND a0 a1 a2 a3 a4 a5 a6 a7 b0 b1 b2 b3 b4 b5 b6 b7 s0 s1 s2 s3 s4 s5 s6 s7 c7 c0 bitADDER

* -------- Optional output loads
CloadS0 s0 GND 5f
CloadS1 s1 GND 5f
CloadS2 s2 GND 5f
CloadS3 s3 GND 5f
CloadS4 s4 GND 5f
CloadS5 s5 GND 5f
CloadS6 s6 GND 5f
CloadS7 s7 GND 5f
CloadC7 c7 GND 5f

* -------- Self-check (no u(), no \)
BSUM SCODE 0 V={ if(V(s0)>VTH,1,0)*1 + if(V(s1)>VTH,1,0)*2 + if(V(s2)>VTH,1,0)*4 + if(V(s3)>VTH,1,0)*8 + if(V(s4)>VTH,1,0)*16 + if(V(s5)>VTH,1,0)*32 + if(V(s6)>VTH,1,0)*64 + if(V(s7)>VTH,1,0)*128 + if(V(c7)>VTH,1,0)*256 }
BEXP EXP 0 V={ mod(V(ACODE)+V(BCODE)+CIN, 512) }
BERR   ERR    0 V={ V(SCODE) - V(EXP) }
BERRAB ERRABS 0 V={ abs(V(ERR)) }

.tran 0 {TSTOP} 0 {TSTEP/50}

.control
  set noaskquit
  run
  plot v(ACODE) v(BCODE) v(SCODE) v(EXP) v(ERR)
  meas tran max_abs_err MAX v(ERRABS) from={2*TSTEP} to={TSTOP}
  echo "MaxAbsErr (should be 0) = " $&max_abs_err
.endc

.end

