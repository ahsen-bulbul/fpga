// ===== SİSTEM (bütün modüllerin birleştiği yer) =====
// sensörler -> parazit_filtresi -> is_guvenligi / makine_izleme -> kontrol -> alarm
module sistem(
    input clk, reset,
    input sigara, yasak_bolge, dusen_insan,
    input sicaklik, titresim, motor_ariza,
    output yesil, sari, kirmizi, buzzer,
    output [7:0] sayac
);
    // filtrelenmiş sensörler (t_: temiz)
    wire t_sig, t_yas, t_dus, t_sic, t_tit, t_mot;

    // modüller arası kablolar (g_: güvenlik, m_: makine)
    wire g_warn, g_crit, m_warn, m_crit;
    wire [1:0] g_yeni, m_yeni, durum;

    // 1) her sensöre bir parazit filtresi
    parazit_filtresi f1 (.clk(clk), .reset(reset), .giris(sigara),      .temiz(t_sig));
    parazit_filtresi f2 (.clk(clk), .reset(reset), .giris(yasak_bolge), .temiz(t_yas));
    parazit_filtresi f3 (.clk(clk), .reset(reset), .giris(dusen_insan), .temiz(t_dus));
    parazit_filtresi f4 (.clk(clk), .reset(reset), .giris(sicaklik),    .temiz(t_sic));
    parazit_filtresi f5 (.clk(clk), .reset(reset), .giris(titresim),    .temiz(t_tit));
    parazit_filtresi f6 (.clk(clk), .reset(reset), .giris(motor_ariza), .temiz(t_mot));

    // 2) izleme modülleri
    is_guvenligi u1 (.clk(clk), .reset(reset),
        .sigara(t_sig), .yasak_bolge(t_yas), .dusen_insan(t_dus),
        .warning(g_warn), .critical(g_crit), .new_events(g_yeni));

    makine_izleme u2 (.clk(clk), .reset(reset),
        .sicaklik(t_sic), .titresim(t_tit), .motor_ariza(t_mot),
        .warning(m_warn), .critical(m_crit), .new_events(m_yeni));

    // 3) karar
    kontrol u3 (.clk(clk), .reset(reset),
        .g_warning(g_warn), .g_critical(g_crit),
        .m_warning(m_warn), .m_critical(m_crit), .durum(durum));

    // 4) çıkışlar
    alarm u4 (.durum(durum),
        .yesil(yesil), .sari(sari), .kirmizi(kirmizi), .buzzer(buzzer));

    olay_sayaci u5 (.clk(clk), .reset(reset),
        .yeni_a(g_yeni), .yeni_b(m_yeni), .sayac(sayac));
endmodule