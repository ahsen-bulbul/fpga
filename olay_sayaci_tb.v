module olay_sayaci_tb;
    reg clk = 0, reset = 1;
    reg [1:0] yeni_a = 0, yeni_b = 0;   
    wire [7:0] sayac;               

    olay_sayaci uut (.clk(clk), .reset(reset),
        .yeni_a(yeni_a), .yeni_b(yeni_b), .sayac(sayac));

    always #5 clk = ~clk;

    initial begin
        $dumpfile("olay_sayaci.vcd");
        $dumpvars(0, olay_sayaci_tb);
        $monitor("t=%0t reset=%b a=%0d b=%0d | sayac=%0d",
                 $time, reset, yeni_a, yeni_b, sayac);
        #12 reset = 0;
        #10 yeni_a = 1;                // t=22:  1 olay
        #10 yeni_a = 0;                // t=32
        #10 yeni_a = 1; yeni_b = 2;    // t=42:  3 olay birden
        #10 yeni_a = 3; yeni_b = 3;    // t=52:  her clock'ta 6 olay
        #430 yeni_a = 0; yeni_b = 0;  // t=482: sayaç dolmuş olmalı
        #10 yeni_b = 1;                // t=492: doluyken yeni olay
        #10 yeni_b = 0;                // t=502
        #10 reset = 1;                 // t=512: sıfırla
        #10 $finish;
    end
endmodule