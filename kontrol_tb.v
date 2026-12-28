// ===== KONTROL MODÜLÜ TESTİ =====
module tb;
    reg clk = 0, reset = 1;
    reg g_warning = 0, g_critical = 0, m_warning = 0, m_critical = 0;
    wire [1:0] durum;
    integer hata = 0, i;
    reg [1:0] beklenen;

    localparam NORMAL = 2'b00, WARNING = 2'b01, CRITICAL = 2'b10;

    kontrol uut (.clk(clk), .reset(reset),
        .g_warning(g_warning), .g_critical(g_critical),
        .m_warning(m_warning), .m_critical(m_critical), .durum(durum));

    always #5 clk = ~clk;

    // denetçi: bir clock bekler, durum'u beklenenle karşılaştırır
    task bekle(input [1:0] bek);
        begin
            @(posedge clk); #1;
            $display("t=%0t reset=%b gw=%b gc=%b mw=%b mc=%b | durum=%b",
                     $time, reset, g_warning, g_critical, m_warning, m_critical, durum);
            if (durum !== bek) begin
                hata = hata + 1;
                $display("   HATA: %b olmaliydi", bek);
            end
        end
    endtask

    initial begin
        $dumpfile("kontrol.vcd");
        $dumpvars(0, tb);

        bekle(NORMAL);                              // reset
        reset = 0;          bekle(NORMAL);          // hiçbir sinyal yok
        g_warning = 1;      bekle(WARNING);         // yalnızca uyarı
        m_critical = 1;     bekle(CRITICAL);        // uyarı + kritik
        m_critical = 0;     bekle(WARNING);         // kritik bitti, uyarı sürüyor
        g_warning = 0;      bekle(NORMAL);          // hepsi bitti
        g_critical = 1;     bekle(CRITICAL);        // yalnızca kritik
        g_critical = 0;

        // iki modülün uyarıları aynı anda
        g_warning = 1; m_warning = 1;    bekle(WARNING);
        g_warning = 0; m_warning = 0;

        // iki modülün kritikleri aynı anda
        g_critical = 1; m_critical = 1;  bekle(CRITICAL);

        // bütün girişler aynı anda
        g_warning = 1; m_warning = 1;    bekle(CRITICAL);

        // bütün girişler açıkken reset
        reset = 1;                       bekle(NORMAL);

        // 16 giriş kombinasyonunun tamamı: önce normal çalışma
        reset = 0;
        for (i = 0; i < 16; i = i + 1) begin
            {g_warning, g_critical, m_warning, m_critical} = i;
            if (g_critical | m_critical)     beklenen = CRITICAL;
            else if (g_warning | m_warning)  beklenen = WARNING;
            else                             beklenen = NORMAL;
            bekle(beklenen);
        end

        // sonra reset açıkken: hepsinde NORMAL olmalı
        reset = 1;
        for (i = 0; i < 16; i = i + 1) begin
            {g_warning, g_critical, m_warning, m_critical} = i;
            bekle(NORMAL);
        end

        if (hata == 0) $display("TUM TESTLER GECTI");
        else           $display("%0d HATA VAR", hata);
        $finish;
    end
endmodule