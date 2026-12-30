// ===== SİSTEM TESTİ (bütün modüller birlikte) =====
module sistem_tb;
    reg clk = 0, reset = 1;
    reg sigara = 0, yasak_bolge = 0, dusen_insan = 0;
    reg sicaklik = 0, titresim = 0, motor_ariza = 0;
    wire yesil, sari, kirmizi, buzzer;
    wire [7:0] sayac;

    sistem uut (.clk(clk), .reset(reset),
        .sigara(sigara), .yasak_bolge(yasak_bolge), .dusen_insan(dusen_insan),
        .sicaklik(sicaklik), .titresim(titresim), .motor_ariza(motor_ariza),
        .yesil(yesil), .sari(sari), .kirmizi(kirmizi),
        .buzzer(buzzer), .sayac(sayac));

    integer hata = 0;

    // denetçi: LED'leri, buzzer'ı ve sayacı beklenenle karşılaştırır
    task kontrol_et(input [3:0] bek_cikis, input [7:0] bek_sayac);
        if ({yesil, sari, kirmizi, buzzer} !== bek_cikis || sayac !== bek_sayac) begin
            hata = hata + 1;
            $display("   HATA t=%0t: Y,S,K,buz=%b sayac=%0d | beklenen %b sayac=%0d",
                     $time, {yesil, sari, kirmizi, buzzer}, sayac, bek_cikis, bek_sayac);
        end
    endtask

    // 80 birim (8 clock) bekleyip denetler
    task bekle(input [3:0] bek_cikis, input [7:0] bek_sayac);
        begin
            #80;
            kontrol_et(bek_cikis, bek_sayac);
        end
    endtask

    // çıkış desenleri: {yesil, sari, kirmizi, buzzer}
    localparam YESIL = 4'b1000, SARI = 4'b0100, KIRMIZI = 4'b0011;

    always #5 clk = ~clk;

    initial begin
        $dumpfile("sistem.vcd");
        $dumpvars(0, sistem_tb);
        $monitor("t=%0t reset=%b | Y=%b S=%b K=%b buz=%b sayac=%0d",
                 $time, reset, yesil, sari, kirmizi, buzzer, sayac);
        #12 reset = 0;

        // 1) altı giriş tek tek
        #10 sigara = 1;        // t=22
        #44 kontrol_et(YESIL, 0);   // 5 clock sonra henüz değişmemeli
        #10 kontrol_et(SARI, 1);    // 6. clock'ta sarı ve sayaç 1
        #26 sigara = 0;
        bekle(YESIL, 1);   yasak_bolge = 1;   // t=182
        bekle(KIRMIZI, 2); yasak_bolge = 0;
        bekle(YESIL, 2);   dusen_insan = 1;   // t=342
        bekle(KIRMIZI, 3); dusen_insan = 0;
        bekle(YESIL, 3);   sicaklik = 1;      // t=502
        bekle(SARI, 4);    sicaklik = 0;
        bekle(YESIL, 4);   titresim = 1;      // t=662
        bekle(SARI, 5);    titresim = 0;
        bekle(YESIL, 5);   motor_ariza = 1;   // t=822
        bekle(KIRMIZI, 6); motor_ariza = 0;

        // 2) uyarı + kritik birlikte, sonra yalnızca kritik biter
        bekle(YESIL, 6);   sicaklik = 1; motor_ariza = 1;   // t=982
        bekle(KIRMIZI, 8); motor_ariza = 0;                 // t=1062
        bekle(SARI, 8);    sicaklik = 0;                    // t=1142

        // 3) altı olay aynı anda: sayaç 6 artmalı
        bekle(YESIL, 8);
        sigara = 1; yasak_bolge = 1; dusen_insan = 1;      // t=1222
        sicaklik = 1; titresim = 1; motor_ariza = 1;
        bekle(KIRMIZI, 14);
        sigara = 0; yasak_bolge = 0; dusen_insan = 0;      // t=1302
        sicaklik = 0; titresim = 0; motor_ariza = 0;

        // 4) olay sürerken reset
        bekle(YESIL, 14);   motor_ariza = 1;   // t=1382
        bekle(KIRMIZI, 15); reset = 1;         // t=1462
        bekle(YESIL, 0);    reset = 0;         // t=1542 -> arıza sürüyor
        bekle(KIRMIZI, 1);  motor_ariza = 0;   // t=1622
        bekle(YESIL, 1);

        if (hata == 0) $display("TUM TESTLER GECTI");
        else           $display("%0d HATA VAR", hata);
        $finish;
    end
endmodule
