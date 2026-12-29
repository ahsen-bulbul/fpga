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