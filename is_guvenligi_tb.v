// ===== İŞ GÜVENLİĞİ MODÜLÜ TESTİ =====
module tb;
    reg clk = 0, reset = 1;
    reg sigara = 0, yasak_bolge = 0, dusen_insan = 0;
    wire warning, critical;
    wire [1:0] new_events;
    integer hata = 0;

    is_guvenligi uut (.clk(clk), .reset(reset), .sigara(sigara),
        .yasak_bolge(yasak_bolge), .dusen_insan(dusen_insan),
        .warning(warning), .critical(critical), .new_events(new_events));

    always #5 clk = ~clk;

    // denetçi: bir clock bekler, çıkışları beklenenle karşılaştırır
    task bekle(input bek_w, input bek_c, input [1:0] bek_ev);
        begin
            @(posedge clk); #1;
            $display("t=%0t reset=%b sigara=%b yasak=%b dusen=%b | warning=%b critical=%b new_events=%0d",
                     $time, reset, sigara, yasak_bolge, dusen_insan, warning, critical, new_events);
            if (warning !== bek_w || critical !== bek_c || new_events !== bek_ev) begin
                hata = hata + 1;
                $display("   HATA: beklenen warning=%b critical=%b new_events=%0d", bek_w, bek_c, bek_ev);
            end
        end
    endtask

    initial begin
        $dumpfile("guvenlik.vcd");
        $dumpvars(0, tb);

        bekle(0, 0, 0);                        // reset
        reset = 0;           bekle(0, 0, 0);   // olay yok

        // tek başına yasak bölge: CRITICAL
        yasak_bolge = 1;     bekle(0, 1, 1);
        yasak_bolge = 0;     bekle(0, 0, 0);

        // tek başına düşen insan: CRITICAL
        dusen_insan = 1;     bekle(0, 1, 1);
        dusen_insan = 0;     bekle(0, 0, 0);

        // 1) üç olay aynı anda başlıyor: 3
        sigara = 1; yasak_bolge = 1; dusen_insan = 1;
        bekle(1, 1, 3);

        // 2) olaylar açık kalıyor: tekrar sayılmaz
        bekle(1, 1, 0);
        bekle(1, 1, 0);
        sigara = 0; yasak_bolge = 0; dusen_insan = 0;
        bekle(0, 0, 0);

        // 3) kapanıp tekrar açılan olay yeniden sayılır
        sigara = 1;          bekle(1, 0, 1);
        sigara = 0;          bekle(0, 0, 0);
        sigara = 1;          bekle(1, 0, 1);

        // 4) sigara açıkken reset: önceki değer de silinir
        reset = 1;           bekle(0, 0, 0);
        reset = 0;           bekle(1, 0, 1);   // yeniden sayılmalı
        sigara = 0;          bekle(0, 0, 0);

        if (hata == 0) $display("TUM TESTLER GECTI");
        else           $display("%0d HATA VAR", hata);
        $finish;
    end
endmodule