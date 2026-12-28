module alarm_tb;
    reg [1:0] durum = 2'b00;
    wire yesil, sari, kirmizi, buzzer;

    alarm uut (.durum(durum), .yesil(yesil), .sari(sari),
        .kirmizi(kirmizi), .buzzer(buzzer));

    initial begin
        $dumpfile("alarm.vcd");
        $dumpvars(0, alarm_tb);
        $monitor("t=%0t durum=%b | Y=%b S=%b K=%b buz=%b",
                 $time, durum, yesil, sari, kirmizi, buzzer);
        #10 durum = 2'b01;    // WARNING
        #10 durum = 2'b10;    // CRITICAL
        #10 durum = 2'b11;   // geçersiz durum
        #10 durum = 2'b00;   // NORMAL
        #10 $finish;
    end
endmodule