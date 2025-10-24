
//escala de tiempos de 1 ns y una precisón de 1 ps.
`timescale 1ns/1ps 
/* cabecera del interfaz. 
Parametros: Ancho del Bus de entrada/salida (WIDTH) y profundidad de la FIFO (DEPTH) 
Entrada: Reloj (clk)
*/
interface fifo_if #(parameter WIDTH=8, parameter DEPTH = 32) (input logic CLOCK);

//Sección de señales
  localparam ADDRESS=$clog2(DEPTH+1)-1;  
 
  logic                 RESET_N;//Asíncrono, activo en bajo
  logic                 CLEAR_N;//Síncrono, activo en bajo
  logic                 READ; 
  logic                 WRITE;
  logic   [ADDRESS:0]   USE_DW;
  logic   [WIDTH-1:0]   DATA_IN;
  logic   [WIDTH-1:0]   DATA_OUT;
  logic F_EMPTY_N;   // Flag de vacío, activo a nivel bajo
  logic F_FULL_N;     // Flag de lleno, activo a nivel bajo


// SECCION 4: 3 CLOCKINGS
/* 4.1 definición clocking px. Lo monitoriza todo. Todos son entradas. Usar skew de 1ns*/   
  clocking px @(posedge CLOCK);
    input     #1ns DATA_OUT;
    input     #1ns DATA_IN;
    input     #1ns F_FULL_N; 
    input     #1ns F_EMPTY_N; 
    input     #1ns USE_DW;
    input     #1ns READ;    
    input     #1ns WRITE;
  endclocking:px;

  //4.2 definición clocking tx. Solo afecta a señales de estimulo a generar. 
clocking tx @(posedge CLOCK);
    output     #2ns DATA_OUT;
    output     #2ns DATA_IN;
    output     #2ns F_FULL_N; 
    output     #2ns F_EMPTY_N; 
    output     #2ns USE_DW;
    output     #2ns READ;    
    output     #2ns WRITE;
endclocking:tx;
  
//4.3 definición del clocking neg_event. Uso exclusivo reset asíncrono.
clocking neg_event @(negedge CLOCK);
  output    #2ns RESET_N;
endclocking:neg_event;
 
// SECCION 5: 3 MODPORTS
//5.1 definición del modport duv
modport duv (
  input     CLOCK,
  input     RESET_N,
  input     CLEAR_N,
  output    F_FULL_N,
  output    F_EMPTY_N,
  output    USE_DW,
  input     READ,
  input     WRITE,
  input     DATA_IN,
  output    DATA_OUT
);

//5.2 definición del modport monitor
modport monitor (clocking px, input CLEAR_N);

//5.3 definición del modport driver
modport driver (clocking tx, clocking neg_event);
 
endinterface