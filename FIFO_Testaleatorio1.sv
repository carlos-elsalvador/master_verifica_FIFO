import utilidades_pkg::*;

class FIFO_Testaleatorio1 #(parameter int WIDTH = 8, parameter int DEPTH = 32);


    FIFO_Enviroment FIFO_ENV;         // Handle a la clase environmet
    virtual fifo_if #(WIDTH, DEPTH).driver  manejar_fifo1;     //Driver
    virtual fifo_if #(WIDTH, DEPTH).monitor manejar_fifo1_mon; //Monitor

// ======== Constructor ========
    function new(
        virtual fifo_if #(WIDTH, DEPTH).driver  vif_drv,
        virtual fifo_if #(WIDTH, DEPTH).monitor vif_mon
    );
      manejar_fifo1     = vif_drv;
      manejar_fifo1_mon = vif_mon;
      FIFO_ENV          = new(manejar_fifo1, manejar_fifo1_mon);
    endfunction

    // ======== Tarea principal ========
    task run_pruebas_preliminares();
    int N = 1000;

    $display("[%0t] === INICIO TEST PRELIMINAR ===", $time);

    // Crear el entorno con ambos modports
    FIFO_ENV = new(manejar_fifo1, manejar_fifo1_mon);

    // Lanzar monitorización y cobertura funcional en paralelo
    FIFO_ENV.start_components();

    // Reset asíncrono de la FIFO
    FIFO_ENV.FIFO_DRV.reset_as();

    // Escritura+sobre escritura
    $display("[%0t] --- Fase 1: Escrituras ---", $time);
    repeat (DEPTH+2) FIFO_ENV.FIFO_DRV.solo_escritura();//LLENADO
                   FIFO_ENV.FIFO_DRV.solo_escritura();//OVERFLOW
    // Lectura+lectura vacio
    $display("[%0t] --- Fase 2: Lecturas ---", $time);
    repeat (DEPTH+2) FIFO_ENV.FIFO_DRV.solo_lectura();
                   FIFO_ENV.FIFO_DRV.solo_lectura();
    // Tiempo extra para que el monitor procese muestras
    repeat (10) @(posedge manejar_fifo1.tx);
    // Mostrar cobertura
    $display("[%0t] Cobertura total: %0.2f %%", $time, $get_coverage());
    $display("[%0t] === FIN TEST COBERTURA FUNCIONAL ===", $time);
  
  endtask

     //Método que sería lo más parecido a un caso de test de nuestro testbench original, 
     //con la diferencia de que utilizamos en lugar de unos tasks anidados, unos métodos de clases anidadas

    // task run_pruebas_preliminares();
    // FIFO_ENV.FIFO_DEV.reset_as();        //resent asincrono.
    // repeat (10) begin
    // FIFO_ENV.FIFO_DEV.solo_escritura();    //Prueba de solo escritura.
    // end
    // FIFO_ENV.FIFO_DEV.solo_lectura();      //Prueba de solo lectura.
    // // FIFO_ENV.FIFO_DEV.escritura_lectura(); //Prueba de escritura y
    // endtask

//     task run_pruebas_preliminares();
//     int N = 32;
//     $display("[%0t] === INICIO TEST PRELIMINAR ===", $time);
//     FIFO_ENV.FIFO_DEV.reset_as();
//     // --- FASE 1: ESCRITURAS ---
//     $display("[%0t] --- Fase 1: Escrituras ---", $time);
//     repeat (N) begin
//         if (manejar_fifo1.F_FULL_N == 0) begin
//             $display("[%0t] FIFO LLENA — se interrumpen las escrituras", $time);
//             break;
//         end
//         FIFO_ENV.FIFO_DEV.solo_escritura();
//         @(posedge manejar_fifo1.CLOCK);
//     end
//     // --- FASE 2: LECTURAS ---
//     $display("[%0t] --- Fase 2: Lecturas ---", $time);
//     repeat (N) begin
//         if (manejar_fifo1.F_EMPTY_N == 0) begin
//             $display("[%0t] FIFO VACIA — se interrumpen las lecturas", $time);
//             break;
//         end
//         FIFO_ENV.FIFO_DEV.solo_lectura();
//         @(posedge manejar_fifo1.CLOCK);
//     end
//     $display("[%0t] Ultimo READ detectado, esperando dato final...", $time);
//     repeat (3) @(posedge manejar_fifo1.CLOCK);
//     $display("[%0t] DATA_OUT final = %h USE_DW=%0d",
//               $time, manejar_fifo1.DATA_OUT, manejar_fifo1.USE_DW);      
//     $display("[%0t] === FIN TEST PRELIMINAR ===", $time);
// endtask
   

endclass
