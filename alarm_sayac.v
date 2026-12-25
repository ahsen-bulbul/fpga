module alarm_sayac(
    input clk, reset,
    input [1:0] durum,
    input [1:0] yeni_a, yeni_b,
    output reg yesil, sari, kirmizi, buzzer,
    output reg [7:0] sayac
);
    
    always @(*) begin
        yesil = 0; sari = 0; kirmizi = 0; buzzer = 0;
        case (durum)
            2'b00: yesil = 1;
            2'b01: sari = 1;
            2'b10: begin kirmizi=1; buzzer=1; end
            default: ;
        endcase
    end

    //olay sayacı
    always @(posedge clk) begin
        if (reset)
            sayac <= 0;
        else
            sayac <= sayac + yeni_a + yeni_b;
    end
endmodule






        