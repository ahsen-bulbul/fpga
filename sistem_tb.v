// ===== SİSTEM TESTİ (iş güvenliği tarafı) =====
module tb;
    reg clk = 0, reset = 1;
    reg sigara = 0, yasak_bolge = 0, dusen_insan = 0;
    wire [1:0] durum, new_events;

    sistem uut (.clk(clk), .reset(reset),
        .sigara(sigara), .yasak_bolge(yasak_bolge), .dusen_insan(dusen_insan),
        .durum(durum), .new_events(new_events));

    always #5 clk = ~clk;

    initial begin
        $dumpfile("sistem.vcd");
        $dumpvars(0, tb);
        $monitor("t=%0t reset=%b sigara=%b yasak=%b dusen=%b | durum=%b new_events=%0d",
                 $time, reset, sigara, yasak_bolge, dusen_insan, durum, new_events);
        #12 reset = 0;                              // olay yok: NORMAL
        #80 sigara = 1;                             // WARNING
        #80 sigara = 0;                             // NORMAL
        #80 yasak_bolge = 1;                        // CRITICAL
        #80 yasak_bolge = 0;                        // NORMAL
        #80 dusen_insan = 1;                        // CRITICAL
        #80 dusen_insan = 0; sigara = 1;            // WARNING
        #80 reset = 1;                              // NORMAL
        #80 $finish;
    end
endmodule
