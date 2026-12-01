    // https://vlsiuniverse.com/verilog-code-for-sine-cos-and-tan-cordic/ start point jk use a lookup table
    // https://codesignal.com/learn/courses/3d-worlds-and-matrix-transformations/lessons/translation-and-rotation-matrices

    module vertex_transformer(

        input clk,
        input rst,
        input start,

<<<<<<< HEAD
        //input mode, // placeholder for keyboard
        // input signed [15:0] translate, // either -1 or 1

        input signed [15:0] x_transform; 
        input signed [15:0] z_transform;
=======
        // input mode, // placeholder for keyboard
        // input signed [15:0] translate, // either -1 or 1

        input signed [15:0] x_transform, 
        input signed [15:0] y_transform, 
        input signed [15:0] z_transform,
>>>>>>> 8113b8b0d3364b9afbf21e9169df3b825c9d0d25

        //input [13:0] rotate; // temp rotation along the x axis??? 

        // input [11:0] rotate,
        input [11:0] rotate_x, // rotate back forth
        input [11:0] rotate_y, // rotate sideways
        input [11:0] rotate_z, // rotate  uhhhhh i gforgot



        input [11:0] light_rotate,
        input [11:0] light_rotate_x,


        input signed [15:0] x0, y0, z0, // fixed point 8.8
        input signed [15:0] x1, y1, z1,
        input signed [15:0] x2, y2, z2,

        input signed [15:0] nx, ny, nz, // normal vector

        output reg signed [15:0] x0_out, x1_out, x2_out, // fixed point 8.8, first bit is 8
        output reg signed [15:0] y0_out, y1_out, y2_out,
        output reg signed [15:0] z0_out, z1_out, z2_out,

        output reg signed [15:0] nx_out, ny_out, nz_out, 
        output reg signed [15:0] light_x_out, light_y_out, light_z_out,

        output reg is_done
    );


        reg [1:0] state;
<<<<<<< HEAD
        reg [2:0] angle_step; // loading stuff
=======
        reg [3:0] angle_step; // loading stuff
        reg [1:0] compute_step;
>>>>>>> 8113b8b0d3364b9afbf21e9169df3b825c9d0d25
        //parameter [15:0] rotation = 16'b0000001010000000; // rotation amt(smth) in 10.6 *fix change to binary angle map
        // parameter [11:0] rotation = 12'b000101110010;
        // wire [11:0] rotation;
        wire [11:0] rotation_x;
        wire [11:0] rotation_y;
        wire [11:0] rotation_z;
        // assign rotation = rotate;
        assign rotation_x = rotate_x; 
        assign rotation_y = rotate_y; 
        assign rotation_z = rotate_z; 

        // parameter signed [15:0] translation_x = 16'b0000000001000000; // translation amt(arbitary) fixed point 8.8
        wire signed [15:0] translation_x;
<<<<<<< HEAD
        wire signed [15:0] translation_z;

        assign translation_x = x_transform;
        assign translation_z = z_transform; 

        parameter signed [15:0] translation_y = 16'b0000000000000000; // translation amt
=======
        wire signed [15:0] translation_y;
        wire signed [15:0] translation_z;

        assign translation_x = x_transform;
        assign translation_y = y_transform;
        assign translation_z = z_transform; 

>>>>>>> 8113b8b0d3364b9afbf21e9169df3b825c9d0d25
        // parameter signed [15:0] translation_z = 16'b0000000000000000; // translation amt
        parameter IDLE = 2'b00;
        parameter LOAD_ANGLES = 2'b01;
        parameter COMPUTE = 2'b10;
        parameter DONE = 2'b11;
        //reg [15:0] sine_addr; // define the width 9 bits for numbr 4 bits for decimal place 

        reg [11:0] sine_addr; //use binary angle map
        reg [11:0] cur_angle; 
        // or 10.6 for sine addr


        // not considering negative
        wire signed [15:0] sine_data; // fixed point 1.15 first bit is the sign rest of the numbers can be approximated by the remaining nums


        reg signed [15:0] sine_angle_x; // need to discuss on width stuff 1.15
        reg signed [15:0] cosine_angle_x;
        reg signed [15:0] sine_angle_y; // need to discuss on width stuff 1.15
        reg signed [15:0] cosine_angle_y;
        reg signed [15:0] sine_angle_z; // need to discuss on width stuff 1.15
        reg signed [15:0] cosine_angle_z;
        reg signed [15:0] light_sine_angle, light_cosine_angle;
        reg signed [15:0] light_sine_angle_x, light_cosine_angle_x;

        // intermediate sutff
        

<<<<<<< HEAD
        wire signed [31:0] cos_of_x0_y, cos_of_x1_y, cos_of_x2_y, cos_of_z0_y, cos_of_z1_y, cos_of_z2_y, cos_of_nx_y, cos_of_nz_y, cos_of_lx_y, cos_of_lz_y;
        wire signed [31:0] sin_of_x0_y, sin_of_x1_y, sin_of_x2_y, sin_of_z0_y, sin_of_z1_y, sin_of_z2_y, sin_of_nx_y, sin_of_nz_y, sin_of_lx_y, sin_of_lz_y;
=======
        wire signed [31:0] light_a1, light_a3, light_b1, light_b2, light_b3, light_c1, light_c2, light_c3;
        wire signed [47:0] lx_out_intermediate_a, lx_out_intermediate_b, lx_out_intermediate_c;
        wire signed [47:0] ly_out_intermediate_b, ly_out_intermediate_c;
        wire signed [47:0] lz_out_intermediate_a, lz_out_intermediate_b, lz_out_intermediate_c;
>>>>>>> 8113b8b0d3364b9afbf21e9169df3b825c9d0d25

       
        wire signed [15:0] translation_of_x0, translation_of_y0, translation_of_z0;
        wire signed [15:0] translation_of_x1, translation_of_y1, translation_of_z1;
        wire signed [15:0] translation_of_x2, translation_of_y2, translation_of_z2;
        wire signed [15:0] translation_of_nx, translation_of_ny, translation_of_nz;
        wire signed [47:0] sum_x0, sum_x1, sum_x2, sum_nx, sum_y0, sum_y1, sum_y2, sum_ny, sum_z0, sum_z1, sum_z2, sum_nz; 
        wire signed [47:0] sum_lx, sum_ly, sum_lz;

        // default light direction is directly towards the object from the front
        parameter signed [15:0] LIGHT_X = 0;
        parameter signed [15:0] LIGHT_Y = 0;
        parameter signed [15:0] LIGHT_Z = -16384;



    
        // change to -360 to 360 decimal in a 12 bit format
        sine_rom sine(sine_addr, clk, sine_data); // i feel like it makes the msot sense using an address sine addr since i dont intend for rotation to change

        // always @ (*) begin
        //     case (state) 

        //         IDLE: begin 
        //             // load sin
        //             sine_addr <= sine_addr + rotation; // rotation (10.6 + 10.6)

        //         end

        //         LOAD_SIN: begin 
        //             //load cos
        //             // https://electronicstechnician.tpub.com/14091/css/Binary-Angular-Measurement-316.htm
        //             sine_addr <= sine_addr + 12'd1024; // theres prob a better way to do this(we are using brads because i hate conversion)
        //             // consider wrap around once past 360(for both cases)

                    
        //         end
        //         // LOAD_COS: begin 
        //         //     // https://electronicstechnician.tpub.com/14091/css/Binary-Angular-Measurement-316.htm
        //         //     sine_addr <= sine_addr + 12'd1024; // theres prob a better way to do this(we are using brads because i hate conversion)
        //         //     // consider wrap around once past 360(for both cases)
        //         // end

        //         default sine_addr <= 12'b0; // should be 12 bit

        //     endcase  
        // end

        // set addresses for angle loading
        always @(*) begin
            case (state)
                // IDLE: sine_addr = rotation;
<<<<<<< HEAD
                IDLE: sine_addr = rotatation_x; 
=======
                IDLE: sine_addr = rotation_x; 
>>>>>>> 8113b8b0d3364b9afbf21e9169df3b825c9d0d25
                LOAD_ANGLES: begin
                    case (angle_step) // add more cases for 3 axis
                        // 3'd0: sine_addr = rotation + 12'd1024;
                        // 3'd1: sine_addr = light_rotate;
                        // 3'd2: sine_addr = light_rotate + 12'd1024;
                        // 3'd3: sine_addr = rotation;
                        // default: sine_addr = rotation;
<<<<<<< HEAD
                        3'd0: sine_addr = rotation_x + 12'd1024;
                        3'd1: sine_addr = light_rotate;
                        3'd2: sine_addr = light_rotate + 12'd1024;
                        3'd3: sine_addr = rotation_y;
                        3'd4: sine_addr = rotation_y + 12'd1024;
                        3'd5: sine_addr = rotation_z;
                        3'd6: sine_addr = rotation_z + 12'd1024;
                        3'd7: sine_addr = rotation_x;
=======
                        4'd0: sine_addr = rotation_x + 12'd1024;
                        4'd1: sine_addr = light_rotate;
                        4'd2: sine_addr = light_rotate + 12'd1024;
                        4'd3: sine_addr = rotation_y;
                        4'd4: sine_addr = rotation_y + 12'd1024;
                        4'd5: sine_addr = rotation_z;
                        4'd6: sine_addr = rotation_z + 12'd1024;
                        4'd7: sine_addr = light_rotate_x;
                        4'd8: sine_addr = light_rotate_x + 12'd1024;
                        4'd9: sine_addr = rotation_x;
>>>>>>> 8113b8b0d3364b9afbf21e9169df3b825c9d0d25
                        default: sine_addr = rotation_x;
                    endcase
                end
                default: sine_addr = rotation_x;
            endcase
        end

        always @ (posedge clk or posedge rst) begin
            if (rst) begin
                x0_out <= 0;
                x1_out <= 0; 
                x2_out <= 0; 
                y0_out <= 0; 
                y1_out <= 0; 
                y2_out <= 0;
                z0_out <= 0; 
                z1_out <= 0; 
                z2_out <= 0;
                nx_out <= 0; 
                ny_out <= 0; 
                nz_out <= 0; 
                light_x_out <= LIGHT_X;
                light_y_out <= LIGHT_Y;
                light_z_out <= LIGHT_Z;

                is_done <= 1'b0;
                state <= IDLE; 
                angle_step <= 0;
                compute_step <= 0;

            end
            else begin 
                case (state) 
                IDLE: begin 
                    is_done  <= 1'b0;
                    // sine_addr <= 12'b0; 
                    // we want this to be ready by load_sin
                    // cur_angle <= 12'b0;
                    if (start) begin
                        angle_step <= 0;
                        compute_step <= 0;
                        state <= LOAD_ANGLES;
                    end

                end 

                LOAD_ANGLES: begin
                    case (angle_step)
                        // 3'd0: sine_angle <= sine_data;
                        // 3'd1: cosine_angle <= sine_data;
                        // 3'd2: light_sine_angle <= sine_data;
                        // 3'd3: light_cosine_angle <= sine_data;
<<<<<<< HEAD
                        3'd0: sine_angle_x = sine_data;
                        3'd1: cosine_angle_x = sine_data;
                        3'd2: light_sine_angle = sine_data;// set this to y or smth
                        3'd3: light_cosine_angle = sine_data;
                        3'd4: sine_angle_y = sine_data;
                        3'd5: cosine_angle_y = sine_data;
                        3'd6: sine_angle_z = sine_data;
                        3'd7: cosine_angle_z = sine_data; 
                    endcase
                    if (angle_step == 7)
=======
                        4'd0: sine_angle_x <= sine_data;
                        4'd1: cosine_angle_x <= sine_data;
                        4'd2: light_sine_angle <= sine_data;// set this to y or smth
                        4'd3: light_cosine_angle <= sine_data;
                        4'd4: sine_angle_y <= sine_data;
                        4'd5: cosine_angle_y <= sine_data;
                        4'd6: sine_angle_z <= sine_data;
                        4'd7: cosine_angle_z <= sine_data;
                        4'd8: light_sine_angle_x <= sine_data;
                        4'd9: light_cosine_angle_x <= sine_data;
                    endcase
                    if (angle_step == 9)
>>>>>>> 8113b8b0d3364b9afbf21e9169df3b825c9d0d25
                        state <= COMPUTE;
                    else
                        angle_step <= angle_step + 1'b1;
                end

                // add a compute stage so we have 1 cycle to calculate --> avoids timing violation

                COMPUTE: begin 
                    if (compute_step == 2) begin
                        x0_out <= sum_x0;
                        y0_out <= sum_y0;
                        z0_out <= sum_z0; 
                        
                        x1_out <= sum_x1;
                        y1_out <= sum_y1;
                        z1_out <= sum_z1;

                        x2_out <= sum_x2;
                        y2_out <= sum_y2;
                        z2_out <= sum_z2;
                        // x0_out <= x0;
                        // y0_out <= y0;
                        // z0_out <= z0 + 16'd3072;

                        // x1_out <= x1;
                        // y1_out <= y1;
                        // z1_out <= z1 + 16'd3072;

                        // x2_out <= x2;
                        // y2_out <= y2;
                        // z2_out <= z2 + 16'd3072;

                        nx_out <= sum_nx;
                        ny_out <= sum_ny; 
                        nz_out <= sum_nz;
                        // nx_out <= nx;
                        // ny_out <= ny;
                        // nz_out <= nz;

                        light_x_out <= sum_lx;
                        light_y_out <= sum_ly;
                        light_z_out <= sum_lz;
                        // light_x_out <= LIGHT_X;
                        // light_y_out <= LIGHT_Y;
                        // light_z_out <= LIGHT_Z;
                        state <= DONE;// iify
                    end
                    else begin
                        compute_step <= compute_step + 1'b1;
                    end
                end

                DONE: begin 
                    //do adjustments to sine/cosine angle if needed

                    is_done <= 1'b1; 
                    state <= IDLE; 
                end
                endcase
            end
        end


        // now do smth with the rotation/transformation matrix

        // parameter a1 = cosine_angle; 
        // parameter a3 = sine_angle;
        // parameter b2 = 1;
        // parameter c1 = -sine_angle; // check 
        // parameter c3 = cosine_angle; 


        // always @ (*)


        // need to do bit corrections
        // if statement for rotation?
        // https://electronics.stackexchange.com/questions/270849/how-to-multiply-fixed-point-numbers-of-different-format

        //move assign to always block
        // https://chipverify.com/verilog/verilog-operators 


        // these are for multiplication with cosine/sines and are intermediate products to be used later
        // x0, y0, z0

        // intermdiate wires

        // holy shit

        
        // 32 bits


        // use the big boy transformation matrix from wikipedia
        // https://en.wikipedia.org/wiki/Rotation_matrix#General_3D_rotations
        // i hate fixed point
        // make sure all intermediates have enough width 
        // defining the matrix here
        
<<<<<<< HEAD
        wire signed [47:0] xyz_angles_b1, xyz_angles_b2, xyz_angles_c1, xyz_angles_c2;   
        wire signed [31:0] xz_angles_b1, xz_angles_b2, xz_angles_c1, xz_angles_c2; 
        wire signed [31:0] a1, a2, a3, b1, b2, b3, c1, c2, c3;

        assign xyz_angles_b1 = cosine_angle_z * sine_angle_y * sine_angle_x >>> 30;
        assign xz_angles_b1 = sine_angle_z * cosine_angle_x >>> 15;
        assign xyz_angles_b2 = sine_angle_z * sine_angle_y * sine_angle_x >>> 30;
        assign xz_angles_b2 = cosine_angle_z * cosine_angle_x >>> 15;

        assign xyz_angles_c1 = cosine_angle_z * sine_angle_y * cosine_angle_x >>> 30;
        assign xz_angles_c1 = sine_angle_z * sine_angle_x >>> 15; 
        assign xyz_angles_c2 = sine_angle_z * sine_angle_y * cosine_angle_x >>> 30;
        assign xz_angles_c2 = cosine_angle_z * sine_angle_x >>> 15;

        // letter means columns
        assign a1 = cosine_angle_z * cosine_angle_x >>> 15; // 1.15 * 1.15 shift right by uhhhhhh 15 to get binary point back
        assign a2 = sine_angle_z * cosine_angle_y >>> 15; 
        assign a3 = -sine_angle_y; 

        assign b1 = xyz_angles_b1 - xz_angles_b1; // alr in desired 1.15
        assign b2 = xyz_angles_b2 + xz_angles_b2; 
        assign b3 = cosine_angle_y * sine_angle_x >>> 15;

        assign c1 = xyz_angles_c1 + xz_angles_c1;
        assign c2 = xyz_angles_c2 + xz_angles_c2; 
        assign c3 = cosine_angle_y * cosine_angle_x >>> 15; 

        // vector matrix multiplication
        // 1.15 * 8.8 means position bit is at 23, so shift right to 15 to get our 8.8 back
        
        assign x0_out_intermediate_a = x0 * a1 >>> 15; 
        assign x0_out_intermediate_b = y0 * b1 >>> 15;
        assign x0_out_intermediate_c = z0 * c1 >>> 15;

        assign y0_out_intermediate_a = x0 * a2 >>> 15; 
        assign y0_out_intermediate_b = y0 * b2 >>> 15;
        assign y0_out_intermediate_c = z0 * c2 >>> 15;

        assign z0_out_intermediate_a = x0 * a3 >>> 15; 
        assign z0_out_intermediate_b = y0 * b3 >>> 15;
        assign z0_out_intermediate_c = z0 * c3 >>> 15;

        assign sum_x0 = x0_out_intermediate_a + x0_out_intermediate_b + x0_out_intermediate_c + translation_x;
        assign sum_y0 = y0_out_intermediate_a + y0_out_intermediate_b + y0_out_intermediate_c;
=======

        // need intermediates for intermediates
        // better to do a single shift at the end

        reg signed [31:0] xyz_inner_b12, xyz_inner_c12; // xyz_inner_b2, xyz_inner_c2;

        // cut down on multiplication(do it in multiple cycles)
        reg signed [47:0] xyz_angles_b1, xyz_angles_b2, xyz_angles_c1, xyz_angles_c2;  

        reg signed [31:0] xz_angles_b1, xz_angles_b2, xz_angles_c1, xz_angles_c2; 
        reg signed [31:0] a1_scaled, a2_scaled, a3_scaled, b1_scaled, b2_scaled, b3_scaled, c1_scaled, c2_scaled, c3_scaled;
        wire signed [15:0] a1, a2, a3, b1, b2, b3, c1, c2, c3;

        wire signed [47:0] x0_out_intermediate_a, x0_out_intermediate_b, x0_out_intermediate_c;
        wire signed [47:0] y0_out_intermediate_a, y0_out_intermediate_b, y0_out_intermediate_c;
        wire signed [47:0] z0_out_intermediate_a, z0_out_intermediate_b, z0_out_intermediate_c;

        wire signed [47:0] x1_out_intermediate_a, x1_out_intermediate_b, x1_out_intermediate_c;
        wire signed [47:0] y1_out_intermediate_a, y1_out_intermediate_b, y1_out_intermediate_c;
        wire signed [47:0] z1_out_intermediate_a, z1_out_intermediate_b, z1_out_intermediate_c;

        wire signed [47:0] x2_out_intermediate_a, x2_out_intermediate_b, x2_out_intermediate_c;
        wire signed [47:0] y2_out_intermediate_a, y2_out_intermediate_b, y2_out_intermediate_c;
        wire signed [47:0] z2_out_intermediate_a, z2_out_intermediate_b, z2_out_intermediate_c;

        wire signed [47:0] nx_out_intermediate_a, nx_out_intermediate_b, nx_out_intermediate_c;
        wire signed [47:0] ny_out_intermediate_a, ny_out_intermediate_b, ny_out_intermediate_c;
        wire signed [47:0] nz_out_intermediate_a, nz_out_intermediate_b, nz_out_intermediate_c;



        always@ (posedge clk) begin

            xyz_inner_b12 <= sine_angle_y * sine_angle_x; // do a shift later
            // assign xyz_inner_b2 = sine_angle_z * sine_angle_y; 
            xyz_inner_c12 <= sine_angle_y * cosine_angle_x; 
            // assign xyz_inner_c2 = sine_angle_z * sine_angle_y;

            xyz_angles_b1 <= (cosine_angle_z * xyz_inner_b12) >>> 30; // precompute some values once
            xz_angles_b1 <= (sine_angle_z * cosine_angle_x) >>> 15;
            xyz_angles_b2 <= (sine_angle_z * xyz_inner_b12) >>> 30;
            xz_angles_b2 <= (cosine_angle_z * cosine_angle_x) >>> 15;

            xyz_angles_c1 <= (cosine_angle_z * xyz_inner_c12) >>> 30;
            xz_angles_c1 <= (sine_angle_z * sine_angle_x) >>> 15; 
            xyz_angles_c2 <= (sine_angle_z * xyz_inner_c12) >>> 30;
            xz_angles_c2 <= (cosine_angle_z * sine_angle_x) >>> 15;

            // letter means columns
            a1_scaled <= (cosine_angle_z * cosine_angle_y); // 1.15 * 1.15 shift right by uhhhhhh 15 to get binary point back
            a2_scaled <= (sine_angle_z * cosine_angle_y); 
            a3_scaled <= -sine_angle_y; 

            b1_scaled <= xyz_angles_b1 - xz_angles_b1; // alr in desired 1.15
            b2_scaled <= xyz_angles_b2 + xz_angles_b2; 
            b3_scaled <= (cosine_angle_y * sine_angle_x);

            c1_scaled <= xyz_angles_c1 + xz_angles_c1;
            c2_scaled <= xyz_angles_c2 - xz_angles_c2; 
            c3_scaled <= (cosine_angle_y * cosine_angle_x); 

        end
        // vector matrix multiplication
        // 1.15 * 8.8 means position bit is at 23, so shift right to 15 to get our 8.8 back
        assign a1 = a1_scaled >>> 15;
        assign a2 = a2_scaled >>> 15;
        assign a3 = a3_scaled;
        assign b1 = b1_scaled;
        assign b2 = b2_scaled;
        assign b3 = b3_scaled >>> 15;
        assign c1 = c1_scaled;
        assign c2 = c2_scaled;
        assign c3 = c3_scaled >>> 15;
        assign x0_out_intermediate_a = (x0 * a1) >>> 15;
        assign x0_out_intermediate_b = (y0 * b1) >>> 15;
        assign x0_out_intermediate_c = (z0 * c1) >>> 15;

        assign y0_out_intermediate_a = (x0 * a2) >>> 15; 
        assign y0_out_intermediate_b = (y0 * b2) >>> 15;
        assign y0_out_intermediate_c = (z0 * c2) >>> 15;

        assign z0_out_intermediate_a = (x0 * a3) >>> 15; 
        assign z0_out_intermediate_b = (y0 * b3) >>> 15;
        assign z0_out_intermediate_c = (z0 * c3) >>> 15;

        assign sum_x0 = x0_out_intermediate_a + x0_out_intermediate_b + x0_out_intermediate_c + translation_x;
        assign sum_y0 = y0_out_intermediate_a + y0_out_intermediate_b + y0_out_intermediate_c + translation_y;
>>>>>>> 8113b8b0d3364b9afbf21e9169df3b825c9d0d25
        assign sum_z0 = z0_out_intermediate_a + z0_out_intermediate_b + z0_out_intermediate_c + translation_z;

        // x1,y1,z1

<<<<<<< HEAD
        assign x1_out_intermediate_a = x1 * a1 >>> 15; 
        assign x1_out_intermediate_b = y1 * b1 >>> 15;
        assign x1_out_intermediate_c = z1 * c1 >>> 15;

        assign y1_out_intermediate_a = x1 * a2 >>> 15; 
        assign y1_out_intermediate_b = y1 * b2 >>> 15;
        assign y1_out_intermediate_c = z1 * c2 >>> 15;

        assign z1_out_intermediate_a = x1 * a3 >>> 15; 
        assign z1_out_intermediate_b = y1 * b3 >>> 15;
        assign z1_out_intermediate_c = z1 * c3 >>> 15;

        assign sum_x1 = x1_out_intermediate_a + x1_out_intermediate_b + x1_out_intermediate_c + translation_x;
        assign sum_y1 = y1_out_intermediate_a + y1_out_intermediate_b + y1_out_intermediate_c;
=======
        assign x1_out_intermediate_a = (x1 * a1) >>> 15; 
        assign x1_out_intermediate_b = (y1 * b1) >>> 15;
        assign x1_out_intermediate_c = (z1 * c1) >>> 15;

        assign y1_out_intermediate_a = (x1 * a2) >>> 15; 
        assign y1_out_intermediate_b = (y1 * b2) >>> 15;
        assign y1_out_intermediate_c = (z1 * c2) >>> 15;

        assign z1_out_intermediate_a = (x1 * a3) >>> 15; 
        assign z1_out_intermediate_b = (y1 * b3) >>> 15;
        assign z1_out_intermediate_c = (z1 * c3) >>> 15;

        assign sum_x1 = x1_out_intermediate_a + x1_out_intermediate_b + x1_out_intermediate_c + translation_x;
        assign sum_y1 = y1_out_intermediate_a + y1_out_intermediate_b + y1_out_intermediate_c + translation_y;
>>>>>>> 8113b8b0d3364b9afbf21e9169df3b825c9d0d25
        assign sum_z1 = z1_out_intermediate_a + z1_out_intermediate_b + z1_out_intermediate_c + translation_z;

        // x2,y2,z2

<<<<<<< HEAD
        assign x2_out_intermediate_a = x2 * a1 >>> 15; 
        assign x2_out_intermediate_b = y2 * b1 >>> 15;
        assign x2_out_intermediate_c = z2 * c1 >>> 15;

        assign y2_out_intermediate_a = x2 * a2 >>> 15; 
        assign y2_out_intermediate_b = y2 * b2 >>> 15;
        assign y2_out_intermediate_c = z2 * c2 >>> 15;

        assign z2_out_intermediate_a = x2 * a3 >>> 15; 
        assign z2_out_intermediate_b = y2 * b3 >>> 15;
        assign z2_out_intermediate_c = z2 * c3 >>> 15;

        assign sum_x2 = x2_out_intermediate_a + x2_out_intermediate_b + x2_out_intermediate_c + translation_x;
        assign sum_y2 = y2_out_intermediate_a + y2_out_intermediate_b + y2_out_intermediate_c;
=======
        assign x2_out_intermediate_a = (x2 * a1) >>> 15; 
        assign x2_out_intermediate_b = (y2 * b1) >>> 15;
        assign x2_out_intermediate_c = (z2 * c1) >>> 15;

        assign y2_out_intermediate_a = (x2 * a2) >>> 15; 
        assign y2_out_intermediate_b = (y2 * b2) >>> 15;
        assign y2_out_intermediate_c = (z2 * c2) >>> 15;

        assign z2_out_intermediate_a = (x2 * a3) >>> 15; 
        assign z2_out_intermediate_b = (y2 * b3) >>> 15;
        assign z2_out_intermediate_c = (z2 * c3) >>> 15;

        assign sum_x2 = x2_out_intermediate_a + x2_out_intermediate_b + x2_out_intermediate_c + translation_x;
        assign sum_y2 = y2_out_intermediate_a + y2_out_intermediate_b + y2_out_intermediate_c + translation_y;
>>>>>>> 8113b8b0d3364b9afbf21e9169df3b825c9d0d25
        assign sum_z2 = z2_out_intermediate_a + z2_out_intermediate_b + z2_out_intermediate_c + translation_z;

        // nx, ny, nz

<<<<<<< HEAD
        assign nx_out_intermediate_a = nx * a1 >>> 15; 
        assign nx_out_intermediate_b = ny * b1 >>> 15;
        assign nx_out_intermediate_c = nz * c1 >>> 15;

        assign ny_out_intermediate_a = x2 * a2 >>> 15; 
        assign ny_out_intermediate_b = y2 * b2 >>> 15;
        assign ny_out_intermediate_c = z2 * c2 >>> 15;

        assign nz_out_intermediate_a = x2 * a3 >>> 15; 
        assign nz_out_intermediate_b = y2 * b3 >>> 15;
        assign nz_out_intermediate_c = z2 * c3 >>> 15;
=======
        assign nx_out_intermediate_a = (nx * a1) >>> 15; 
        assign nx_out_intermediate_b = (ny * b1) >>> 15;
        assign nx_out_intermediate_c = (nz * c1) >>> 15;

        assign ny_out_intermediate_a = (nx * a2) >>> 15; 
        assign ny_out_intermediate_b = (ny * b2) >>> 15;
        assign ny_out_intermediate_c = (nz * c2) >>> 15;

        assign nz_out_intermediate_a = (nx * a3) >>> 15; 
        assign nz_out_intermediate_b = (ny * b3) >>> 15;
        assign nz_out_intermediate_c = (nz * c3) >>> 15;
>>>>>>> 8113b8b0d3364b9afbf21e9169df3b825c9d0d25

        assign sum_nx = nx_out_intermediate_a + nx_out_intermediate_b + nx_out_intermediate_c;
        assign sum_ny = ny_out_intermediate_a + ny_out_intermediate_b + ny_out_intermediate_c;
        assign sum_nz = nz_out_intermediate_a + nz_out_intermediate_b + nz_out_intermediate_c;

<<<<<<< HEAD









        

=======
>>>>>>> 8113b8b0d3364b9afbf21e9169df3b825c9d0d25
        // // y axis
        // assign cos_of_x0_y = cosine_angle_y * x0 >>> 15; // fractional bits add up to 23, want 8
        // assign sin_of_z0_y = sine_angle_y * z0 >>> 15; // take the lower terms (where the decimal in the middle or smth)
        // assign translation_of_x0 =  translation_x; //UPDATE this is alr fixed point dont shift


        // assign sum_x0 = cos_of_x0_y + sin_of_z0_y + translation_of_x0; // since 8.8 no need to shift

        // assign translation_of_y0 =  translation_y;
        // assign sum_y0 = y0 + translation_of_y0; // alr in 8.8 

        // assign cos_of_z0_y = cosine_angle_y * z0 >>> 15;
        // assign sin_of_x0_y = sine_angle_y * x0 >>> 15; 
        // assign translation_of_z0 =  translation_z;
        // assign sum_z0 = (-sin_of_x0_y) + cos_of_z0_y + translation_of_z0 + 16'b0000110000000000;  // add 12 fixed point


        // // x1 ,y1 ,z1
        // assign cos_of_x1_y = cosine_angle_y * x1 >>> 15;
        // assign sin_of_z1_y = sine_angle_y * z1 >>> 15;
        // assign translation_of_x1 =  translation_x;
        // assign sum_x1 = cos_of_x1_y + sin_of_z1_y + translation_of_x1; // since 8.8 no need to shift

        // assign translation_of_y1 =  translation_y;
        // assign sum_y1 = y1 + translation_of_y1; // alr in 8.8 

        // assign cos_of_z1_y = cosine_angle_y * z1 >>> 15;
        // assign sin_of_x1_y = sine_angle_y * x1 >>> 15; 
        // assign translation_of_z1 = translation_z;
        // assign sum_z1 = (-sin_of_x1_y) + cos_of_z1_y + translation_of_z1 + 16'b0000110000000000; 


        // // x2, y2, z2
        // assign cos_of_x2_y = cosine_angle_y * x2 >>> 15;
        // assign sin_of_z2_y = sine_angle_y * z2 >>> 15;
        // assign translation_of_x2 = translation_x;
        // assign sum_x2 = cos_of_x2_y + sin_of_z2_y + translation_of_x2; // since 8.8 no need to shift

        // assign translation_of_y2 = translation_y;
        // assign sum_y2 = y2 + translation_of_y2; // alr in 8.8 

        // assign cos_of_z2_y = cosine_angle_y * z2 >>> 15;
        // assign sin_of_x2_y = sine_angle_y * x2 >>> 15; 
        // assign translation_of_z2 = translation_z;
        // assign sum_z2 = (-sin_of_x2_y) + cos_of_z2_y + translation_of_z2 + 16'b0000110000000000; // 12 in 8.8


        // // normal vector stuff
        // // nx, ny, nz
        // assign cos_of_nx_y = cosine_angle_y * nx >>> 15;
        // assign sin_of_nz_y = sine_angle_y * nz >>> 15;
        // // assign translation_of_nx = translate * translation_x;
        // assign sum_nx = cos_of_nx_y + sin_of_nz_y; // since 8.8 no need to shift

        // // assign translation_of_ny = translate * translation_y;
        // assign sum_ny = ny; // alr in 8.8 

        // assign cos_of_nz_y = cosine_angle_y * nz >>> 15;
        // assign sin_of_nx_y = sine_angle_y * nx >>> 15; 
        // // assign translation_of_nz = translate * translation_z;
        // assign sum_nz = (-sin_of_nx_y) + cos_of_nz_y; 



        // rotate the light vector in the same way as the normal
<<<<<<< HEAD
        assign cos_of_lx = light_cosine_angle * LIGHT_X >>> 15;
        assign sin_of_lz = light_sine_angle * LIGHT_Z >>> 15;
        assign sum_lx = cos_of_lx + sin_of_lz;

        assign sum_ly = LIGHT_Y;

        assign cos_of_lz = light_cosine_angle * LIGHT_Z >>> 15;
        assign sin_of_lx = light_sine_angle * LIGHT_X >>> 15;
        assign sum_lz = (-sin_of_lx) + cos_of_lz;
=======
        assign light_a1 = light_cosine_angle;
        // light has no z axis rotation so we dont need a2
        assign light_a3 = -light_sine_angle;

        assign light_b1 = (light_sine_angle * light_sine_angle_x) >>> 15;
        assign light_b2 = light_cosine_angle_x;
        assign light_b3 = (light_cosine_angle * light_sine_angle_x);

        assign light_c1 = (light_sine_angle * light_cosine_angle_x) >>> 15;
        assign light_c2 = -light_sine_angle_x;
        assign light_c3 = (light_cosine_angle * light_cosine_angle_x);

        assign lx_out_intermediate_a = (LIGHT_X * light_a1) >>> 15;
        assign lx_out_intermediate_b = (LIGHT_Y * light_b1) >>> 15;
        assign lx_out_intermediate_c = (LIGHT_Z * light_c1) >>> 15;

        assign ly_out_intermediate_b = (LIGHT_Y * light_b2) >>> 15;
        assign ly_out_intermediate_c = (LIGHT_Z * light_c2) >>> 15;

        assign lz_out_intermediate_a = (LIGHT_X * light_a3) >>> 15;
        assign lz_out_intermediate_b = (LIGHT_Y * light_b3) >>> 30;
        assign lz_out_intermediate_c = (LIGHT_Z * light_c3) >>> 30;

        assign sum_lx = lx_out_intermediate_a + lx_out_intermediate_b + lx_out_intermediate_c;
        assign sum_ly = ly_out_intermediate_b + ly_out_intermediate_c;
        assign sum_lz = lz_out_intermediate_a + lz_out_intermediate_b + lz_out_intermediate_c;
>>>>>>> 8113b8b0d3364b9afbf21e9169df3b825c9d0d25

    endmodule
