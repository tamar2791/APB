-64
-timescale 1ns/1ps
-uvmhome $UVMHOME
+UVM_VERBOSITY=UVM_HIGH
+UVM_TESTNAME=apb_test
-incdir .

apb_pkg.sv
apb_if.sv
apb_dut.sv
tb_top.sv