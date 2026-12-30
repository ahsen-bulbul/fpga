// ===== PARAZİT FİLTRESİ TESTİ =====
module tb;
    reg clk = 0, reset = 1, giris = 0;
    wire temiz;
    integer hata = 0, yukselme = 0, dusme = 0;
    integer onceki_dusme;

    parazit_filtresi uut (.clk(clk), .reset(reset), .giris(giris), .temiz(temiz));

    always #5 clk = ~clk;                        // yükselen kenarlar: 5, 15, 25...
    always @(posedge temiz) yukselme = yukselme + 1;   // temiz kaç kez 1 oldu
    always @(negedge temiz) dusme = dusme + 1;         // temiz kaç kez 0 oldu

    // denetçi: verilen sayıda clock bekler, temiz'i beklenenle karşılaştırır
    task bekle(input integer adet, input bek);
        begin
            repeat (adet) @(posedge clk);
            #1;
            $display("t=%0t reset=%b giris=%b | temiz=%b", $time, reset, giris, temiz);
            if (temiz !== bek) begin
                hata = hata + 1;
                $display("   HATA: temiz=%b olmaliydi", bek);
            end
        end
    endtask

    initial begin
        $dumpfile("filtre.vcd");
        $dumpvars(0, tb);

        bekle(1, 0);                             // reset
        reset = 0;

        // 1) kenara denk gelen kısa parazit: elenmeli
        @(negedge clk); #4 giris = 1; #2 giris = 0;
        bekle(5, 0);

        // 2) iki kenar arasındaki parazit: hiç görülmemeli
        @(posedge clk); #2 giris = 1; #2 giris = 0;
        bekle(5, 0);

        if (yukselme !== 0) begin
            hata = hata + 1;
            $display("   HATA: parazit cikisa yansidi");
        end

        // 3) uzun süren gerçek sinyal: 4. kenarda kabul edilmeli
        giris = 1;
        bekle(3, 0);
        bekle(1, 1);

        // sinyal bitince çıkış da 4. kenarda sıfırlanmalı
        giris = 0;
        bekle(3, 1);
        bekle(1, 0);

        // 4) sinyal açıkken reset: çıkış hemen sıfırlanmalı
        giris = 1;
        bekle(4, 1);
        reset = 1;
        bekle(1, 0);

        // 5) 2 clock süren darbe: ELENMEZ, filtrenin sınırı budur
        reset = 0;
        giris = 0;
        bekle(4, 0);
        @(negedge clk); giris = 1;
        repeat (2) @(negedge clk);     // iki yükselen kenarda 1 görülür
        giris = 0;
        bekle(1, 0);
        bekle(1, 1);                   // çıkışa geçti
        bekle(1, 1);
        bekle(1, 0);

        // 6) olay sürerken sinyal 1 clock kopuyor: çıkış hiç düşmemeli
        giris = 1;
        bekle(4, 1);
        onceki_dusme = dusme;
        @(negedge clk); giris = 0;
        @(negedge clk); giris = 1;     // yalnızca bir kenarda 0 görülür
        bekle(6, 1);

        if (dusme !== onceki_dusme) begin
            hata = hata + 1;
            $display("   HATA: kisa kopma cikisa yansidi");
        end

        if (hata == 0) $display("TUM TESTLER GECTI");
        else           $display("%0d HATA VAR", hata);
        $finish;
    end
endmodule
