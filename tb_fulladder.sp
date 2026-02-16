* =====================================================
* tb_fulladder.sp  (ngspice-31 compatible)
* Expects: .subckt FULLADDER VDD GND A B Cin SUM Cout
* VDD=2.5V, vectors 000..111 (20ns each)
* Sample midpoints: 10,30,50,70,90,110,130,150 ns
* =====================================================

.option numdgt=6
.option reltol=1e-3 vabstol=1e-9 iabstol=1e-12
.options gmin=1e-12 rshunt=1e12 method=gear itl1=300 itl4=300

.param VDDVAL=2.5

* ---- include: only your files
.include "./spice/tsmc_cmos025"
.include "./spice/NAND2X1.spice"
.include "./spice/XOR2X1.spice"
.include "./spice/NOR2X1.spice"
.include "./spice/INVX1.spice"
.include "./spice/FULLADDER.spice"

* INVX1.spice defines: .subckt cells/INVX1 VDD GND A Y
* FULLADDER uses:      INVX1
.subckt INVX1 VDD GND A Y
X1 VDD GND A Y cells/INVX1
.ends INVX1

* ---- supplies
VDDsrc VDD 0 DC {VDDVAL}
RGND   GND 0 1m

* ---- inputs (8 combos, 20ns each: 000..111)
* A toggles every 80ns, B every 40ns, Cin every 20ns
VA    A   0 DC 0 PULSE(0 {VDDVAL} 80n 0.2n 0.2n 80n 160n)
VB    B   0 DC 0 PULSE(0 {VDDVAL} 40n 0.2n 0.2n 40n 80n)
VCIN  Cin 0 DC 0 PULSE(0 {VDDVAL} 20n 0.2n 0.2n 20n 40n)

* ---- DUT
XUUT VDD GND A B Cin SUM Cout FULLADDER

* ---- weak loads
RSUM  SUM  0 1e9
RCOUT Cout 0 1e9

.tran 0.1n 160n

.control
  run
  let VTH = 1.25

  echo "DIG A B Cin | SUM Cout"

  * ---------------- t = 10ns (000)
  meas tran va0  FIND v(A)    AT=10n
  meas tran vb0  FIND v(B)    AT=10n
  meas tran vc0  FIND v(Cin)  AT=10n
  meas tran vs0  FIND v(SUM)  AT=10n
  meas tran vco0 FIND v(Cout) AT=10n

  let ad0=0
  let bd0=0
  let cd0=0
  let sd0=0
  let cod0=0
  if (va0  > VTH)
    let ad0=1
  end
  if (vb0  > VTH)
    let bd0=1
  end
  if (vc0  > VTH)
    let cd0=1
  end
  if (vs0  > VTH)
    let sd0=1
  end
  if (vco0 > VTH)
    let cod0=1
  end
  printf "DIG %.0f %.0f  %.0f  |  %.0f   %.0f\n" ad0 bd0 cd0 sd0 cod0

  * ---------------- t = 30ns (001)
  meas tran va1  FIND v(A)    AT=30n
  meas tran vb1  FIND v(B)    AT=30n
  meas tran vc1  FIND v(Cin)  AT=30n
  meas tran vs1  FIND v(SUM)  AT=30n
  meas tran vco1 FIND v(Cout) AT=30n

  let ad1=0
  let bd1=0
  let cd1=0
  let sd1=0
  let cod1=0
  if (va1  > VTH)
    let ad1=1
  end
  if (vb1  > VTH)
    let bd1=1
  end
  if (vc1  > VTH)
    let cd1=1
  end
  if (vs1  > VTH)
    let sd1=1
  end
  if (vco1 > VTH)
    let cod1=1
  end
  printf "DIG %.0f %.0f  %.0f  |  %.0f   %.0f\n" ad1 bd1 cd1 sd1 cod1

  * ---------------- t = 50ns (010)
  meas tran va2  FIND v(A)    AT=50n
  meas tran vb2  FIND v(B)    AT=50n
  meas tran vc2  FIND v(Cin)  AT=50n
  meas tran vs2  FIND v(SUM)  AT=50n
  meas tran vco2 FIND v(Cout) AT=50n

  let ad2=0
  let bd2=0
  let cd2=0
  let sd2=0
  let cod2=0
  if (va2  > VTH)
    let ad2=1
  end
  if (vb2  > VTH)
    let bd2=1
  end
  if (vc2  > VTH)
    let cd2=1
  end
  if (vs2  > VTH)
    let sd2=1
  end
  if (vco2 > VTH)
    let cod2=1
  end
  printf "DIG %.0f %.0f  %.0f  |  %.0f   %.0f\n" ad2 bd2 cd2 sd2 cod2

  * ---------------- t = 70ns (011)
  meas tran va3  FIND v(A)    AT=70n
  meas tran vb3  FIND v(B)    AT=70n
  meas tran vc3  FIND v(Cin)  AT=70n
  meas tran vs3  FIND v(SUM)  AT=70n
  meas tran vco3 FIND v(Cout) AT=70n

  let ad3=0
  let bd3=0
  let cd3=0
  let sd3=0
  let cod3=0
  if (va3  > VTH)
    let ad3=1
  end
  if (vb3  > VTH)
    let bd3=1
  end
  if (vc3  > VTH)
    let cd3=1
  end
  if (vs3  > VTH)
    let sd3=1
  end
  if (vco3 > VTH)
    let cod3=1
  end
  printf "DIG %.0f %.0f  %.0f  |  %.0f   %.0f\n" ad3 bd3 cd3 sd3 cod3

  * ---------------- t = 90ns (100)
  meas tran va4  FIND v(A)    AT=90n
  meas tran vb4  FIND v(B)    AT=90n
  meas tran vc4  FIND v(Cin)  AT=90n
  meas tran vs4  FIND v(SUM)  AT=90n
  meas tran vco4 FIND v(Cout) AT=90n

  let ad4=0
  let bd4=0
  let cd4=0
  let sd4=0
  let cod4=0
  if (va4  > VTH)
    let ad4=1
  end
  if (vb4  > VTH)
    let bd4=1
  end
  if (vc4  > VTH)
    let cd4=1
  end
  if (vs4  > VTH)
    let sd4=1
  end
  if (vco4 > VTH)
    let cod4=1
  end
  printf "DIG %.0f %.0f  %.0f  |  %.0f   %.0f\n" ad4 bd4 cd4 sd4 cod4

  * ---------------- t = 110ns (101)
  meas tran va5  FIND v(A)    AT=110n
  meas tran vb5  FIND v(B)    AT=110n
  meas tran vc5  FIND v(Cin)  AT=110n
  meas tran vs5  FIND v(SUM)  AT=110n
  meas tran vco5 FIND v(Cout) AT=110n

  let ad5=0
  let bd5=0
  let cd5=0
  let sd5=0
  let cod5=0
  if (va5  > VTH)
    let ad5=1
  end
  if (vb5  > VTH)
    let bd5=1
  end
  if (vc5  > VTH)
    let cd5=1
  end
  if (vs5  > VTH)
    let sd5=1
  end
  if (vco5 > VTH)
    let cod5=1
  end
  printf "DIG %.0f %.0f  %.0f  |  %.0f   %.0f\n" ad5 bd5 cd5 sd5 cod5

  * ---------------- t = 130ns (110)
  meas tran va6  FIND v(A)    AT=130n
  meas tran vb6  FIND v(B)    AT=130n
  meas tran vc6  FIND v(Cin)  AT=130n
  meas tran vs6  FIND v(SUM)  AT=130n
  meas tran vco6 FIND v(Cout) AT=130n

  let ad6=0
  let bd6=0
  let cd6=0
  let sd6=0
  let cod6=0
  if (va6  > VTH)
    let ad6=1
  end
  if (vb6  > VTH)
    let bd6=1
  end
  if (vc6  > VTH)
    let cd6=1
  end
  if (vs6  > VTH)
    let sd6=1
  end
  if (vco6 > VTH)
    let cod6=1
  end
  printf "DIG %.0f %.0f  %.0f  |  %.0f   %.0f\n" ad6 bd6 cd6 sd6 cod6

  * ---------------- t = 150ns (111)
  meas tran va7  FIND v(A)    AT=150n
  meas tran vb7  FIND v(B)    AT=150n
  meas tran vc7  FIND v(Cin)  AT=150n
  meas tran vs7  FIND v(SUM)  AT=150n
  meas tran vco7 FIND v(Cout) AT=150n

  let ad7=0
  let bd7=0
  let cd7=0
  let sd7=0
  let cod7=0
  if (va7  > VTH)
    let ad7=1
  end
  if (vb7  > VTH)
    let bd7=1
  end
  if (vc7  > VTH)
    let cd7=1
  end
  if (vs7  > VTH)
    let sd7=1
  end
  if (vco7 > VTH)
    let cod7=1
  end
  printf "DIG %.0f %.0f  %.0f  |  %.0f   %.0f\n" ad7 bd7 cd7 sd7 cod7

  quit
.endc

.end

