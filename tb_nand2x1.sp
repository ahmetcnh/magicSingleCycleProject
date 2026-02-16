* tb_nand2x1.sp  (fixed PWL continuation for ngspice)

.option numdgt=6
.option reltol=1e-3 vabstol=1e-9 iabstol=1e-12
.param VDD=2.5

.model nfet nmos level=1 VTO=0.55 KP=120u GAMMA=0.4 PHI=0.7 LAMBDA=0.02
.model pfet pmos level=1 VTO=-0.55 KP=40u  GAMMA=0.4 PHI=0.7 LAMBDA=0.02

* --- your subckt ---
.option scale=0.01u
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

* --- supplies ---
VDDsrc VDD 0 {VDD}

* --- inputs (NO "\" ; use "+" continuation) ---
Va A 0 PWL( 0 0   9.9n 0   10n {VDD}  19.9n {VDD}  20n 0
+          29.9n 0  30n {VDD}  39.9n {VDD}  40n 0
+          49.9n 0  50n {VDD}  59.9n {VDD}  60n 0
+          69.9n 0  70n {VDD}  79.9n {VDD}  80n 0 )

Vb B 0 PWL( 0 0   20.1n 0  20.2n {VDD}  40.1n {VDD}  40.2n 0
+          60.1n 0  60.2n {VDD}  80n   {VDD} )

* --- DUT ---
XU1 VDD 0 A B Y NAND2X1
Cload Y 0 5f

.tran 0.05n 80n

* A rises at ~10n,30n,50n,70n => 30n is rise=2
.meas tran tPHL trig v(A) val={VDD/2} rise=2 targ v(Y) val={VDD/2} fall=1
* A falls at ~20n,40n,60n,80n => 40n is fall=2
.meas tran tPLH trig v(A) val={VDD/2} fall=2 targ v(Y) val={VDD/2} rise=1

.control
  run
  plot v(A) v(B) v(Y)
  print tPHL tPLH
.endc

.end

