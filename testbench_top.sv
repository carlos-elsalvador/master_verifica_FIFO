/*--------------------------------------------------------
SEPTIMO PASO: Creacion del banco de pruebas (TESTBENCH_TOP)
(1)Instanciacion del top de diseno; (2) Instanciacion del interfaz; 
(3)Generacion del reloj; (4)Almacenamiento de senales en formato vcd; 
(5)Test definitivo en la clase test; (6)   */

`timescale 1ns/1ps
import utilidades_pkg::*;
module tb_fifo_RCSG();
// Definicion de parametros superiores                                        
parameter DEPTH=32, WIDTH=8;
// Definicion de senales e interconexion
logic  CLOCK, RESET_N, CLEAR_N, READ, WRITE, F_FULL_N, F_EMPTY_N;
logic  [WIDTH-1:0] DATA_IN;
logic  [WIDTH-1:0] DATA_OUT;
logic  [$clog2(DEPTH+1)-1:0] USE_DW;

fifo_if interfaz(.CLOCK(CLOCK));  // (1) instanciacion del interfaz
FIFO_top_duv duv (.bus(interfaz));// (2)instanciacion del disenyo                  
always                            // (3) CLOCK
begin
	CLOCK   = 1'b0;
	CLOCK   = #50 1'b1;
	#50;
end 

FIFO_Testaleatorio1 TEST_RESET;
// (5) TEST
initial
begin
TEST_RESET.t1();
end 
endmodule
