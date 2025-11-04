import utilidades_pkg::*;

class FIFO_Transaction #(parameter int WIDTH = 8, parameter int DEPTH = 32);

  localparam ADDRESS=$clog2(DEPTH+1)-1;  //local
 
  logic                 RESET_N;    //Asíncrono, activo en bajo
  logic                 CLEAR_N;    //Síncrono, activo en bajo
  logic                 READ; 
  logic                 WRITE;
  logic   [ADDRESS:0]   USE_DW;
  logic   [WIDTH-1:0]   DATA_IN;
  logic   [WIDTH-1:0]   DATA_OUT;
  logic                 F_EMPTY_N;  // Flag de vacío, activo a nivel bajo
  logic                 F_FULL_N;   // Flag de lleno, activo a nivel bajo

  //
  //NO HAY CONSTRUCTOR
  // ======= copy & clone =======
  function void copy(FIFO_Transaction #(WIDTH,DEPTH) other);
    this.RESET_N      = other.RESET_N;
    this.CLEAR_N      = other.CLEAR_N;
    this.WRITE        = other.WRITE;
    this.READ         = other.READ;
    this.DATA_IN      = other.DATA_IN;
    this.DATA_OUT     = other.DATA_OUT;
    this.F_FULL_N     = other.F_FULL_N;
    this.F_EMPTY_N    = other.F_EMPTY_N;
    this.USE_DW       = other.USE_DW;
  endfunction

  function FIFO_Transaction #(WIDTH,DEPTH) clone();
    FIFO_Transaction #(WIDTH,DEPTH) c = new();
    c.copy(this);
    return c;
  endfunction
endclass


