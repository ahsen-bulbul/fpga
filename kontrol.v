// ===== KONTROL (KARAR MEKANİZMASI) =====
// İki modülden gelen uyarı ve kritik sinyallerine bakıp sistemin durumunu seçer.
// Öncelik sırası: reset > CRITICAL > WARNING > NORMAL
module kontrol(
    input clk, reset,
    input g_warning, g_critical,   // iş güvenliğinden
    input m_warning, m_critical,   // makine izlemeden
    output reg [1:0] durum
);
    // alarm_sayac modülü de aynı kodları kullanır
    localparam NORMAL = 2'b00, WARNING = 2'b01, CRITICAL = 2'b10;

    // karar her clock kenarında yenilenir
    always @(posedge clk) begin
        if (reset)                        durum <= NORMAL;
        else if (g_critical | m_critical) durum <= CRITICAL;  // kritik her zaman öncelikli
        else if (g_warning  | m_warning)  durum <= WARNING;
        else                              durum <= NORMAL;
    end
endmodule
