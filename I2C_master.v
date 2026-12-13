module I2C_master (
input clk,
input reset,
input start,
input eeprom_ack,
input read_enable,
output reg scl,
inout wire sda,
output reg ack_received
);

reg [3:0] state;
reg [7:0] shift_reg;
reg [2:0] bit_count;
reg [7:0] mem_addr;
reg [7:0] data_byte;
reg [1:0] ack_stage;
reg phase;
reg [1:0] ack_phase_count;
reg address_sent;
reg sda_out;
reg sda_enable;
reg [7:0] received_data;
reg [1:0] read_phase;
reg [3:0] rx_count;
reg [1:0] restart_phase;
reg [1:0] stop_phase;
assign sda = (sda_enable && sda_out == 1'b0) ? 1'b0 : 1'bz;

parameter IDLE  = 4'b0000;
parameter START = 4'b0001;
parameter SEND_ADDR = 4'b0010;
parameter ACK=4'b0011;
parameter SEND_MEM_ADDR=4'b0100;
parameter SEND_DATA=4'b0101;
parameter STOP=4'b0110;
parameter RESTART   = 4'b0111;
parameter RECEIVE   = 4'b1000;
parameter MASTER_NACK = 4'b1001;

always @(posedge clk) begin
if (reset) begin
state <= IDLE;
scl   <= 1'b1;
sda_out <= 1'b1;
sda_enable<=1'b1;
ack_received<=1'b0;
shift_reg<=8'b00000000;
bit_count<=3'd0;
phase<=1'b0;
mem_addr<=8'h35;
address_sent <= 1'b0;
data_byte<=8'h3C;
ack_stage<=2'd0;
ack_phase_count <= 2'd0;
rx_count <= 4'd0;
received_data <= 8'd0;
restart_phase <= 2'd0;
stop_phase <= 2'd0;
end
else begin
case (state)

IDLE: begin
scl <= 1'b1;
sda_out <= 1'b1;
sda_enable<=1'b1;
phase<=1'b0;
if (start)
state <= START;
end

START: begin
    scl <= 1'b1;
    sda_enable <= 1'b1;
    sda_out <= 1'b0;
    shift_reg <= 8'b10100000;
    bit_count <= 3'd7;
    phase <= 1'b0;
    state <= SEND_ADDR;
end

SEND_ADDR:begin
if(phase==1'b0)begin
scl<=1'b0;
sda_out<=shift_reg[7];
phase<=1'b1;
sda_enable <= 1'b1;
end
else begin
scl<=1'b1;
phase<=1'b0;
if(bit_count==0)begin
state<=ACK;
scl<=1'b1;
ack_phase_count<=2'd0;
end
else begin
shift_reg<={shift_reg[6:0],1'b0};
bit_count<=bit_count-1'b1;
end
end
end

ACK: begin
case (ack_phase_count)
2'd0: begin
scl <= 1'b0;
ack_phase_count <= 2'd1;
end
2'd1: begin
sda_enable <= 1'b0;
ack_phase_count <= 2'd2;
end

2'd2: begin
scl <= 1'b1; 
ack_phase_count <= 2'd3;
end
2'd3: begin
            if (eeprom_ack == 1'b0) begin

                ack_received <= 1'b1;
                ack_phase_count <= 2'd0;

                if (ack_stage == 2'd0) begin
                    shift_reg <= mem_addr;
                    bit_count <= 3'd7;
                    ack_stage <= 2'd1;
                    state <= SEND_MEM_ADDR;
                end

                else if (ack_stage == 2'd1) begin
                    if (read_enable == 1'b0) begin
                        // WRITE operation
                        shift_reg <= data_byte;
                        bit_count <= 3'd7;
                        ack_stage <= 2'd2;
                        state <= SEND_DATA;
                    end
                    else begin
                        // Start random READ operation
                        state <= RESTART;
                        phase <= 1'b0;
                        ack_stage <= 2'd2;
                    end
                end

                else if (ack_stage == 2'd2 && read_enable == 1'b1) begin
    // ACK received for read control byte
    state <= RECEIVE;
    rx_count <= 4'd0;
    received_data <= 8'd0;
    phase <= 1'b0;
end

                else begin
                    state <= STOP;
                    ack_stage <= 2'd0;
                end
            end

            else begin
                ack_received <= 1'b0;
                ack_phase_count <= 2'd0;
                state <= ACK;
            end
        end

    endcase
end

SEND_MEM_ADDR:begin
if(phase==1'b0)begin
scl<=1'b0;
sda_enable<=1'b1;
sda_out<=shift_reg[7];
phase<=1'b1;
end
else begin
scl<=1'b1;
phase<=1'b0;
if(bit_count==0)begin
state<=ACK;
ack_phase_count <= 2'd0;
end 
else begin
shift_reg<={shift_reg[6:0],1'b0};
bit_count<=bit_count-1'b1;
end 
end
end
SEND_DATA: begin
    if (phase == 1'b0) begin
        scl <= 1'b0;
        sda_enable <= 1'b1;
        sda_out <= shift_reg[7];
        phase <= 1'b1;
    end
    else begin
        scl <= 1'b1;
        phase <= 1'b0;

        if (bit_count == 0) begin
            state <= ACK;
            ack_phase_count <= 2'd0;
        end
        else begin
            shift_reg <= {shift_reg[6:0], 1'b0};
            bit_count <= bit_count - 1'b1;
        end
    end
end
RESTART: begin
    case (restart_phase)

        // Phase 0: Pull SCL LOW to release EEPROM ACK
        2'd0: begin
            scl <= 1'b0;
            sda_enable <= 1'b0;
            restart_phase <= 2'd1;
        end

        // Phase 1: Raise SCL while SDA is released
        2'd1: begin
            scl <= 1'b1;
            sda_enable <= 1'b0;
            restart_phase <= 2'd2;
        end

        // Phase 2: Generate repeated START
        2'd2: begin
            scl <= 1'b1;
            sda_enable <= 1'b1;
            sda_out <= 1'b0;

            shift_reg <= 8'b10100001;
            bit_count <= 3'd7;

            restart_phase <= 2'd0;
            phase <= 1'b0;
            state <= SEND_ADDR;
        end

    endcase
end
RECEIVE: begin

    // Phase 0: Pull SCL low and release SDA
    if (phase == 1'b0) begin
        scl <= 1'b0;
        sda_enable <= 1'b0;
        phase <= 1'b1;
    end

    // Phase 1: Raise SCL and receive data bit
    else begin
        scl <= 1'b1;

        received_data <= {received_data[6:0], sda};

        phase <= 1'b0;

        if (rx_count == 4'd7) begin
            rx_count <= 4'd8;
            state <= MASTER_NACK;
        end
        else begin
            rx_count <= rx_count + 1'b1;
        end
    end

end
MASTER_NACK: begin

    // Phase 0: Pull SCL low and release SDA
    if (phase == 1'b0) begin
        scl <= 1'b0;
        sda_enable <= 1'b0;
        phase <= 1'b1;
    end

    // Phase 1: Raise SCL for NACK clock
    else begin
        scl <= 1'b1;
        phase <= 1'b0;
        state <= STOP;
    end

end
STOP: begin
    case (stop_phase)

        // Phase 0: Pull SCL low and SDA low
        2'd0: begin
            scl <= 1'b0;
            sda_enable <= 1'b1;
            sda_out <= 1'b0;
            stop_phase <= 2'd1;
        end

        // Phase 1: Raise SCL while SDA remains low
        2'd1: begin
            scl <= 1'b1;
            sda_enable <= 1'b1;
            sda_out <= 1'b0;
            stop_phase <= 2'd2;
        end

        // Phase 2: Release SDA to generate STOP
        2'd2: begin
            scl <= 1'b1;
            sda_enable <= 1'b0;
            sda_out <= 1'b1;
            stop_phase <= 2'd0;
            state <= IDLE;
        end

    endcase
end
default: begin
state <=IDLE;
scl<=1'b1;
sda_out<=1'b1;
end
endcase
end
end
endmodule

