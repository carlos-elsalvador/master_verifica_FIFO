import utilidades_pkg::*;

class FIFO_Coverage #(parameter int WIDTH = 8, parameter int DEPTH = 32);

// localparam int ADDR_W = $clog2(DEPTH+1);

  // Handle a transacción. Apunta al objeto recibido por mailbox
  FIFO_Transaction #(WIDTH,DEPTH) tr_h;

  // Mailbox tipado a handles de FIFO_Transaction. Garantiza envio/recibo de 
  // handles de tipo correcto (parametrizados con los mismos WIDTH/DEPTH)
  typedef mailbox #(FIFO_Transaction #(WIDTH,DEPTH)) txn_mbx_t;
  txn_mbx_t mbx;

  // ------- Covergroup embebido (se construye en new) -------
  covergroup fifo_cg with function sample(FIFO_Transaction #(WIDTH,DEPTH) tr);
    // Grado de llenado
    grado_llenado: coverpoint tr.USE_DW {
      bins vacio       = {0};
      bins lleno       = {DEPTH};
      bins intermedio[] = {[1:DEPTH-1]};
    }

    // Flags (mapeo a 2b: {empty, full}, activas en bajo)
    flags: coverpoint { (tr.F_EMPTY_N==1'b0), (tr.F_FULL_N==1'b0) } {
      bins flag_vacio       = {2'b10}; // empty=1, full=0
      bins flag_lleno       = {2'b01}; // empty=0, full=1
      bins flag_intermedio  = {2'b00}; // empty=0, full=0
      illegal_bins invalido = {2'b11}; // empty=1, full=1 (inválido)
    }

    // Operación RW (2b: {READ, WRITE})
    rw: coverpoint { tr.READ, tr.WRITE } {
      bins solo_lectura       = {2'b10};
      bins solo_escritura     = {2'b01};
      bins lectura_y_escritura= {2'b11};
      bins nada               = {2'b00};
    }

    // Cross “normal”: ignora combinaciones no admisibles
    estados_normales: cross grado_llenado, rw {
      ignore_bins no_escribir_lleno =
        binsof(grado_llenado.lleno) && binsof(rw.solo_escritura);
      ignore_bins no_leer_vacio =
        binsof(grado_llenado.vacio) && binsof(rw.solo_lectura);
    }

    // Cross de casos especiales con flags intermedios
    casos_especiales: cross rw, flags {
      bins en_intermedio = binsof(flags.flag_intermedio);
    }
  endgroup

  // ------- Constructor -------
  function new(txn_mbx_t mbx_arg);
    this.mbx = mbx_arg;
    fifo_cg = new(); // construir covergroup embebido
  endfunction

  // ------- Tarea de muestreo continuo -------
  task run();
    forever begin
      mbx.get(tr_h);              // get bloqueante
      fifo_cg.sample(tr_h);       // muestreo sobre tr_h
    end
  endtask
endclass
