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

    always #5 clk = ~clk;

    initial begin
        $dumpfile("sistem.vcd");
        $dumpvars(0, sistem_tb);
        $monitor("t=%0t reset=%b | Y=%b S=%b K=%b buz=%b sayac=%0d",
                 $time, reset, yesil, sari, kirmizi, buzzer, sayac);
        #12 reset = 0;

        // 1) altı giriş tek tek
        #10 sigara = 1;        // t=22   -> sarı
        #80 sigara = 0;
        #80 yasak_bolge = 1;   // t=182  -> kırmızı
        #80 yasak_bolge = 0;
        #80 dusen_insan = 1;   // t=342  -> kırmızı
        #80 dusen_insan = 0;
        #80 sicaklik = 1;      // t=502  -> sarı
        #80 sicaklik = 0;
        #80 titresim = 1;      // t=662  -> sarı
        #80 titresim = 0;
        #80 motor_ariza = 1;   // t=822  -> kırmızı
        #80 motor_ariza = 0;

        // 2) uyarı + kritik birlikte, sonra yalnızca kritik biter
        #80 sicaklik = 1; motor_ariza = 1;   // t=982  -> kırmızı
        #80 motor_ariza = 0;                 // t=1062 -> sarı
        #80 sicaklik = 0;                    // t=1142 -> yeşil

        // 3) altı olay aynı anda: sayaç 6 artmalı
        #80 sigara = 1; yasak_bolge = 1; dusen_insan = 1;      // t=1222
            sicaklik = 1; titresim = 1; motor_ariza = 1;
        #80 sigara = 0; yasak_bolge = 0; dusen_insan = 0;      // t=1302
            sicaklik = 0; titresim = 0; motor_ariza = 0;

        // 4) olay sürerken reset
        #80 motor_ariza = 1;   // t=1382 -> kırmızı
        #80 reset = 1;         // t=1462 -> yeşil, sayaç 0
        #80 reset = 0;         // t=1542 -> arıza sürüyor, yeniden kırmızı
        #80 motor_ariza = 0;   // t=1622 -> yeşil
        #80 $finish;
    end
endmodule