//  Clase: FIFO_Enviroment. Entorno de verificación que integra
//  el Driver y el Monitor (con cobertura funcional).
import utilidades_pkg::*;
class FIFO_Enviroment #(parameter int WIDTH = 8, parameter int DEPTH = 32);

  // ======== Instancias de clases ========
  FIFO_Driver  #(WIDTH, DEPTH) FIFO_DRV;   // estimulación del DUT
  FIFO_Monitor #(WIDTH, DEPTH) FIFO_MON;   // monitorización y cobertura

  // ======== Constructor ========
  function new(
      virtual fifo_if #(WIDTH, DEPTH).driver vif_drv,
      virtual fifo_if #(WIDTH, DEPTH).monitor vif_mon
  );
    // Asocia los modports virtuales
    FIFO_DRV = new(vif_drv);
    FIFO_MON = new(vif_mon);
  endfunction

  // ======== Tarea para lanzar monitorización y cobertura ========
  task start_components();
    fork
      FIFO_MON.start_coverage(); // Lanza el proceso de cobertura
      FIFO_MON.run();            // Lanza el proceso de monitorización
    join_none
  endtask

endclass
