module tb;
    reg clk = 0, reset = 1;
    reg sigara = 0, yasak_bolge = 0, dusen_insan = 0;
    wire warning, critical;
    wire [1:0] new_events;

    is_guvenligi uut (.clk(clk), .reset(reset), .sigara(sigara),
        .yasak_bolge(yasak_bolge), .dusen_insan(dusen_insan),
        .warning(warning), .critical(critical), .new_events(new_events));

    always #5 clk = ~clk;

    initial begin
        $dumpfile("guvenlik.vcd");
        $dumpvars(0, tb);
        $monitor("t=%0t reset=%b sigara=%b yasak=%b dusen=%b | warning=%b critical=%b new_events=%0d",
                 $time, reset, sigara, yasak_bolge, dusen_insan, warning, critical, new_events);
        #12 reset = 0;
        #10 sigara = 1;                        // sigara
        #10 sigara = 0;
        #10 yasak_bolge = 1;                   // yasak bölge
        #10 dusen_insan = 1;                   // üstüne düşen insan
        #10 yasak_bolge = 0; dusen_insan = 0;  // hepsi pasif
        #20 $finish;
    end
endmodule
