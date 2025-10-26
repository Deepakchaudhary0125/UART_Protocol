module rx_uart #(localparam clk_per_bit=87)
(
     input wire clk,
     input wire rst,
     input wire rx,
      output  reg [7:0] data_out,
      output reg rx_done
);

typedef enum logic[2:0] {
     IDLE ,
     DATA ,
     START,
     STOP,
     CLEANUP
} state_t;

state_t state;

reg  [3:0] bit_index;
reg  [7:0] shift_reg;
reg [7:0]  clk_count;
reg rx_reg;

always@(posedge clk or posedge rst) begin
     if(rst) begin
          shift_reg<=0;
          bit_index<=0;
          data_out<=0;
          rx_done<=0;
          clk_count<= 0;
          state<=IDLE;
     end else begin
          case (state) 
               IDLE: begin
                    rx_done<=0;
                    if (rx==0)begin
                         state<=START;
                         clk_count<=0;
                    end
               end
               START: begin
                    if (clk_count == (clk_per_bit / 2)) begin
                         if(rx==0)begin
                              clk_count<=0;
                              bit_index<=0;
                              state<=DATA;
                         end else begin 
                              state<=IDLE;
                         end
                         end else begin
                         clk_count<= clk_count + 1;
               end
          end
               DATA: begin
                    if(clk_count==clk_per_bit -1) begin
                         clk_count<=0;
                         shift_reg[bit_index]<=rx;
                         if (bit_index==7) begin
                              state<=STOP;
                         end else begin
                         bit_index<= bit_index + 1;
                         end 
                    end else begin
                         clk_count <= clk_count + 1;
                    
               end

          end

               STOP: begin
                    if(clk_count== clk_per_bit -1) begin
                         state<=CLEANUP;
                         data_out<=rx;
                         rx_done<=1;
                         clk_count<=0;
                    end else begin
                         clk_count<=clk_count +1;
               end

          end   
          
               CLEANUP: begin
                    state <= IDLE;
                    rx_done <= 0;
           end
          endcase
     end

end


     
endmodule