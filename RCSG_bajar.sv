import utilidades_pkg::*;

class RCSG_bajar #(parameter int WIDTH = 8, parameter int DEPTH = 32)
    extends RCSG_base #(WIDTH, DEPTH);

    function new(); // Constructor: llama al constructor base
        super.new();
    endfunction

    // Constraint adicional:Si la FIFO no está vacía, favorecer lecturas
    constraint c_bajar {
        if (fill_level > 0)
            enabler[0] == 1'b1;  // read activo
            enabler[1] == 1'b0;  // write deshabilitado

    }

endclass
