// ===== PARAZİT FİLTRESİ =====
// Sensör sinyalini hemen kabul etmez: art arda iki clock'ta aynı görürse
// çıkışa yansıtır. Kenara denk gelen kısa parazit böylece elenir.
// Bedeli: çıkış gecikir; çok kısa gerçek olaylar da elenebilir.
module parazit_filtresi(
    input clk, reset,
    input giris,          // ham sensör sinyali
    output reg temiz      // filtrelenmiş sinyal
);
    reg s1, s2, s3;

    always @(posedge clk) begin
        if (reset) begin
            s1 <= 0; s2 <= 0; s3 <= 0; temiz <= 0;
        end else begin
            s1 <= giris;               // synchronizer: ilk flip-flop
            s2 <= s1;                  // synchronizer: ikinci flip-flop
            s3 <= s2;                  // bir önceki örnek
            if (s2 == s3) temiz <= s2; // iki örnek aynıysa kabul et
        end
    end
endmodule
