module slave_interface(
    input pclk,p_reset_n,pwrite,psel,penable,ss,receive_data,tip,
    input [2:0]paddr,
    input [7:0]pwdata,miso_data,
    output mstr,cpol,cpha,lsbfe,spi_swait,pready,pslverr,
    output reg [7:0]prdata,mosi_data,
    output reg spi_interupt_request,send_data,
    output [2:0]sppr,spr,
    output reg [2:0]spi_mode);

reg [7:0]spi_cr1,spi_cr2,spi_br,spi_dr;
wire [7:0]spi_sr,cr2_mask,br_mask;
wire sptef,spif,modf,modfen,spe,ssoe,spie,sptie,wr_enb,rd_enb;

parameter idle=3'b000,
          setup=3'b001,
          enable=3'b010,
          spi_run=3'b000,
          spi_wait=3'b001,
          spi_stop=3'b010;

assign cr2_mask=8'b0001_1011;
assign br_mask=8'b0111_0111;
 
reg [2:0]state,next_state,next_mode;

assign lsbfe=spi_cr1[0];
assign ssoe=spi_cr1[1];
assign cpha=spi_cr1[2];
assign cpol=spi_cr1[3];
assign mstr=spi_cr1[4];
assign sptie=spi_cr1[5];
assign spe=spi_cr1[6];
assign spie=spi_cr1[7];
assign spi_swait=spi_cr2[1];
assign spr=spi_br[2:0];
assign sppr=spi_br[6:4];
assign modfen=spi_cr2[4];

//apb slave fsm
always@(posedge pclk or negedge p_reset_n)
begin
    if(p_reset_n==0)
	state<=idle;
    else 
	state<=next_state;
end 

always@(*) begin
    case(state)
	idle: begin
	if(psel && !penable)
	    next_state=setup;
	else
	    next_state=idle;
	end

	setup: begin
	if(psel && penable)
	    next_state=enable;
	else if(psel && !penable)
	    next_state=setup;
	else
	    next_state=idle;
	end

	enable: begin
	if(psel)
	    next_state=setup;
	else
	    next_state=idle;
	end

    default:next_state=idle;
    endcase
end

//spi_mode fsm
always@(posedge pclk or negedge p_reset_n)
begin
    if(p_reset_n==0)
	spi_mode<=spi_run;
    else
	spi_mode<=next_mode;
end

always@(*) begin
    next_mode=spi_run;
    case(spi_mode)
    spi_run: begin
	if(!spe)
	    next_mode=spi_wait;
	else
	    next_mode=spi_run;
	end

    spi_wait: begin 
	if(spi_swait)
	    next_mode=spi_stop;
	else if(!spe)
	    next_mode=spi_wait;
	else
	    next_mode=spi_run;
	end

    spi_stop: begin 
	if(!spi_swait)
	    next_mode=spi_wait;
	else if(spe)
	    next_mode=spi_run;
        else
	    next_mode=spi_stop;
    end
    default:next_mode=spi_run;
    endcase
end

assign pready=(state==enable)?1'b1:1'b0;
assign pslverr=((state==enable) && wr_enb)?tip:1'b0;
assign wr_enb=((state==enable) && pwrite)?1'b1:1'b0;
assign rd_enb=((state==enable) && !pwrite)?1'b1:1'b0;
assign spi_sr=(p_reset_n==0)? 8'b0010_0000:{spif,1'b0,sptef,modf,4'b0};

//cr1
always@(posedge pclk or negedge p_reset_n)
begin
    if(p_reset_n==0)
        spi_cr1<=8'h04;
    else begin
        if(wr_enb && paddr==3'b000)
		spi_cr1<=pwdata;
	else
		spi_cr1<=spi_cr1;
     end
end

//cr2
always@(posedge pclk or negedge p_reset_n)
begin
    if(p_reset_n==0)
	spi_cr2<=8'h00;
    else begin
	if(wr_enb && (paddr==3'b001))
	    spi_cr2<=(pwdata & cr2_mask);
	else
	    spi_cr2<=spi_cr2;
    end
end

//br
always@(posedge pclk or negedge p_reset_n)
begin
    if(p_reset_n==0)
	spi_br<=8'h00;
    else begin
	if(wr_enb && (paddr==3'b010))
	    spi_br<=(pwdata & br_mask);
	else
	    spi_br<=spi_br;
   end
end

//dr
always@(posedge pclk or negedge p_reset_n)
begin
    if(p_reset_n==0)
	spi_dr<=8'b0;
    else begin
	if(wr_enb) begin
	    if(paddr==3'b101)
		spi_dr<=pwdata;
	    else
		spi_dr<=spi_dr;
	end
	else begin
	    if((spi_dr==pwdata) && (spi_dr!=miso_data) && ((spi_mode==spi_run) || (spi_mode==spi_wait)))
		spi_dr<=8'b0;
	    else begin
		if((receive_data) && ((spi_mode==spi_run) || (spi_mode==spi_wait)))
		    spi_dr<=miso_data;
		else
		    spi_dr<=spi_dr;
            end	
        end
    end
end

//send data
always@(posedge pclk or negedge p_reset_n) 
begin
    if(p_reset_n==0)
	send_data<=1'b0;
    else begin
	if(!wr_enb) begin
	    if((spi_dr==pwdata) && (spi_dr!=miso_data) && ((spi_mode==spi_run) || (spi_mode==spi_wait)))
		send_data<=1'b1;
	    else
		send_data<=1'b0;
	end
	else
	    send_data<=1'b0;
    end
end

//miso_data
always@(posedge pclk or negedge p_reset_n)
begin
    if(p_reset_n==0)
	mosi_data<=8'b0;
    else begin
	if((spi_dr==pwdata) && (spi_dr!=miso_data) && ((spi_mode==spi_run) || (spi_mode==spi_wait)))
	    mosi_data<=spi_dr;
	else
	    mosi_data<=mosi_data;
    end
end

//modf,spif,sptef
assign sptef=(spi_dr==8'b0)?1'b1:1'b0;
assign spif=(spi_dr!=8'b0)?1'b1:1'b0;
assign modf=(!ss && mstr && modfen && !ssoe);

//interrupt_request
always@(*)
begin
    if(!spie && !sptie) begin
        spi_interupt_request<=1'b0;
    end
    else /* if(!(!spie && !sptie))*/ begin
	if(!sptie && spie)
	    spi_interupt_request<=(spif || modf);
	else
	    spi_interupt_request<=(modf || sptef);
    end
end

//prdata
always@(*) begin
    if(rd_enb) begin
	case(paddr)
	3'b000:prdata=spi_cr1;
	3'b001:prdata=spi_cr2;
	3'b010:prdata=spi_br;
	3'b011:prdata=spi_sr;
	3'b101:prdata=spi_dr;
	default:prdata=8'b0;
    endcase
    end
    else
	prdata=8'h00;
end
endmodule
