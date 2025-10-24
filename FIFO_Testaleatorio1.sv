import utilidades_pkg::*;

class FIFO_Testaleatorio1 #(parameter int WIDTH = 8, parameter int DEPTH = 32);

    // declarar y crear un objeto de tipo environmet
    virtual fifo_if manejar_fifo1;
    FIFO_Enviroment FIFO_ENV;

    // Constructor (constructor con un argumento de tipo virtual interface)
    function new(virtual fifo_if manejar_fifo2);
        manejar_fifo1 = manejar_fifo2;
    endfunction

    //  Método que sería lo más parecido a un caso de test de nuestro testbench original, 
    //  con la diferencia de que utilizamos en lugar de unos tasks anidados, unos métodos de clases anidadas

    task t1();
    FIFO_ENV.FIFO_DEV.RRESET();    
    endtask

    // function void test1();
    // begin
    // FIFO_ENV.FIFO_DEV.RRESET();    
    // end
    // endfunction 
endclass
