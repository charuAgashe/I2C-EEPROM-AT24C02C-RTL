

`timescale 1ns/1ps

module AT24C02C_I2C_model (
    input wire scl,
    inout tri1 sda,
    output reg eeprom_ack
);

    reg [7:0] memory [0:255];
    reg [7:0] received_byte;
    reg [7:0] mem_addr;

    reg sda_drive_low;
    reg active;
    reg ack_phase;

    reg [3:0] bit_count;
    reg [1:0] byte_count;
    reg [7:0] transmit_byte;
    reg [3:0] read_bit_count;
    reg read_mode;
    reg read_request;

      assign sda = sda_drive_low ? 1'b0 : 1'bz;

    integer i;

    // Initialisation
    initial begin
        eeprom_ack = 1'b1;
        sda_drive_low = 1'b0;
        active = 1'b0;
        ack_phase = 1'b0;

        bit_count = 0;
        byte_count = 0;
        received_byte = 0;
        mem_addr = 0;
        transmit_byte = 8'h00;
        read_bit_count = 4'd0;
        read_mode = 1'b0;
        read_request = 1'b0;
        for (i = 0; i < 256; i = i + 1)
            memory[i] = 8'h00;
    end

    // Detect START condition
    // SDA falls while SCL is HIGH
    // Detect START and repeated START
always @(negedge sda) begin
    if (scl === 1'b1) begin

        if (active == 1'b0)
            $display("EEPROM START detected at time %0t", $time);
        else
            $display("EEPROM REPEATED START detected at time %0t", $time);

        active = 1'b1;
        ack_phase = 1'b0;
        bit_count = 0;
        byte_count = 0;
        received_byte = 0;

        sda_drive_low = 1'b0;
        eeprom_ack = 1'b1;
        read_mode = 1'b0;
        read_request = 1'b0;
    end
end
    // Detect STOP condition
    // SDA rises while SCL is HIGH
    always @(posedge sda) begin
        if (scl === 1'b1 && active == 1'b1) begin

            active = 1'b0;

            $display("EEPROM STOP detected at time %0t", $time);

            ack_phase = 1'b0;
            bit_count = 0;
            byte_count = 0;

            sda_drive_low = 1'b0;
            eeprom_ack = 1'b1;
        end
    end

    // Receive 8 data bits on rising edge of SCL
    always @(posedge scl) begin
        if (active == 1'b1) begin

            if (read_mode == 1'b0 && ack_phase == 1'b0 && bit_count < 8) begin

                received_byte[7-bit_count] = sda;
                bit_count = bit_count + 1'b1;

            end
            else if (ack_phase == 1'b1) begin

                // ACK clock completed
                ack_phase = 1'b0;
                bit_count = 0;
                byte_count = byte_count + 1'b1;

            end
        end
    end

    // Process received byte and generate EEPROM ACK
    always @(negedge scl) begin

        if (active == 1'b1 && bit_count == 8 && ack_phase == 1'b0) begin

            ack_phase = 1'b1;

            if (byte_count == 0) begin

    $display("Control Byte = %h", received_byte);

    if (received_byte == 8'hA0) begin
        // EEPROM WRITE control byte
        sda_drive_low = 1'b1;
        read_mode = 1'b0;
        read_request = 1'b0;
    end

    else if (received_byte == 8'hA1) begin
        // EEPROM READ control byte
        sda_drive_low = 1'b1;
        read_request = 1'b1;
        transmit_byte = memory[mem_addr];
        read_bit_count = 4'd0;

        $display("EEPROM READ: Address = %h, Data = %h",
                 mem_addr, transmit_byte);
    end

    else begin
        sda_drive_low = 1'b0;
        read_request = 1'b0;
    end
end
            // Second byte: Memory address
            else if (byte_count == 1) begin

                $display("Memory Address = %h", received_byte);

                mem_addr = received_byte;
                sda_drive_low = 1'b1;

            end

            // Third byte: Data byte
            else if (byte_count == 2) begin

                $display("Data Byte = %h", received_byte);

                memory[mem_addr] = received_byte;
                sda_drive_low = 1'b1;

                $display("EEPROM WRITE: Address = %h, Data = %h",
                         mem_addr, received_byte);

            end

            eeprom_ack = !sda_drive_low;

        end
        else if (ack_phase == 1'b1) begin

    // ACK is still active; wait for its clock to complete

end
else if (read_mode == 1'b1) begin

    if (read_bit_count < 8) begin
        sda_drive_low = (transmit_byte[7-read_bit_count] == 1'b0);
        read_bit_count = read_bit_count + 1'b1;
    end
    else begin
        // Release SDA after transmitting 8 bits
        sda_drive_low = 1'b0;
        // Keep read_mode HIGH until STOP or a new START
    end

end
else if (sda_drive_low == 1'b1) begin

    sda_drive_low = 1'b0;
    eeprom_ack = 1'b1;

    if (read_request == 1'b1) begin
    read_mode = 1'b1;
    read_request = 1'b0;

    // Send the first data bit immediately
    sda_drive_low = (transmit_byte[7] == 1'b0);
    read_bit_count = 4'd1;
end

end
    end

endmodule 

