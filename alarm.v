// ÇIKIŞ TABLOSU
// durum | anlamı        | yesil sari kirmizi buzzer
//  00   | NORMAL        |   1    0     0      0
//  01   | WARNING       |   0    1     0      0
//  10   | CRITICAL      |   0    0     1      1
//  11   | GEÇERSİZ      |   0    1     1      1
//
// Geçersiz durumda sarı ve kırmızı birlikte yanar. Normal çalışmada ikisi hiç
// birlikte yanmadığı için sistem hatası olduğu anlaşılır. Hepsi sönük olsaydı
// cihaz kapalı sanılabilirdi. Buzzer dikkat çekmek için açıktır.

module alarm(
    input [1:0] durum,
    output reg yesil, sari, kirmizi, buzzer
);
    always @(*) begin
        yesil = 0; sari = 0; kirmizi = 0; buzzer = 0;
        case (durum)
            2'b00: yesil = 1;
            2'b01: sari = 1;
            2'b10: begin kirmizi=1; buzzer=1; end
            default: begin sari = 1; kirmizi = 1; buzzer = 1; end 
        endcase
    end

endmodule