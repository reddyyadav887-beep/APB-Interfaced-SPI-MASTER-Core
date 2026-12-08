module sclk_tb();
	reg preset_n,pclk,cpol_i,cpha_i,ss_i,spiswai_i;
	reg [1:0] spi_mode;
	reg [2:0] sppr_i,spr_i;
	wire miso_receive_sclk_o,miso_receive_sclk0_o,mosi_send_sclk_o,mosi_send_sclk0_o;
	wire sclk_o;
	wire [11:0] baudrateDivisor;
	sclk dut (preset_n, pclk, cpol_i, cpha_i, ss_i, spiswai_i, spi_mode, spr_i, sppr_i, sclk_o, miso_receive_sclk_o, miso_receive_sclk0_o, mosi_send_sclk_o, mosi_send_sclk0_o, baudrateDivisor);
	
	always
		begin
			pclk = 1'b0;
			forever 
			#5 pclk = ~ pclk;
		end
task preset();
		begin
			@(negedge pclk)
			preset_n = 1'b0;
			@(negedge pclk)
			preset_n = 1'b1;
		end
	endtask
	
	task intialise();
		begin
			{pclk,preset_n,cpol_i, cpha_i, ss_i, spiswai_i, spi_mode, spr_i, sppr_i} = 1'b0;
		end
	endtask
	task st( input a ,b);
		begin
			cpha_i = a;
			cpol_i = b;
			ss_i = 1'b0;
			spiswai_i = 1'b0;
			spi_mode = 2'b00;
			sppr_i = 3'b001;
			spr_i = 3'b001;
		end
	endtask
	initial
		begin
			intialise;
			preset;
			st(1,1);
			#200;
	

	     $finish;
		end
endmodule
