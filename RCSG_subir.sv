import utilidades_pkg::*;

class RCSG_subir #(parameter int WIDTH = 8, parameter int DEPTH = 32)
    extends RCSG_base #(WIDTH, DEPTH);

    function new();     // Constructor: llama al constructor base
        super.new();
    endfunction

    // Constraint adicional:
    // - Si la FIFO no está llena, favorecer escrituras
    // - Enabler = {write, read}
    constraint c_subir {
        if (fill_level < DEPTH)  // Si hay espacio, 
            enabler[1] == 1'b1;  // write enable activo
    }

endclass

