// digito_tela.v
// Desenha um digito de 7 segmentos grande no monitor.
// Recebe o mesmo padrao de segmentos que vai pro display da placa
// (0 = aceso, ordem g f e d c b a) e diz se o pixel (x, y) cai
// em cima de um segmento aceso.
//
// O tamanho e configuravel. O padrao (digito grande do meio da tela) e
// 100 x 180 pixels com segmentos de 16 de grossura. O ranking usa um menor.
//
//     aaaaaa
//    f      b
//    f      b
//     gggggg
//    e      c
//    e      c
//     dddddd

module digito_tela #(
    parameter X0 = 0,       // canto esquerdo do digito
    parameter Y0 = 0,       // canto de cima do digito
    parameter L  = 100,     // largura
    parameter A  = 180,     // altura
    parameter G  = 16       // grossura do segmento
) (
    input  wire [9:0] x,
    input  wire [9:0] y,
    input  wire [6:0] seg,
    output wire       aceso
);

    // posicao do pixel dentro do digito
    wire [9:0] dx = x - X0;
    wire [9:0] dy = y - Y0;

    wire dentro = (x >= X0) && (x < X0 + L) && (y >= Y0) && (y < Y0 + A);

    // regiao de cada segmento
    wire seg_a = (dy < G);
    wire seg_g = (dy >= A/2 - G/2) && (dy < A/2 + G/2);
    wire seg_d = (dy >= A - G);
    wire seg_f = (dx < G)      && (dy < A/2);
    wire seg_b = (dx >= L - G) && (dy < A/2);
    wire seg_e = (dx < G)      && (dy >= A/2);
    wire seg_c = (dx >= L - G) && (dy >= A/2);

    // o segmento so aparece se estiver aceso (bit em 0)
    assign aceso = dentro && ( (seg_a & ~seg[0]) | (seg_b & ~seg[1]) | (seg_c & ~seg[2]) |
                               (seg_d & ~seg[3]) | (seg_e & ~seg[4]) | (seg_f & ~seg[5]) |
                               (seg_g & ~seg[6]) );

endmodule
