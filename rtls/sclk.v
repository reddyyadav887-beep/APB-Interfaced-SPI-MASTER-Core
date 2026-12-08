module sclk (
input preset_n,pclk,cpol_i,cpha_i,ss_i,spiswait_i,
input [1:0]spi_mode_i,
input [2:0]sppr_i,
input [2:0]spr_i,
output reg sclk,miso_receive_sclk_o,miso_receive_sclk0_o,mosi_send_sclk_o,mosi_send_sclk0_o,
output [11:0] br);   // Baud rate divisor
reg [11:0] count;
wire pre_sclk;
assign pre_sclk = cpol_i?1'b1:1'b0;
assign baudrateDivisor = ((sppr_i+1)*(2**(spr_i+1)));

parameter run = 2'b00,
	waitt=2'b01;

// process for count

always@(posedge pclk or negedge preset_n)
begin
	if(!preset_n)
	begin
	  count<=0;
	sclk<=pre_sclk;
	end
else if(!ss_i&&((!spiswait_i&&spi_mode_i == waitt)||(spi_mode_i==run)))
	begin
	if((count==(baudrateDivisor/2)-1))
	begin	
	count<=1'b0;
	sclk<=~sclk;
	end
	else
	count<=count+1'b1;
end
end

///send condition
always @(posedge pclk or negedge preset_n)
begin if(!preset_n)
begin
mosi_send_sclk_o<=1'b0;
mosi_send_sclk0_o<=1'b0;
end
else if (cpol_i==cpha_i)
begin
if(~sclk&&(count==(baudrateDivisor/2)-2'd2))
mosi_send_sclk_o<=1'b1;
else
mosi_send_sclk_o<=1'b0;
end
else if (cpol_i!==cpha_i)
begin
if(sclk&&(count==(baudrateDivisor/2)-2'd2))
mosi_send_sclk0_o<=1'b1;
else
mosi_send_sclk0_o<=1'b0;
end
end


always @(posedge pclk or negedge preset_n)
begin
if(!preset_n)
begin
miso_receive_sclk_o<=1'b0;
miso_receive_sclk0_o<=1'b0;
end
else if(cpol_i==cpha_i)
begin
if(~sclk&&(count==(baudrateDivisor/2)-2'd1))
miso_receive_sclk_o<=1'b1;
else
miso_receive_sclk_o<=1'b0;
end
else if (cpol_i!==cpha_i)
begin
if(sclk&&(count==(baudrateDivisor/2)-2'd1))
miso_receive_sclk0_o<=1'b1;
else
miso_receive_sclk0_o<=1'b0;
end
end
endmodule
