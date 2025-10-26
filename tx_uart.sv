module tx_uart #
(localparam data_bits=8 )

(
     input wire clk,
     input wire rst,
     input wire tx_start,
     input [data_bits-1:0] data_in,
     input baud_tick,
     output reg tx,
     output reg tx_busy
);

// fsm state 

typedef enum logic [1:0] {
     IDLE = 2'b00,
     START = 2'b01,
     DATA = 2'b10,
     STOP = 2'b11
} state_t;

state_t state;  // variable that stores any of the  above states

reg [data_bits-1:0] shift_reg;          //  store data bits temporarily and then to send 
reg [$clog2(data_bits):0] bit_cnt;  // here bit_cnt = 2

always @(posedge clk or posedge rst) begin
     if(rst)begin
     state<= IDLE;
     tx<=1;
     tx_busy<=1'b0;
     shift_reg<=1'b0;
     bit_cnt<=1'b0;

end else begin

     case(state)
     IDLE: begin
          tx<=1;
          tx_busy<=1;
          if(tx_start)begin
               shift_reg <= data_in;
               tx_busy <=1'b1 ;
               bit_cnt <= 1'b0;
               state = START;

          end

     end
     START: begin
          if(baud_tick) begin
          tx<=1'b0;
          state<=DATA;
          end
     end
     DATA: begin
          if(baud_tick) begin
          tx          <= shift_reg[0];
          shift_reg   <= shift_reg>>1;
          bit_cnt     <= bit_cnt+1;
          if(bit_cnt== data_bits-1)
          state      <=STOP;
          end
     end

     STOP: begin
          if(baud_tick) begin
               tx<=1'b1;
               state<=IDLE;
               tx_busy<=1'b0;
          end
     end
     default: state<= IDLE;
     endcase
     
end

end
   
endmodule