class FIFO_Driver #(parameter int WIDTH = 8, parameter int DEPTH = 32);

// class FIFO_Driver;
    virtual fifo_if manejar_puertos;

// Handles para RCSG_subir y RCSG_bajar
    utilidades_pkg::RCSG_subir #(WIDTH, DEPTH) subir_handle;
    utilidades_pkg::RCSG_bajar #(WIDTH, DEPTH) bajar_handle;

// Constructor
    function new(virtual fifo_if manejar_puertos_in);
        manejar_puertos = manejar_puertos_in;
        subir_handle    = new();     // Instanciación de los generadores de estímulos
        bajar_handle    = new();
    endfunction

// Método para favorecer escritura sobre lectura
    task estimulo_favorecer_escritura();
    // 
    if (!subir_handle.randomize()) begin
        $display("randomization failed");
        $finish();
        end
    manejar_puertos.WRITE   <= subir_handle.enabler[1];
    manejar_puertos.READ    <= subir_handle.enabler[0];
    @(manejar_puertos.tx);
    manejar_puertos.RESET_N <= 1'b0;
    endtask

    // Método para favorecer lectura sobre escritura
    task estimulo_favorecer_lectura();
    // 
    if (!bajar_handle.randomize()) begin
        $display("randomization failed");
        $finish();
        end
    manejar_puertos.WRITE   <= subir_handle.enabler[0];
    manejar_puertos.READ    <= subir_handle.enabler[1];
    @(manejar_puertos.tx);    
    manejar_puertos.RESET_N <= 1'b0;
    endtask

    task RRESET();
        manejar_puertos.RESET_N <= 1'b0;
        @(manejar_puertos.tx);    
        manejar_puertos.RESET_N <= 1'b1;        
    endtask

endclass
