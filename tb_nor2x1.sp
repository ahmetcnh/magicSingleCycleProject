* tb_nor2x1.sp  (ngspice-31 testbench for NOR2X1)
* Expected truth table:
* A B | Y
* 0 0 | 1
* 0 1 | 0
* 1 0 | 0
* 1 1 | 0

****************************************************
* Options / params
****************************************************
.option numdgt=6
.option reltol=1e-3 vabstol=1e-9 iabstol=1e-12
.options gmin=1e-9 rshunt=1e12
.param VDD=2.5

****************************************************
* Simple MOS models (standalone)
* Replace with your foundry models if you have them.
****************************************************
.model nfet nmos level=1 VTO=0.55 KP=120u GAMMA=0.4 PHI=0.7 LAMBDA=0.02
.model pfet pmos level=1 VTO=-0.55 KP=40u  GAMMA=0.4 PHI=0.7 LAMBDA=0.02

****************************************************
* Your extracted NOR2X1
****************************************************
.option scale=0.12u

.subckt NOR2X1 VDD GND A B Y
M1000 Y A GND Gnd nfet w=9 l=5
+  ad=306 pd=86 as=727 ps=250
M1001 a_34_63# A VDD VDD pfet w=9 l=5
+  ad=306 pd=86 as=198 ps=62
M1002 GND B Y Gnd nfet w=9 l=5
+  ad=0 pd=0 as=0 ps=0
M1003 Y B a_34_63# VDD pfet w=9 l=5
+  ad=252 pd=74 as=0 ps=0
C0 VDD Gnd 3.09fF
* tiny leak to help convergence on the internal node
Rleak a_34_63# VDD 1e12
.ends NOR2X1

****************************************************
* Supplies
****************************************************
VDDsrc VDD 0 DC {VDD}

****************************************************
* Inputs: apply 00 -> 01 -> 10 -> 11, each 20ns
* A toggles every 40ns (goes high at 40ns)
* B toggles every 20ns (goes high at 20ns and 60ns)
****************************************************
VA A 0 DC 0 PULSE(0 {VDD} 40n 0.1n 0.1n 40n 80n)
VB B 0 DC 0 PULSE(0 {VDD} 20n 0.1n 0.1n 20n 40n)

****************************************************
* DUT + load
****************************************************
XU1 VDD 0 A B Y NOR2X1
Cload Y 0 5f

****************************************************
* Transient
****************************************************
.tran 0.05n 80n

****************************************************
* Control: sample at midpoints of each input window
* 0-20ns:  A=0 B=0 => Y=1
* 20-40ns: A=0 B=1 => Y=0
* 40-60ns: A=1 B=0 => Y=0
* 60-80ns: A=1 B=1 => Y=0
****************************************************
.control
  run
  plot v(A) v(B) v(Y)

  echo "=== NOR2X1 sample points ==="

  echo "t=10ns  (A=0,B=0) expect Y=VDD"
  meas tran A10 FIND v(A) AT=10n
  meas tran B10 FIND v(B) AT=10n
  meas tran Y10 FIND v(Y) AT=10n

  echo "t=30ns  (A=0,B=1) expect Y=0"
  meas tran A30 FIND v(A) AT=30n
  meas tran B30 FIND v(B) AT=30n
  meas tran Y30 FIND v(Y) AT=30n

  echo "t=50ns  (A=1,B=0) expect Y=0"
  meas tran A50 FIND v(A) AT=50n
  meas tran B50 FIND v(B) AT=50n
  meas tran Y50 FIND v(Y) AT=50n

  echo "t=70ns  (A=1,B=1) expect Y=0"
  meas tran A70 FIND v(A) AT=70n
  meas tran B70 FIND v(B) AT=70n
  meas tran Y70 FIND v(Y) AT=70n
.endc

.end

