/**
 * Módulo RAM de Doble Puerto (Dual-Clock)
 * Usado por la FIFO para almacenar datos.
 * Nota: Se ha adaptado para que la FIFO use un solo reloj (CLOCK = CLOCK1 = CLOCK2) siguiendo código proporcionado en poliformaT
 */
module ram_dp #(parameter mem_depth=32, parameter size=8)
(
    input [size-1:0] data_in,      // Data In (Escritura)
    input wren, rden, clock,
    input [$clog2(mem_depth)-1:0] wraddress, 
    input [$clog2(mem_depth)-1:0] rdaddress,
    output logic [size-1:0] data_out  // Data Out (Lectura)
);
    // Memoria: array de registros (el tamaño de la dirección es $clog2(mem_depth))
    logic [size-1:0] mem [mem_depth-1 :0];
    
    // Bloque de Escritura (Write Port)
    always_ff @(posedge clock) 
    begin
        if (wren == 1'b1)
            mem[wraddress] <= data_in;
        if (rden == 1'b1)
            data_out <= mem[rdaddress];
    end
    
endmodule

/**
 * Módulo SystemVerilog para una FIFO síncrona basada en RAM de Punteros
 * La lógica es síncrona (usa un solo CLOCK para W y R).
 */
module synchronous_fifo_ram #(
    parameter int DEPTH = 32,
    parameter int WIDTH = 8
)(
    // Puertos de Entrada
    input  logic CLOCK,       // Reloj del sistema (Clock)
    input  logic RESET_N,     // Reset asíncrono, activo en bajo
    input  logic CLEAR_N,     // Clear síncrono, activo en bajo
    input  logic [WIDTH-1:0] DATA_IN,
    input  logic READ,        // Read Request
    input  logic WRITE,       // Write Request

    // Puertos de Salida
    output logic [WIDTH-1:0] DATA_OUT,
    output logic [$clog2(DEPTH+1)-1:0] USE_DW, // Número de palabras usadas en la FIFO (Count)
    output logic F_EMPTY_N,   // Flag de vacío, activo a nivel bajo
    output logic F_FULL_N     // Flag de lleno, activo a nivel bajo
);

// --- Declaraciones Internas ---

localparam int ADDR_SIZE = $clog2(DEPTH); 
localparam int COUNT_SIZE = $clog2(DEPTH+1); 

// Definición de estados  (Vacio, Otros, Lleno)
typedef enum logic [1:0] { VACIO, OTROS, LLENO } fifo_state_t;
fifo_state_t current_state, next_state;

// Punteros de Lectura y Escritura
logic [ADDR_SIZE-1:0] wr_ptr_reg, rd_ptr_reg;
logic [ADDR_SIZE-1:0] wr_ptr_next, rd_ptr_next;

// Contador de Elementos
logic [COUNT_SIZE-1:0] count_reg;
logic [COUNT_SIZE-1:0] count_next;

// Señales de Control para la RAM
logic wren, rden;
logic [WIDTH-1:0] ram_data_out;

//Nuevas señales para caso fifo vacía y lectura y escritura simultánea
    logic select, select_reg;        // Señal de control del bypass
    logic [WIDTH-1:0] data_in_reg;   // Registro para retener el valor de entrada 
  
// --- Instanciación de la RAM de Doble Puerto ---
ram_dp #(
    .mem_depth(DEPTH), 
    .size(WIDTH)
) ram_mem (
    .data_in(DATA_IN),
    .wren(wren),
    .clock(CLOCK),
    .rden(rden),
    .wraddress(wr_ptr_reg),
    .rdaddress(rd_ptr_reg),
    .data_out(ram_data_out)
);

// --- Lógica Secuencial (Punteros, Contador y Estado) ---
always_ff @(posedge CLOCK or negedge RESET_N) begin
    if (!RESET_N) begin
        // Reset asíncrono (Máxima prioridad)
        wr_ptr_reg    <= '0;
        rd_ptr_reg    <= '0;
        count_reg     <= '0;
        current_state <= VACIO; // Estado inicial en reset
        select_reg    <= 1'b0;
        data_in_reg   <= '0;
    end else if (!CLEAR_N) begin
        // Clear síncrono (Prioridad media)
        wr_ptr_reg    <= '0;
        rd_ptr_reg    <= '0;
        count_reg     <= '0;
        current_state <= VACIO; 
        select_reg    <= 1'b0;
        data_in_reg   <= '0;
    end else begin
        // Actualización síncrona
        wr_ptr_reg    <= wr_ptr_next;
        rd_ptr_reg    <= rd_ptr_next;
        count_reg     <= count_next;
        current_state <= next_state; // Actualización de estado
        select_reg    <= select;
        data_in_reg   <= DATA_IN;
    end
end
  
assign DATA_OUT = (select_reg)?data_in_reg:ram_data_out;  

// --- Lógica Combinacional (Cálculo de Siguiente Estado y Control) ---
always_comb begin
    // 1. Asignaciones por defecto (HOLD)
    wr_ptr_next = wr_ptr_reg;
    rd_ptr_next = rd_ptr_reg;
    count_next  = count_reg;
    next_state  = current_state; // Por defecto: mantener
    wren        = 1'b0;          // Por defecto: no escribir
    rden        = 1'b0;          // Por defecto: no leer
    select      = 1'b0;   // <== muy importante

    // 2. Flags. Se derivan directamente del contador para mayor robustez
    F_FULL_N    = (count_reg != DEPTH);
    F_EMPTY_N   = (count_reg != 0);
    USE_DW      = count_reg;

   
    // 3. Lógica de Control y Transiciones de Estado
    case (current_state)
        VACIO: begin             // F_EMPTY_N = 0
            case ({WRITE, READ})
                2'b10: begin     // 2'b10: Solo Escritura (VACIO -> OTROS)
                    wren        = 1'b1;
                    wr_ptr_next = wr_ptr_reg + 1;
                    count_next  = count_reg + 1;
                    next_state  = OTROS; 
                end
                2'b11: begin     // 2'b11: R/W 
                    select      = 1'b1;      // Activar bypass
                    wren        = 1'b0;      // No escribimos en RAM
                    rden        = 1'b0;      // No leemos de RAM
                    wr_ptr_next = wr_ptr_reg; // No avanzan punteros
                    rd_ptr_next = rd_ptr_reg;
                    count_next  = '0;         // Sigue vacía
                    next_state  = VACIO;
                end
              default: next_state = VACIO;
            endcase
        end
        OTROS: begin             // F_FULL_N = 1 y F_EMPTY_N = 1
            case ({WRITE, READ})
                2'b00: begin end // 2'b00: Idle
                2'b01: begin     // 2'b01: Solo Lectura
                    rden         = 1'b1;
                    rd_ptr_next  = rd_ptr_reg + 1;
                    count_next   = count_reg - 1;
                    if (count_reg == 1) next_state = VACIO; 
                    else next_state = OTROS;// Transición a VACIO
                end
                2'b10: begin                 // 2'b10: Solo Escritura
                    wren          = 1'b1;
                    wr_ptr_next   = wr_ptr_reg + 1;
                    count_next    = count_reg + 1;
                    if (count_reg == DEPTH - 1) next_state = LLENO;
                    else next_state = OTROS;  // Transición a LLENO
                end
                2'b11: begin    // 2'b11: R/W (Lectura/Escritura - Contador se mantiene)
                    rden        = 1'b1;
                    wren        = 1'b1;
                    rd_ptr_next = rd_ptr_reg + 1;
                    wr_ptr_next = wr_ptr_reg + 1;
                    count_next  = count_reg; 
                    next_state  = OTROS; 
                end
            endcase
        end
        LLENO: begin                // F_FULL_N = 0
            case ({WRITE, READ})
                2'b00: begin end   // 2'b00: Idle
                2'b01: begin       // 2'b01: Solo Lectura (LLENO -> OTROS)
                    rden        = 1'b1;
                    rd_ptr_next = rd_ptr_reg + 1;
                    count_next  = count_reg - 1;
                    next_state  = OTROS; 
                end
                2'b10: begin end   // 2'b10: Solo Escritura (Ignorada, ya que está LLENO)
                2'b11: begin       // 2'b11: R/W (Lectura/Escritura - Mantiene LLENO)
                    rden        = 1'b1;
                    wren        = 1'b1;
                    rd_ptr_next = rd_ptr_reg + 1;
                    wr_ptr_next = wr_ptr_reg + 1;
                    count_next  = count_reg; 
                    next_state  = LLENO; 
                end
            endcase
        end
        default: next_state = VACIO; // Failsafe
    endcase
end

endmodule


