class RCSG_base #(
    parameter int WIDTH = 8,
    parameter int DEPTH = 32
) ;
// define address/count width from DEPTH
localparam int ADDRESS = $clog2(DEPTH+1)-1;

//Propiedades
// 1 variables rand
rand bit [WIDTH-1:0] data;  // 1.1 datos
rand bit [1:0] enabler;     // 1.2 enabler {write, read}
// 2 constraint para datos que no excluye ningun valor
constraint cualquier_data {data inside {[0:(2**WIDTH)-1]};} //todos los valores posibles de data
// 3 propiedad para clear
bit clear; 
// 4 variable estática para grado de llenado
static int fill_level=0; 
// 5 Control de situaciones ilegales
constraint impide_lectura_vacio {if (fill_level == 0) enabler[0] == 1'b0;} // no leer si esta vacía
constraint impide_escritura_lleno {if (fill_level == DEPTH) enabler[1] == 1'b0;} // no escribir si llena

// Métodos
// 1 constructor
function new();
    clear = 0;
endfunction
// 2 calculo del estado de la FIFO
function void update_state();
    if (clear) begin
        fill_level = 0; // Reset sincrónico
    end else begin
        case ({enabler[1], enabler[0]}) // {write, read}
            2'b10: if (fill_level < DEPTH) fill_level++; // escritura
            2'b01: if (fill_level > 0)     fill_level--; // lectura
            default: /* 2'b00 or 2'b11 */ ;
        endcase
    end
endfunction
// 3 Función para resetear grado de llenado (por completo)
    function void reset_fill_level();
        fill_level = 0;
    endfunction
// 4 post_randomize: se llama después de cada randomize()
    function void post_randomize();         // Si se activa clear, resetear FIFO
        if (clear) reset_fill_level();
        else update_state();
    endfunction

endclass