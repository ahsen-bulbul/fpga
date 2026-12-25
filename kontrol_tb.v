// ===== KONTROL MODÜLÜ TESTİ =====
// Girişleri belirli zamanlarda değiştirip durum çıkışını izler.
module tb;
    // girişleri biz veriyoruz (reg), çıkışı yalnızca izliyoruz (wire)
    reg clk = 0, reset = 1;
    reg g_warning = 0, g_critical = 0, m_warning = 0, m_critical = 0;
    wire [1:0] durum;

    kontrol uut (.clk(clk), .reset(reset),
        .g_warning(g_warning), .g_critical(g_critical),
        .m_warning(m_warning), .m_critical(m_critical), .durum(durum));

    always #5 clk = ~clk;       // periyot 10 birim

    // senaryo (yorumlar beklenen durumu gösterir)
    initial begin
        $dumpfile("kontrol.vcd");
        $dumpvars(0, tb);
        $monitor("t=%0t reset=%b gw=%b gc=%b mw=%b mc=%b | durum=%b",
                 $time, reset, g_warning, g_critical, m_warning, m_critical, durum);
        #12 reset = 0;
        #10 g_warning = 1;                  // WARNING
        #10 m_critical = 1;                 // ikisi birden: CRITICAL öncelikli
        #10 m_critical = 0;                 // tekrar WARNING
        #10 g_warning = 0;                  // NORMAL
        #10 g_critical = 1;                 // CRITICAL
        #10 reset = 1;                      // NORMAL
        #20 $finish;
    end
endmodule
