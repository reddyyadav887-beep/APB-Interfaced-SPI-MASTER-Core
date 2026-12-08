module slave_control_select(input pclk,presetn,mstr,spi_swait,send_data,input [1:0] spi_mode,input [11:0] br, output reg rcv_data,ss,output tip);

reg rcv;
reg[15:0] count;
wire [15:0] target;

assign target=(br*8);
assign tip=~ss;

//logic for receive
always@(posedge pclk or negedge presetn)
begin
if(!presetn)
 rcv_data<=1'b0;
  else
   rcv_data<=rcv;
end

// logic for count
always@(posedge pclk or negedge presetn)
begin
  if(!presetn)
    count<=16'hffff;
     else if(((spi_mode == 2'b00) ||
             (spi_mode == 2'b01 && (!spi_swait))) && mstr)
	   begin
	     if(!send_data)
		  begin
		   if(count<target-1)
		    count<=count+1'b1;
			 else
			  count<=16'hffff;

		   end
		 else
		  count<=16'b0;
		end
	 else
	  count<=16'hffff;
end

//logic for ss
always@(posedge pclk or negedge presetn)
begin
  if(!presetn)
    ss<=1'b1;
     else if(((spi_mode == 2'b00) ||
             (spi_mode == 2'b01 && (!spi_swait))) && mstr)
	   begin
	     if(!send_data)
		  begin
		   if(count<=target-1)
		    ss<=1'b0;
			 else
			  ss<=1'b1;
		   end
		 else
		  ss<=1'b0;
		end
	 else
	  ss<=1'b1;
end

//logic for rcv
always@(posedge pclk or negedge presetn)
begin
  if(!presetn)
    rcv<=1'b0;
     else if(((spi_mode == 2'b00) ||
             (spi_mode == 2'b01 && (!spi_swait))) && mstr)
	   begin
	     if(!send_data)
		  begin
		   if(count<=target-1)
		    begin
		     if(count==target-1)
		      rcv<=1'b1;
			 else
			  rcv<=1'b0;
		   end
		  else
		  rcv<=1'b0;
		 end
	     else
	      rcv<=1'b0;
end
	else
	 rcv<=1'b0;
end

endmodule
