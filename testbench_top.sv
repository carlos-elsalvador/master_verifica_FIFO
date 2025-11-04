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
logic  CLOCK, RESET_N, CLEAR_N, READ, WRITE;

fifo_if #(WIDTH, DEPTH) interfaz(.CLOCK(CLOCK));  // (1) instanciacion del interfaz
FIFO_top_duv #(WIDTH, DEPTH) duv (.bus(interfaz));// (2)instanciacion del disenyo                  

always                            // (3) CLOCK
begin
	CLOCK   = 1'b0;
	CLOCK   = #50 1'b1;
	#50;
end 
                                // (4) Almacenamiento de senales en formato vcd. (opcional)

FIFO_Testaleatorio1 #(WIDTH, DEPTH) TEST_preliminar; // (5) TEST. Declaracion del handle
initial begin

TEST_preliminar = new(interfaz.driver, interfaz.monitor);// Se inicializa el objeto y se pasa la interfaz 'interfaz'	
TEST_preliminar.run_pruebas_preliminares();
// TEST_preliminar.test_cobertura_basico();
#1000ns;
$finish;
end 

endmodule