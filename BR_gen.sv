module baud_rate_gen #(
     localparam clk_freq = 50000000 ,  //50M clocks in 1 sec   or 1 clock lasts fo 20ns
    
     localparam baud_rate = 9600  // bits per sec
     // so 1 bit lasts for 1/9600 secs ~= 104 microseconds
)(
     input wire clk,
     input wire rst,
     output reg baud_tick

);

localparam baud_tick_freq = baud_rate *16 ; // 16 here to define oversampling  factor or we can say ticks per sec
localparam count_max = clk_freq / baud_tick_freq ; // gives max no. of clocks required  for 1 tick

reg count;// used to count no. of clocks

always @(posedge clk or posedge rst) begin

     if(rst) begin
          count <=0;
          baud_tick <=0;
     end else begin
          if(count == count_max-1) begin
               count <=0;
               baud_tick <=1;
          end else  begin
               count <= count+1;
               baud_tick <=0;
          end
     end
     
end
     
endmodule