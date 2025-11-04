import utilidades_pkg::*;

class RCSG_subir #(parameter int WIDTH = 8, parameter int DEPTH = 32)
    extends RCSG_base #(WIDTH, DEPTH);

    function new();     // Constructor: llama al constructor base
        super.new();
    endfunction

    // Constraint adicional: Si la FIFO no está llena, favorecer escrituras
    // Si hay espacio,  write enable activo. Enabler = {write, read}  
    constraint c_subir {
        if (fill_level < DEPTH){  
            enabler[1] == 1'b1; //write
            enabler[0] == 1'b0; //read deshabilitado 
        }
    }

endclass

