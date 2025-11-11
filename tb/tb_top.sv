module tb_top;

  import uvm_pkg::*;
  import apb_pkg::*;

  logic pclk;
  logic presetn;

  apb_if apb_vif(pclk, presetn);

  // ========= DUT =========
  apb_slave dut (
    .pclk    (pclk),
    .rst_n   (prst_n),
    .paddr   (apb_vif.paddr),
    .psel    (apb_vif.psel),
    .penable (apb_vif.penable),
    .pwrite  (apb_vif.pwrite),
    .pwdata  (apb_vif.pwdata),
    .pready  (apb_vif.pready),
    .prdata  (apb_vif.prdata)
  );

  // ========= Clock & Reset =========
  initial begin
    pclk = 0;
    forever #5 pclk = ~pclk;
  end

  initial begin
    presetn = 0;
    #20 presetn = 1;
  end

  // ========= UVM =========
  initial begin
    uvm_config_db#(virtual apb_if.master_drv)::set(null, "uvm_test_top.env.master_agent*", "vif", apb_vif.master_drv);
    uvm_config_db#(virtual apb_if.slave_drv)::set(null, "uvm_test_top.env.slave_agent*", "vif", apb_vif.slave_drv);
    uvm_config_db#(virtual apb_if.monitor)::set(null, "uvm_test_top.env.master_agent*", "vif", apb_vif.monitor);
    uvm_config_db#(virtual apb_if.monitor)::set(null, "uvm_test_top.env.slave_agent*", "vif", apb_vif.monitor);
    run_test("apb_test");
  end

endmodule