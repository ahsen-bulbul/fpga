// Reset, sensörlerin önceki hallerini de siler. Reset kalktığında bir olay
// hâlâ sürüyorsa yeni başlamış sayılır ve new_events yeniden 1 olur.
// Sayaç da sıfırlandığı için süren olayın 1 olarak sayılması istenen davranıştır
module makine_izleme(
    input clk, reset,
    input sicaklik, titresim, motor_ariza,
    output reg warning, critical,
    output reg [1:0] new_events
);
    reg onceki_sic, onceki_tit, onceki_mot;  

    wire yeni_mot = motor_ariza & ~onceki_mot;
    wire yeni_sic = sicaklik & ~onceki_sic;
    wire yeni_tit = titresim & ~onceki_tit;

    always @(posedge clk) begin
        if (reset) begin
            warning    <= 0;
            critical   <= 0;
            new_events <= 0;
            onceki_sic <= 0;
            onceki_tit <= 0;
            onceki_mot <= 0;
        end else begin
            warning    <= sicaklik | titresim;
            critical   <= motor_ariza;
            new_events <= yeni_sic + yeni_tit + yeni_mot;
            onceki_mot <= motor_ariza; // şimdiki hali sakla
            onceki_sic <= sicaklik;
            onceki_tit <= titresim;
        end
    end
endmodule


// module makine_izleme(
//     input clk, reset,
//     input sicaklik, titresim, motor_ariza,
//     output reg warning, critical
// );
//     always @(posedge clk) begin
//         if (reset) begin
//             warning  <= 0;   // sıfırla
//             critical <= 0;   // sıfırla
//         end else begin
//             warning  <= sicaklik | titresim;   // sicaklik VEYA titresim
//             critical <= motor_ariza;   // motor_ariza
//         end
//     end
// endmodule