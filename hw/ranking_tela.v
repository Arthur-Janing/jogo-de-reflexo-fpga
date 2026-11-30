// ranking_tela.v
// Guarda o ranking que o Nios manda pelo PIO "ranking" e desenha o podio
// (os 3 melhores tempos) numa faixa embaixo da tela do monitor.
// O ranking completo (5 posicoes) continua no terminal.
//
// Como o Nios manda: ele escreve no PIO um numero de 32 bits assim
//   bits 18..16 = posicao (0 = 1o lugar, 1 = 2o, ...)
//   bits 15..0  = tempo em BCD (igual ao do display), ou FFFF = posicao vazia
// O hardware copia o valor pra memoria da posicao indicada (so guarda as 3 primeiras).
//
// Na tela cada posicao e um cartao de 213 pixels de largura (3 x 213 = 639):
//   [ 1 - 0.243 ]  [ 2 - 0.251 ]  [ 3 - 0.310 ]
// O numero da posicao sai na cor da medalha: ouro, prata e bronze.

module ranking_tela (
    input  wire        clk,
    input  wire [31:0] dado,        // vem do PIO ranking
    input  wire [9:0]  x,
    input  wire [9:0]  y,
    output wire        no_cartao,   // pixel dentro de um cartao (fundo)
    output wire [1:0]  medalha,     // pixel do numero da posicao: 1 = ouro, 2 = prata, 3 = bronze
    output wire        no_tempo     // pixel do tempo (digitos, ponto e tracinho)
);

    // memoria das 3 posicoes (comeca tudo vazio)
    reg [15:0] tempo_pos [0:2];
    initial begin
        tempo_pos[0] = 16'hFFFF;
        tempo_pos[1] = 16'hFFFF;
        tempo_pos[2] = 16'hFFFF;
    end

    always @(posedge clk) begin
        if (dado[18:16] < 3)
            tempo_pos[dado[18:16]] <= dado[15:0];
    end

    // faixa do podio: cartoes nas linhas 392 a 467, digitos nas linhas 410 a 449
    localparam YC = 392;   // topo do cartao
    localparam YD = 410;   // topo dos digitos

    wire [2:0] cartao_aceso;
    wire [2:0] pos_acesa;
    wire [2:0] tempo_aceso;

    genvar i;
    generate
        for (i = 0; i < 3; i = i + 1) begin : posicao
            localparam X = i * 213;
            localparam [3:0] NUMERO = i + 1;   // 1o, 2o e 3o lugar

            wire [15:0] t     = tempo_pos[i];
            wire        vazio = (t == 16'hFFFF);

            // segmentos de cada digito
            wire [6:0] s_pos, s3, s2, s1, s0;
            decod_7seg d_pos (.digito(NUMERO),    .seg(s_pos));
            decod_7seg d3    (.digito(t[15:12]),  .seg(s3));
            decod_7seg d2    (.digito(t[11:8]),   .seg(s2));
            decod_7seg d1    (.digito(t[7:4]),    .seg(s1));
            decod_7seg d0    (.digito(t[3:0]),    .seg(s0));

            // digitos de 24 x 40 pixels, segmento de 5
            wire a_pos, a3, a2, a1, a0;
            digito_tela #(.X0(X + 20),  .Y0(YD), .L(24), .A(40), .G(5)) g_pos (.x(x), .y(y), .seg(s_pos), .aceso(a_pos));
            digito_tela #(.X0(X + 74),  .Y0(YD), .L(24), .A(40), .G(5)) g3    (.x(x), .y(y), .seg(s3),    .aceso(a3));
            digito_tela #(.X0(X + 110), .Y0(YD), .L(24), .A(40), .G(5)) g2    (.x(x), .y(y), .seg(s2),    .aceso(a2));
            digito_tela #(.X0(X + 140), .Y0(YD), .L(24), .A(40), .G(5)) g1    (.x(x), .y(y), .seg(s1),    .aceso(a1));
            digito_tela #(.X0(X + 170), .Y0(YD), .L(24), .A(40), .G(5)) g0    (.x(x), .y(y), .seg(s0),    .aceso(a0));

            // tracinho entre a posicao e o tempo, e o ponto depois do primeiro digito
            wire traco = (x >= X + 52)  && (x < X + 64)  && (y >= YD + 18) && (y < YD + 23);
            wire ponto = (x >= X + 101) && (x < X + 106) && (y >= YD + 35) && (y < YD + 40);

            assign cartao_aceso[i] = ~vazio && (x >= X + 8) && (x < X + 205) && (y >= YC) && (y < YC + 76);
            assign pos_acesa[i]    = ~vazio & a_pos;
            assign tempo_aceso[i]  = ~vazio & (a3 | a2 | a1 | a0 | ponto | traco);
        end
    endgenerate

    assign no_cartao = |cartao_aceso;
    assign medalha   = pos_acesa[0] ? 2'd1 :
                       pos_acesa[1] ? 2'd2 :
                       pos_acesa[2] ? 2'd3 : 2'd0;
    assign no_tempo  = |tempo_aceso;

endmodule
