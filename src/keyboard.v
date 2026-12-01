// Copyright (c) 2020 FPGAcademy
// Please see license at https://github.com/fpgacademy/DESim

// Protect against undefined nets
// `default_nettype none

// This module uses ps2_clk and ps2_dat to capture scancodes received from the PS/2 keyboard. The
// last three scancodes received are always displayed on HEX6 - HEX0. Each time a scancode is 
// received, a counter called Total is incremented and displayed on LEDR. 



// modified for use with project 

// rename key with reset
module keyboard (clk, reset, PS2_CLK, PS2_DAT, rotate_x_input, rotate_y_input, rotate_z_input, light_rotate, light_rotate_x, light_rotation_mode, translate_x, translate_y, translate_z, texture_index, object_index, is_last_object);
    input wire clk;
    //input wire [0:0] KEY;

    input wire reset;
    inout wire PS2_CLK, PS2_DAT;
    // output reg [11:0] rotate;

    output reg [11:0] rotate_x_input; 
    output reg [11:0] rotate_y_input; 
    output reg [11:0] rotate_z_input; 

    output reg [11:0] light_rotate;
    output reg [11:0] light_rotate_x;
    output reg light_rotation_mode;
    output reg signed [15:0] translate_x; 
<<<<<<< HEAD
=======
    output reg signed [15:0] translate_y;
>>>>>>> 8113b8b0d3364b9afbf21e9169df3b825c9d0d25
    output reg signed [15:0] translate_z;


    output reg [1:0] texture_index;
    output reg [11:0] object_index;
    input wire is_last_object;
    // output wire [9:0] LEDR;       // DE-series LEDs
    // output wire [6:0] HEX0;
    // output wire [6:0] HEX1;       // DE-series HEX displays
    // output wire [6:0] HEX2;
    // output wire [6:0] HEX3;
    // output wire [6:0] HEX4;       // DE-series HEX displays
    // output wire [6:0] HEX5;       // DE-series HEX displays

    wire Resetn, negedge_ps2_clk;

    assign Resetn = ~reset;
    reg [32:0] Serial;              // each PS2 serial data packet has 11 bits:
                                    // STOP (1) PARITY d7 d6 d5 d4 d3 d2 d1 d0 START (0)
                                    // The most-recent three data packets received are saved
    reg [3:0] Packet;               // used to know each time that 11 bits have been received
    reg [9:0] Total;                // used to count total PS/2 keys pressed
    wire [7:0] scancode;            // used to save the current PS/2 scancode
    wire ps2_rec;                   // set to 1 for one clock cycle when a PS/2 scancode has
                                    // been received

    reg prev_ps2_clk;               // ps2_clk value in the previous CLOCK_50 clock cycle
    wire PS2_CLK_S, PS2_DAT_S;      // PS2 signals synchronized to CLOCK_50

    //assign Resetn = KEY[0];

    // synchronize the PS/2 signals with CLOCK_50
    sync S3 (PS2_CLK, Resetn, clk, PS2_CLK_S);
    sync S4 (PS2_DAT, Resetn, clk, PS2_DAT_S);
    
    always @(posedge clk)
        prev_ps2_clk <= PS2_CLK_S;

    // check when ps2_clk has changed from 1 to 0
    assign negedge_ps2_clk = (prev_ps2_clk & !PS2_CLK_S);

    always @(posedge clk) begin    // specify a 33-bit shift register
        if (Resetn == 0)
            Serial <= 33'b0;
        else if (negedge_ps2_clk) begin
            Serial[31:0] <= Serial[32:1];
            Serial[32] <= PS2_DAT_S;
        end
    end

    // count ps2_clk cycles (equivalent to counting data bits received)
    always @(posedge clk) begin
        if (!Resetn || Packet == 'd11)
            Packet <= 4'b0;
        else if (negedge_ps2_clk) begin
            Packet <= Packet + 4'b1;
        end
    end

    // PS/2 key press makes scancode/release/scancode.  Key repeat makes scancode/scancode/...
    // So we check for Serial[30:23] == Serial[8:1]
    assign ps2_rec = (Packet == 'd11) && (Serial[30:23] == Serial[8:1]);
    
    // last received PS/2 scancode is in Serial[8:1]
    regn USC (Serial[8:1], Resetn, ps2_rec, clk, scancode);
    
    always @(posedge clk)  begin // keep track of total number of PS/2 key-presses received
        if (!Resetn) begin
            Total <= 10'b0;
        end 
        else begin 
            if (ps2_rec) begin
                Total <= Total + 10'b1;
            end 
        end 

        
    end

    // replace with scancode if prob
    always @ (posedge clk) begin
        if (Resetn == 1'b0) begin
            // rotate <= 0;
            rotate_x_input <= 0;
            rotate_y_input <= 0;
            rotate_z_input <= 0;
            light_rotate <= 0;
            light_rotate_x <= 0;
            light_rotation_mode <= 0;
            // translate <= 0;
            translate_x <= 0; 
            translate_y <= 0;
            translate_z <= 16'd3072; 
            texture_index <= 0;
            object_index <= 0;
        end
        else if (ps2_rec) begin
            // use Serial[8:1] instead of scancode to avoid the reg delay making it 1 late
            if (Serial[8:1] == 8'h34) begin // G: toggle between rotating object and light
                light_rotation_mode <= ~light_rotation_mode;
            end
            else if (Serial[8:1] == 8'h3B) begin // J: rotate left
                if (light_rotation_mode)
                    light_rotate <= light_rotate - 12'd16;
                else
                    rotate_y_input <= rotate_y_input - 12'd16;
            end
            else if (Serial[8:1] == 8'h4B) begin // L: rotate right
                if (light_rotation_mode)
                    light_rotate <= light_rotate + 12'd16;
                else
                    rotate_y_input <= rotate_y_input + 12'd16;
            end

<<<<<<< HEAD
            else if (Serial[8:1] == 8'h43) begin // D: rotate x axis forward
                rotate_x_input <= rotate_x_input + (16'd1 << 4);
            end
            else if (Serial[8:1] == 8'h42) begin // D: rotate x axis backwards
                rotate_x_input <= rotate_x_input + (16'd1 << 4);
            end

            
            else if (Serial[8:1] == 8'h3C) begin // D: rotate z axis(screen) left
                rotate_z_input <= rotate_z_input + (16'd1 << 4);
            end

            else if (Serial[8:1] == 8'h44) begin // D: rotate z axis(screen) right
                rotate_z_input <= rotate_z_input + (16'd1 << 4);
            end


            else if (Serial[8:1] == 8'h1C) begin // D: move right
                translate_x <= translate_x + (16'd1 << 4);
            end
            else if (Serial[8:1] == 8'h23) begin // A: move left
                translate_x <= translate_x - (16'd1 << 4);
            end

            else if (Serial[8:1] == 8'h1D) begin // W: move away
                translate_z <= translate_z + (16'd1 << 4);
            end

            else if (Serial[8:1] == 8'h1B) begin // S: move towards
                translate_z <= translate_z - (16'd1 << 4);
=======
            else if (Serial[8:1] == 8'h43) begin // I: rotate x axis forward
                if (light_rotation_mode)
                    light_rotate_x <= light_rotate_x - 12'd16;
                else
                    rotate_x_input <= rotate_x_input - (16'd1 << 4);
            end
            else if (Serial[8:1] == 8'h42) begin // K: rotate x axis backwards
                if (light_rotation_mode)
                    light_rotate_x <= light_rotate_x + 12'd16;
                else
                    rotate_x_input <= rotate_x_input + (16'd1 << 4);
            end
            
            else if (Serial[8:1] == 8'h3C) begin // U: rotate z axis(screen) left
                rotate_z_input <= rotate_z_input + (16'd1 << 4);
            end

            else if (Serial[8:1] == 8'h44) begin // O: rotate z axis(screen) right
                rotate_z_input <= rotate_z_input - (16'd1 << 4);               
            end

            else if (Serial[8:1] == 8'h23) begin // D: move right
                translate_x <= translate_x + (16'd1 << 4);
            end
            else if (Serial[8:1] == 8'h1C) begin // A: move left
                translate_x <= translate_x - (16'd1 << 4);
            end
            else if (Serial[8:1] == 8'h1D) begin // W: move up
                translate_y <= translate_y + (16'd1 << 4);
            end

            else if (Serial[8:1] == 8'h1B) begin // S: move down
                translate_y <= translate_y - (16'd1 << 4);
            end

            else if (Serial[8:1] == 8'h15) begin // Q: move away
                translate_z <= translate_z + (16'd1 << 6);
            end

            else if (Serial[8:1] == 8'h24) begin // E: move towards
                translate_z <= translate_z - (16'd1 << 6);
>>>>>>> 8113b8b0d3364b9afbf21e9169df3b825c9d0d25
            end

            else if (Serial[8:1] == 8'h2C) begin // T: change texture
                // texture_index <= texture_index + 1;
                texture_index <= texture_index + 1;
            end
            else if (Serial[8:1] == 8'h4D) begin // P: change object
                object_index <= is_last_object ? 0 : object_index + 1;
            end
        end
    end
    // assign LEDR = Total;
    // hex7seg H0 (scancode[3:0], HEX0);
    // hex7seg H1 (scancode[7:4], HEX1);
    // hex7seg H2 (Serial[15:12], HEX2);
    // hex7seg H3 (Serial[19:16], HEX3);
    // hex7seg H4 (Serial[26:23], HEX4);
    // hex7seg H5 (Serial[30:27], HEX5);
endmodule

// syncronizer, implemented as two FFs in series
module sync(D, Resetn, Clock, Q);
    input wire D;
    input wire Resetn, Clock;
    output reg Q;

    reg Qi; // internal node

    always @(posedge Clock)
        if (Resetn == 0) begin
            Qi <= 1'b0;
            Q <= 1'b0;
        end
        else begin
            Qi <= D;
            Q <= Qi;
        end
endmodule

// n-bit register with enable
module regn(R, Resetn, E, Clock, Q);
    parameter n = 8;
    input wire [n-1:0] R;
    input wire Resetn, E, Clock;
    output reg [n-1:0] Q;

    always @(posedge Clock)
        if (!Resetn)
            Q <= 0;
        else if (E)
            Q <= R;
endmodule
