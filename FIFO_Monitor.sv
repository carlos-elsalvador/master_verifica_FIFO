import utilidades_pkg::*;

class FIFO_Monitor #(parameter int WIDTH = 8, parameter int DEPTH = 32);

  // Mailbox tipado
  typedef mailbox #(FIFO_Transaction #(WIDTH,DEPTH)) txn_mbx_t;

  // Pasos 2 y 3. Handles de transacción (original y clonada)
  FIFO_Transaction #(WIDTH,DEPTH) trx;
  FIFO_Transaction #(WIDTH,DEPTH) trx_clone;

  // Paso   4. Mailbox y cobertura
  txn_mbx_t          mbx;
  FIFO_Coverage #(WIDTH,DEPTH) cov;

  // Paso 5. Virtual interface (modport monitor)
  virtual fifo_if #(WIDTH,DEPTH).monitor vif;

  // -------- Constructor --------
  function new(virtual fifo_if #(WIDTH, DEPTH).monitor vif);
    this.vif       = vif;
    this.mbx       = new();  //Instanciar mailboxes
    this.trx       = new();  //Instanciar transacion
    this.trx_clone = new();
    this.cov       = new(mbx);
  endfunction

  // -------- Lanzar cobertura (opcional externo) --------
  task start_coverage();
    fork
      cov.run();
    join_none
  endtask

  // -------- Bucle de monitorización --------
  task run();
    // tomar muestras en cada posedge de CLOCK a través del clocking block
    forever begin
      @(vif.px); // equivalente a @(posedge CLOCK) con sampleo estable

      // Capturar snapshot desde el interface (mon)
      trx.RESET_N      = vif.px.RESET_N;
      trx.CLEAR_N      = vif.px.CLEAR_N;
      trx.WRITE        = vif.px.WRITE;
      trx.READ         = vif.px.READ;
      trx.DATA_IN      = vif.px.DATA_IN;
      trx.DATA_OUT     = vif.px.DATA_OUT;
      trx.F_FULL_N     = vif.px.F_FULL_N;
      trx.F_EMPTY_N    = vif.px.F_EMPTY_N;
      trx.USE_DW       = vif.px.USE_DW;

      // Clonar antes de publicar
      trx_clone = trx.clone();
      mbx.put(trx_clone);
    end
  endtask
endclass
