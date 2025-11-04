class FIFO_Driver #(parameter int WIDTH = 8, parameter int DEPTH = 32);

    virtual fifo_if manejar_puertos; // manejo de la interfaz

// Handles para RCSG_subir y RCSG_bajar
    utilidades_pkg::RCSG_subir #(WIDTH, DEPTH) subir_handle;
    utilidades_pkg::RCSG_bajar #(WIDTH, DEPTH) bajar_handle;

// Constructor
    function new(virtual fifo_if manejar_puertos_in);
        manejar_puertos = manejar_puertos_in;
        subir_handle    = new();     // Instanciación de las sub-clases
        bajar_handle    = new();
    endfunction


    // Reset asincrono controlado
    task reset_as();
        $display("[%0t] DRIVER: Aplicando reset asíncrono...", $time);        
        manejar_puertos.neg_event.RESET_N <= 1'b0;
        repeat (2) @(manejar_puertos.tx); // mantener bajo por 2 ciclos        
        manejar_puertos.neg_event.RESET_N <= 1'b1;
        $display("[%0t] DRIVER: Reset liberado", $time);                
    endtask

    // Solo escritura: llena la FIFO con datos aleatorios
    task solo_escritura();
    // 
    if (!subir_handle.randomize()) begin
        $display("randomization failed in RCSG_subir");
        $finish();
        end

        // Mostrar valores generados
        $display("[%0t] WRITE=%0b READ=%0b DATA=%0h FILL=%0d",
                 $time, subir_handle.enabler[1],
                 subir_handle.enabler[0],
                 subir_handle.data, subir_handle.fill_level);

    manejar_puertos.tx.WRITE   <= subir_handle.enabler[1];
    manejar_puertos.tx.READ    <= subir_handle.enabler[0];
    manejar_puertos.tx.DATA_IN <= subir_handle.data; 

    repeat(2) @(manejar_puertos.tx); // mantener activas por 2 ciclos        
    
    manejar_puertos.tx.WRITE <= 1'b0; //Desactivar senales
    manejar_puertos.tx.READ  <= 1'b0;    
    endtask

    // Solo lectura: vacia la FIFO
    task solo_lectura();
    // 
    if (!bajar_handle.randomize()) begin
        $display("randomization failed in RCSG_bajar");
        $finish();
        end


        $display("[%0t] WRITE=%0b READ=%0b (LECTURA) FILL=%0d",
                 $time, bajar_handle.enabler[1],
                 bajar_handle.enabler[0],
                 bajar_handle.fill_level);

    manejar_puertos.tx.WRITE   <= bajar_handle.enabler[1];//1'b0;//
    manejar_puertos.tx.READ    <= bajar_handle.enabler[0];//1'b1;//
    
    repeat(2) @(manejar_puertos.tx);    
    
    manejar_puertos.tx.WRITE <= 1'b0;
    manejar_puertos.tx.READ  <= 1'b0;    

    endtask

endclass
