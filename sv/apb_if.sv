interface apb_if (input bit pclk, prst_n);

timeunit 1ns;
timeprecision 100ps;

import uvm_pkg::*;
`include "uvm_macros.svh"

    logic [31:0] paddr; 
    logic psel; 
    logic penable; 
    logic pwrite; 
    logic [31:0] pwdata; 
    logic pready; 
    logic [31:0] prdata; 

    modport master_drv (input pclk, prst_n,
                        output paddr, psel, penable, pwrite, pwdata,
                        input pready, prdata);

    modport slave_drv (input pclk, prst_n,
                        input paddr, psel, penable, pwrite, pwdata,
                        output pready, prdata);

    modport monitor (input pclk, prst_n,
                    input paddr, psel, penable, pwrite, pwdata, pready, prdata);

endinterface