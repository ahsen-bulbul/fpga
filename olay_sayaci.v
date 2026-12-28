module olay_sayaci(
    input clk, reset,
    input [1:0] yeni_a, yeni_b,
    output reg [7:0] sayac
);
    wire [8:0] toplam = sayac + yeni_a + yeni_b;

    always @(posedge clk) begin
        if (reset)
            sayac <= 0;
        else if (toplam > 255)
            sayac <= 255;          // üst sınırda dur
        else
            sayac <= toplam[7:0];
    end
endmodule