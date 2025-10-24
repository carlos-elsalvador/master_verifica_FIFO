import utilidades_pkg::*;

class FIFO_Enviroment #(parameter int WIDTH = 8, parameter int DEPTH = 32);

    // Declarar y crear un objeto de tipo driver
    virtual fifo_if.driver  manejar_puertos;
    // virtual fifo_if.monitor manejar_monitor;    
    FIFO_Driver FIFO_DEV;

    // Constructor (constructor con un argumento de tipo virtual interface)
    function new(virtual fifo_if.driver manejar_puertos_in);
        manejar_puertos = manejar_puertos_in;
        FIFO_DEV  = new(manejar_puertos);
    endfunction

endclass

