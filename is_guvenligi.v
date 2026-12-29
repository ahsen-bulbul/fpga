// ===== İŞ GÜVENLİĞİ (clock'lu / sequential hali) =====
// Bu şekilde yazmanın artıları:
//  1) Yeni olayı algılar: clock sayesinde önceki değer saklanır, sinyal
//     açık kaldığı sürece sayaç tekrar tekrar artmaz (new_events).
//  2) Çıkışlar yalnızca clock kenarında değişir. İki kenar arasında kalan
//     parazit görülmez; tam kenara gelen parazit ise olay sayılır
//     (bunun için sistem.v'de parazit_filtresi kullanılır).
//  3) reset ile bilinen bir başlangıç durumuna döner.
// Eksisi: çıkış bir sonraki clock kenarını bekler.

module is_guvenligi(
    input clk, reset,
    input sigara, yasak_bolge, dusen_insan,
    output reg warning, critical,
    output reg [1:0] new_events   // toplam değil: bu clock'ta başlayan yeni olay sayısı (0-3)
);
    reg onceki_sig, onceki_yas, onceki_dus;

    // şimdi 1 VE önceden 0 ise: olay yeni başladı
    wire yeni_sig = sigara      & ~onceki_sig;
    wire yeni_yas = yasak_bolge & ~onceki_yas;
    wire yeni_dus = dusen_insan & ~onceki_dus;

    always @(posedge clk) begin
        if (reset) begin
            warning    <= 0;
            critical   <= 0;
            new_events <= 0;
            onceki_sig <= 0;
            onceki_yas <= 0;
            onceki_dus <= 0;
        end else begin
            warning    <= sigara;                      // sigara
            critical   <= yasak_bolge | dusen_insan;   // yasak bölge VEYA düşen insan
            new_events <= yeni_sig + yeni_yas + yeni_dus;
            onceki_sig <= sigara;                 // şimdiki hali sakla
            onceki_yas <= yasak_bolge;
            onceki_dus <= dusen_insan;
        end
    end
endmodule

// ===== assign'lı (combinational) olsaydı şöyle olurdu =====
// module is_guvenligi(
//     input  wire sigara, yasak_bolge, dusen_insan,
//     output wire warning, critical
// );
//     assign warning  = sigara;                     // sigara
//     assign critical = yasak_bolge | dusen_insan;  // yasak bölge VEYA düşen insan
// endmodule
//
// Artısı: kısa ve basit, çıkış clock beklemeden hemen değişir.
// Eksisi: hafızası yoktur, olayın yeni mi başladığını bilemez;
// bu yüzden olay sayacı için new_events üretemez.
