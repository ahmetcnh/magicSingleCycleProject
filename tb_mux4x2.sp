* tb_mux4x2_ng31.sp  (ngspice-31 compatible)
* 4:1 MUX (I0..I3) with selects S1,S0
* Sample at t=5,15,25,35ns => (S1,S0) = 00,01,10,11

****************************************************
* Options / params
****************************************************
.option numdgt=6
.option reltol=1e-3 vabstol=1e-9 iabstol=1e-12
.options gmin=1e-9 rshunt=1e12
.param VDD=2.5

****************************************************
* Simple MOS models
****************************************************
.model nfet nmos level=1 VTO=0.55 KP=120u GAMMA=0.4 PHI=0.7 LAMBDA=0.02
.model pfet pmos level=1 VTO=-0.55 KP=40u  GAMMA=0.4 PHI=0.7 LAMBDA=0.02

****************************************************
* Scale (matches extracted)
****************************************************
.option scale=0.01u

****************************************************
* NAND2X1 (your extracted)
****************************************************
.subckt NAND2X1 VDD GND A B Y
M1000 Y A VDD VDD pfet w=156 l=96
+  ad=91728 pd=1488 as=123552 ps=2208
M1001 Y B a_24_14# Gnd nfet w=156 l=96
+  ad=112320 pd=1752 as=91728 ps=1488
M1002 VDD B Y VDD pfet w=156 l=96
+  ad=0 pd=0 as=0 ps=0
M1003 a_24_14# A GND Gnd nfet w=156 l=96
+  ad=0 pd=0 as=82656 ps=2280
C0 VDD Gnd 4.46fF
Rleak_int a_24_14# GND 1e12
.ends NAND2X1

****************************************************
* INVX1 (minimal; replace with extracted if you have it)
****************************************************
.subckt INVX1 VDD GND A Y
MP1 Y A VDD VDD pfet w=312 l=96
MN1 Y A GND GND nfet w=156 l=96
.ends INVX1

****************************************************
* MUX2x1 (your extracted)
****************************************************
.subckt MUX2x1 VDD GND A B Y S
XNAND2X1_2 VDD GND NAND2X1_1/Y NAND2X1_0/Y Y NAND2X1
XINVX1_0   VDD GND S INVX1_0/Y INVX1
XNAND2X1_0 VDD GND B S NAND2X1_0/Y NAND2X1
XNAND2X1_1 VDD GND A INVX1_0/Y NAND2X1_1/Y NAND2X1
C0 GND Gnd 3.97fF
C1 VDD Gnd 16.53fF
C2 S   Gnd 2.49fF
C3 NAND2X1_0/Y Gnd 2.20fF
C4 NAND2X1_1/Y Gnd 2.23fF
.ends MUX2x1

****************************************************
* MUX4x2 (RENAMED + parasitic caps FIXED for ngspice hierarchy)
****************************************************
.subckt MUX4x2 VDD GND I0 I1 I2 I3 S0 S1 Y
XMUX2x1_0 VDD GND I0 I1 MUX2x1_2/A S0 MUX2x1
XMUX2x1_2 VDD GND MUX2x1_2/A MUX2x1_1/Y Y S1 MUX2x1
XMUX2x1_1 VDD GND I2 I3 MUX2x1_1/Y S0 MUX2x1

* FIXED cap node paths: use '.' with instance names
C0  XMUX2x1_1.NAND2X1_0/Y GND 2.20fF
C1  XMUX2x1_1.NAND2X1_1/Y GND 2.23fF
C5  XMUX2x1_2.NAND2X1_0/Y GND 2.20fF
C6  XMUX2x1_2.NAND2X1_1/Y GND 2.23fF
C9  XMUX2x1_0.NAND2X1_0/Y GND 2.20fF
C10 XMUX2x1_0.NAND2X1_1/Y GND 2.23fF

C2 VDD Gnd 51.33fF
C3 S1  Gnd 2.61fF
C4 MUX2x1_1/Y Gnd 3.23fF
C7 GND 0   13.14fF
C8 S0  Gnd 6.31fF
.ends MUX4x2

****************************************************
* Sources
****************************************************
VDDsrc VDD 0 DC {VDD}

* Inputs: static pattern
VI0 I0 0 DC 0
VI1 I1 0 DC {VDD}
VI2 I2 0 DC 0
VI3 I3 0 DC {VDD}

* Selects (add DC to avoid "no DC value" warnings)
VS0 S0 0 DC 0 PULSE(0 {VDD} 10n 0.1n 0.1n 10n 20n)
VS1 S1 0 DC 0 PULSE(0 {VDD} 20n 0.1n 0.1n 20n 40n)

****************************************************
* DUT + load
****************************************************
XU1 VDD 0 I0 I1 I2 I3 S0 S1 Y MUX4x2
Cload Y 0 15f

****************************************************
* Transient
****************************************************
.tran 0.05n 80n

****************************************************
* Control: do measurements INSIDE control (ngspice-31 prints them)
****************************************************
.control
  run
  plot v(S1) v(S0) v(I0) v(I1) v(I2) v(I3) v(Y)

  echo "=== Sample points (expect 00->I0, 01->I1, 10->I2, 11->I3) ==="

  echo "t=5ns  (S1,S0) should be (0,0) => Y=I0=0"
  meas tran S1_5  FIND v(S1) AT=5n
  meas tran S0_5  FIND v(S0) AT=5n
  meas tran Y5    FIND v(Y)  AT=5n

  echo "t=15ns (S1,S0) should be (0,1) => Y=I1=VDD"
  meas tran S1_15 FIND v(S1) AT=15n
  meas tran S0_15 FIND v(S0) AT=15n
  meas tran Y15   FIND v(Y)  AT=15n

  echo "t=25ns (S1,S0) should be (1,0) => Y=I2=0"
  meas tran S1_25 FIND v(S1) AT=25n
  meas tran S0_25 FIND v(S0) AT=25n
  meas tran Y25   FIND v(Y)  AT=25n

  echo "t=35ns (S1,S0) should be (1,1) => Y=I3=VDD"
  meas tran S1_35 FIND v(S1) AT=35n
  meas tran S0_35 FIND v(S0) AT=35n
  meas tran Y35   FIND v(Y)  AT=35n
.endc

.end

