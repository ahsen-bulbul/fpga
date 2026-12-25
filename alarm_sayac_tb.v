module tb;
    reg clk = 0, reset = 1;
    reg [1:0] durum = 0;                  // kaç bit?
    reg [1:0] yeni_a = 0, yeni_b = 0;     // kaç bit?
    wire yesil, sari, kirmizi, buzzer; // LED'ler ve buzzer
    wire [7:0] sayac;                     // kaç bit?

    alarm_sayac uut (.clk(clk),.reset(reset),.durum(durum),.yeni_a(yeni_a),.yeni_b(yeni_b),.yesil(yesil),.sari(sari),.kirmizi(kirmizi),.buzzer(buzzer),.sayac(sayac));

    always #5 clk = ~clk;

    initial begin
        $dumpfile("alarm.vcd");
        $dumpvars(0, tb);
        $monitor("t=%0t reset=%b durum=%b a=%0d b=%0d | Y=%b S=%b K=%b buz=%b sayac=%0d",
                 $time, reset, durum, yeni_a, yeni_b, yesil, sari, kirmizi, buzzer, sayac);
        #12 reset = 0;
        #10 durum = 2'b01; yeni_a = 1;               // t=22: uyarı, 1 olay
        #10 yeni_a = 0;                              // t=32
        #10 durum = 2'b10; yeni_a = 1; yeni_b = 2;   // t=42: kritik, 3 olay
        #10 yeni_a = 0; yeni_b = 0;                  // t=52
        #10 durum = 2'b00;                           // t=62: normale dön
        #10 reset = 1;                               // t=72
        #10 $finish;
    end
endmodule