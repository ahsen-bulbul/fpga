module makine_izleme_tb;   
    reg clk = 0,reset=1;
    reg sicaklik=0,titresim=0,motor_ariza=0;//degerleri biz veriyoruz o yuzden reg
    wire warning,critical;
    wire [1:0] new_events;

    makine_izleme uut (.clk(clk), .reset(reset), .sicaklik(sicaklik)
    , .titresim(titresim), .motor_ariza(motor_ariza), .warning(warning), .critical(critical), .new_events(new_events));

    always #5 clk = ~clk;      // clock 5'te bir tersine döner
    initial begin
        $dumpfile("makine.vcd");
        $dumpvars(0, makine_izleme_tb);
        $monitor("t=%0t reset=%b sicaklik=%b titresim=%b motor_ariza=%b warning=%b critical=%b new_events=%b", $time, reset, sicaklik, titresim, motor_ariza, warning, critical, new_events);
        #12 reset = 0;
        #10 sicaklik = 1;                  // t=22
        #10 sicaklik = 0;                  // t=32
        #10 motor_ariza=1;                 // t=42: motor arızası başlasın
        #10 titresim=1;                    // t=52: titreşim de başlasın
        #10 motor_ariza = 0; titresim = 0; // t=62
        #10 sicaklik = 1; titresim = 1; motor_ariza = 1;         // t=72
        #20 sicaklik = 0; titresim = 0; motor_ariza = 0;  // t=92:  hepsi pasif
        #10 titresim = 1;       // t=102: yalnızca titreşim
        #20 titresim = 0;       // t=122
        #10 motor_ariza = 1;    // t=132: arıza başladı
        #20 reset = 1;          // t=152: olay sürerken reset
        // Reset, onceki_mot'u da siler. Arıza hâlâ sürdüğü için modül onu
        // yeni başlamış sayar ve new_events yeniden 1 olur. Sayaç da sıfırlandığından
        // süren arızanın 1 olarak sayılması istenen davranıştır.
        #20 reset = 0;          // t=172: arıza hâlâ sürüyor
        #20 $finish;
    end
endmodule
        
