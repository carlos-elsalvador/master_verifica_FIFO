module FIFO_top_duv #(
    parameter int WIDTH = 8,
    parameter int DEPTH = 32
)(
    fifo_if.duv bus   // Conexión mediante modport "duv"
);

    // Instanciación de la FIFO síncrona bajo verificación
    synchronous_fifo_ram #(
        .WIDTH(WIDTH),
        .DEPTH(DEPTH)
    ) dut_fifo (
        .CLOCK     (bus.CLOCK),
        .RESET_N   (bus.RESET_N),
        .CLEAR_N   (bus.CLEAR_N),
        .DATA_IN   (bus.DATA_IN),
        .READ      (bus.READ),
        .WRITE     (bus.WRITE),
        .DATA_OUT  (bus.DATA_OUT),
        .USE_DW    (bus.USE_DW),
        .F_EMPTY_N (bus.F_EMPTY_N),
        .F_FULL_N  (bus.F_FULL_N)
    );

endmodule

