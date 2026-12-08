module top_module(
    input pclk,preset_n,pwrite,psel,penable,miso,
    input [2:0]paddr,
    input [7:0]pwdata,
    output ss,sclk,spi_interupt_request,mosi,pready,pslverr,
    output [7:0]prdata);

    wire [2:0]spi_mode;
    wire spi_swait,cpol,cpha;
    wire [2:0]sppr,spr;
    wire miso_receive_sclk_o,miso_receive_sclk0_o,mosi_send_sclk_o,mosi_send_sclk0_o;
    wire [11:0]br;
    wire send_data,lsbfe,receive_data;
    wire [7:0]data_mosi,data_miso;
    wire mstr,tip;
    wire ssoe;

assign ss=ssoe;

sclk m1(
	.pclk(pclk),
	.preset_n(preset_n),
	.spi_mode_i(spi_mode[1:0]),
	.spiswait_i(spi_swait),
	.sppr_i(sppr),
	.spr_i(spr),
	.cpol_i(cpol),
	.cpha_i(cpha),
	.ss_i(ss),
	.sclk(sclk),
	.miso_receive_sclk_o(miso_receive_sclk_o),
	.miso_receive_sclk0_o(miso_receive_sclk0_o),
	.mosi_send_sclk_o(mosi_send_sclk_o),
	.mosi_send_sclk0_o(mosi_send_sclk0_o),
	.br(br));

shift_register m2(
	.pclk(pclk),
	.preset_n(preset_n),
	.ss(ssoe),
	.send_data(send_data),
	.lsbfe(lsbfe),
	.cphase(cpha),
	.cpol(cpol),
	.miso_receive(miso_receive_sclk_o),
	.miso_receive_neg(miso_receive_sclk0_o),
	.mosi_send(mosi_send_sclk_o),
	.mosi_send_neg(mosi_send_sclk0_o),
	.data_mosi(data_mosi),
	.receive_data(receive_data),
	.mosi(mosi),
	.data_miso_out(data_miso),
	.miso(miso));

slave_control_select m3(
	.pclk(pclk),
	.presetn(preset_n),
	.mstr(mstr),
	.spi_swait(spi_swait),
	.spi_mode(spi_mode[1:0]),
	.send_data(send_data),
	.br(br),
	.rcv_data(receive_data),
	.ss(ssoe),
	.tip(tip));

slave_interface m4(
	.pclk(pclk),
	.p_reset_n(preset_n),
	.paddr(paddr),
	.pwrite(pwrite),
	.psel(psel),
	.penable(penable),
	.pwdata(pwdata),
	.ss(ssoe),
	.miso_data(data_miso),
	.receive_data(receive_data),
	.tip(tip),
	.prdata(prdata),
	.mstr(mstr),
	.cpol(cpol),
	.cpha(cpha),
	.lsbfe(lsbfe),
	.spi_swait(spi_swait),
	.sppr(sppr),
	.spr(spr),
	.spi_interupt_request(spi_interupt_request),
	.pready(pready),
	.pslverr(pslverr),
	.send_data(send_data),
	.mosi_data(data_mosi),
	.spi_mode(spi_mode));
endmodule
