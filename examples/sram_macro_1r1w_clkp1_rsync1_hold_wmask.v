/*  sram_macro_1r1w_clkp1_rsync1_hold_wmask
    ********************************************************************************
    SUMMARY
    *******
      model: sram macro 1r1w with sync read and lane-level write mask
    ********************************************************************************
    DESCRIPTION
    ***********
      config:
        - 1r1w    : single independent read and write port each
        - clkp1   : single rising-edge clock
        - rsync1  : synchronous read - 1 cycle latency
        - hold
          - hold read output when read is disabled
          - when both ports are enabled at the same address on a rising edge,
            the entire read output becomes X, even when the write mask is zero
        - wmask
          - lane-level write mask, B_LANE bits per lane
          - (B_LANE >= 1) && (B_WIDTH % B_LANE == 0)
    ******************************************************************************** */
/* `include for ide coding only !!! REMOVE thereafter */

module sram_macro_1r1w_clkp1_rsync1_hold_wmask #(
  parameter N_DEPTH = 256 ,
  parameter B_WIDTH = 128 ,
  parameter B_LANE  = 8   ,
  /*  auto-compute
      ************************* */
      localparam B_ADDR  = $clog2(N_DEPTH)    ,
      localparam N_LANE  = (B_WIDTH / B_LANE) ,

      localparam M_WIDTH = (B_WIDTH - 1) ,
      localparam M_ADDR  = (B_ADDR  - 1) ,
      localparam E_LANE  = (N_LANE  - 1)
) (
  input logic clk  ,

  input  logic             i_re    ,
  input  logic [M_ADDR :0] i_raddr ,
  output logic [M_WIDTH:0] o_rdata ,

  input  logic             i_we    ,
  input  logic [M_ADDR :0] i_waddr ,
  input  logic [E_LANE :0] i_wmask ,
  input  logic [M_WIDTH:0] i_wdata
);
  /*  declare : constants
      ************************* */
      localparam E_DEPTH = (N_DEPTH - 1) ;
  /*  declare : logic
      ************************* */
      logic rw_collision ;
      logic [M_WIDTH:0] mem_array [E_DEPTH:0] ;
  /*  submodules
      ************************* */
  /*  combinational
      ************************* */
      assign rw_collision = i_we && (i_waddr == i_raddr) ;
  /*  sequential
      ************************* */
      always_ff @(posedge clk) begin : MEM_WRITE
        if (i_we) begin
          for (int i = 0; i < N_LANE; i++) begin
            if (i_wmask[i]) begin
              mem_array[i_waddr][i*B_LANE +: B_LANE] <= i_wdata[i*B_LANE +: B_LANE] ;
            end
          end
        end
      end

      always_ff @(posedge clk) begin : MEM_READ
        if (i_re) begin
          if (rw_collision) begin
            o_rdata <= 'x ;
          end else begin
            o_rdata <= mem_array[i_raddr] ;
          end
        end
      end
endmodule
