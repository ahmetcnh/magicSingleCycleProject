* =====================================================
* tb_xor2x1_fixed.sp
* XOR2X1 testbench (uses extracted netlist only)
* Subckt: .subckt XOR2X1 VDD GND A B Y
* =====================================================

.option scale=0.01u
.option numdgt=6
.option reltol=1e-3 vabstol=1e-9 iabstol=1e-12
.options gmin=1e-12 rshunt=1e12

* ---- Models + extracted cell
.include "./models/tsmc_cmos025"
.include "./spice/XOR2X1.spice"

* ---- Supplies
VDDsrc  VDD  0   2.5
RGND1   GND  0   1m

* ---- Inputs: 4-step pattern
*  0-20ns: A=0 B=0
* 20-40ns: A=0 B=1
* 40-60ns: A=1 B=0
* 60-80ns: A=1 B=1
VA   A   0   PWL(0 0  19.9n 0  20n 0  39.9n 0  40n 2.5  59.9n 2.5  60n 2.5  79.9n 2.5  80n 0)
VB   B   0   PWL(0 0  19.9n 0  20n 2.5 39.9n 2.5 40n 0   59.9n 0    60n 2.5 79.9n 2.5 80n 0)

* ---- UUT (IMPORTANT: pin order matches extracted subckt)
XUUT VDD GND A B Y XOR2X1

* ---- Small output load (optional but helps)
CLY  Y   0   5f

.tran 0.1n 80n

.control
run

* Sample points like you reported
meas tran a10  find v(A) at=10n
meas tran b10  find v(B) at=10n
meas tran y10  find v(Y) at=10n

meas tran a30  find v(A) at=30n
meas tran b30  find v(B) at=30n
meas tran y30  find v(Y) at=30n

meas tran a50  find v(A) at=50n
meas tran b50  find v(B) at=50n
meas tran y50  find v(Y) at=50n

meas tran a70  find v(A) at=70n
meas tran b70  find v(B) at=70n
meas tran y70  find v(Y) at=70n

* Quick print
print a10 b10 y10 a30 b30 y30 a50 b50 y50 a70 b70 y70

* Optional: see internal nodes if they exist in your extracted netlist
* (Uncomment if you want deeper debug)
plot v(A) v(B) v(Y)

.endc
.end

