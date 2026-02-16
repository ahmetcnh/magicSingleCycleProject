* tb_mux2x1.sp  (FULL: ngspice-31 testbench for extracted MUX2x1)
* Expectation:
*   S=0  -> Y follows A
*   S=1  -> Y follows B

****************************************************
* Options / params
****************************************************
.option numdgt=6
.option reltol=1e-3 vabstol=1e-9 iabstol=1e-12
.param VDD=2.5

****************************************************
* Simple MOS models (standalone)
* Replace with your foundry/BSIM models if available.
****************************************************
.model nfet nmos level=1 VTO=0.55 KP=120u GAMMA=0.4 PHI=0.7 LAMBDA=0.02
.model pfet pmos level=1 VTO=-0.55 KP=40u  GAMMA=0.4 PHI=0.7 LAMBDA=0.02

****************************************************
* Global scale (matches your extracted files)
****************************************************
.option scale=0.01u

****************************************************
* NAND2X1 (your extracted netlist)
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
.ends NAND2X1

****************************************************
* INVX1 (minimal inverter to satisfy your MUX netlist)
* If you have extracted INVX1.ext -> paste it here and remove this.
****************************************************
.subckt INVX1 VDD GND A Y
MP1 Y A VDD VDD pfet w=312 l=96
MN1 Y A GND GND nfet w=156 l=96
.ends INVX1

****************************************************
* MUX2x1 (your extracted netlist)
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
* Supplies
****************************************************
VDDsrc VDD 0 {VDD}

****************************************************
* Inputs (PULSE is cleaner for ngspice-31)
****************************************************
* A: rises at 10,30,50,70ns; falls at 20,40,60,80ns
Va A 0 PULSE(0 {VDD} 10n 0.1n 0.1n 10n 20n)

* B: rises at 20.2,60.2ns; falls at 40.2,80.2ns (sim ends at 80n)
Vb B 0 PULSE(0 {VDD} 20.2n 0.1n 0.1n 20n 40n)

* S: 0 for 0-40ns, then 1 for 40ns+
Vs S 0 PULSE(0 {VDD} 40n 0.1n 0.1n 200n 400n)

****************************************************
* DUT + load
****************************************************
XU1 VDD 0 A B Y S MUX2x1
Cload Y 0 10f

****************************************************
* Transient
****************************************************
.tran 0.05n 80n

****************************************************
* Sample checks (ngspice-31 compatible)
****************************************************
.meas tran A15 FIND v(A) AT=15n
.meas tran B15 FIND v(B) AT=15n
.meas tran S15 FIND v(S) AT=15n
.meas tran Y15 FIND v(Y) AT=15n

.meas tran A65 FIND v(A) AT=65n
.meas tran B65 FIND v(B) AT=65n
.meas tran S65 FIND v(S) AT=65n
.meas tran Y65 FIND v(Y) AT=65n

****************************************************
* Delay measurements (avoid negative by picking correct edges)
****************************************************
* Region 1: S=0 (0-40ns) => Y should follow A
.meas tran tPLH_A TRIG v(A) VAL={VDD/2} RISE=2 TARG v(Y) VAL={VDD/2} RISE=2
.meas tran tPHL_A TRIG v(A) VAL={VDD/2} FALL=2 TARG v(Y) VAL={VDD/2} FALL=2

* Region 2: S=1 (40ns+) => Y should follow B
* Use TD so target search happens after S has switched.
.meas tran tPLH_B TRIG v(B) VAL={VDD/2} RISE=2 TARG v(Y) VAL={VDD/2} RISE=1 TD=55n
.meas tran tPHL_B TRIG v(B) VAL={VDD/2} FALL=2 TARG v(Y) VAL={VDD/2} FALL=1 TD=70n

****************************************************
* Control
****************************************************
.control
  run
  plot v(S) v(A) v(B) v(Y)

  echo "Sample check @15ns (S=0): expect Y ~ A"
  print A15 B15 S15 Y15

  echo "Sample check @65ns (S=1): expect Y ~ B"
  print A65 B65 S65 Y65

  print tPLH_A tPHL_A tPLH_B tPHL_B
.endc

.end

