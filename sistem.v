// ===== SİSTEM (iş güvenliği tarafı) =====
// sensörler -> parazit_filtresi -> is_guvenligi -> kontrol -> durum
module sistem(
    input clk, reset,
    input sigara, yasak_bolge, dusen_insan,
    output [1:0] durum,
    output [1:0] new_events        // olay sayacına gidecek
);
    wire g_warning, g_critical;

    // sensörler önce parazit filtresinden geçer (bu yüzden durum 6 clock kenarında değişir)
    wire sigara_t, yasak_t, dusen_t;
    parazit_filtresi f1 (.clk(clk), .reset(reset), .giris(sigara),      .temiz(sigara_t));
    parazit_filtresi f2 (.clk(clk), .reset(reset), .giris(yasak_bolge), .temiz(yasak_t));
    parazit_filtresi f3 (.clk(clk), .reset(reset), .giris(dusen_insan), .temiz(dusen_t));

    is_guvenligi u1 (.clk(clk), .reset(reset),
        .sigara(sigara_t), .yasak_bolge(yasak_t), .dusen_insan(dusen_t),
        .warning(g_warning), .critical(g_critical), .new_events(new_events));

    kontrol u3 (.clk(clk), .reset(reset),
        .g_warning(g_warning), .g_critical(g_critical),
        .durum(durum));
endmodule
