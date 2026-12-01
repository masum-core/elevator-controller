module elevator_controller(
    input clk,
    input rst,
    input [3:0] floor_req,
    input emergency_stop,
    output reg moving_up,
    output reg moving_down,
    output reg motor_stop,
    output reg [1:0] current_floor
);

    parameter idle      = 2'b00;
    parameter move_up   = 2'b01;
    parameter move_down = 2'b10;
    parameter emergency = 2'b11;

    reg [1:0] cs, ns, target_floor;

    // Sequential logic: state register
    always @(posedge clk or posedge rst) begin
        if (rst)
            cs <= idle;
        else
            cs <= ns;
    end

    // Assigning target floor (combinational, blocking assignments)
    // floor_req is one-hot: 0001 = floor 0, 0010 = floor 1,
    // 0100 = floor 2, 1000 = floor 3.
    // No request -> hold the current floor, so the lift stays still.
    always @(*) begin
        target_floor = current_floor;
        if (floor_req[0])
            target_floor = 2'd0;
        else if (floor_req[1])
            target_floor = 2'd1;
        else if (floor_req[2])
            target_floor = 2'd2;
        else if (floor_req[3])
            target_floor = 2'd3;
    end

    // Move up / down logic: update floor only while moving,
    // and never wrap past floor 3 or below floor 0.
    // Stop incrementing once the target is reached, otherwise
    // the floor would overshoot by one on the last clock.
    always @(posedge clk or posedge rst) begin
        if (rst)
            current_floor <= 2'd0;
        else begin
            if (cs == move_up && current_floor < target_floor && current_floor < 2'd3)
                current_floor <= current_floor + 1;
            else if (cs == move_down && current_floor > target_floor && current_floor > 2'd0)
                current_floor <= current_floor - 1;
        end
    end

    // Next state logic
    // Emergency has the highest priority.
    always @(*) begin
        if (emergency_stop) begin
            ns = emergency;
        end else begin
            case (cs)
                idle: begin
                    if (target_floor > current_floor)
                        ns = move_up;
                    else if (target_floor < current_floor)
                        ns = move_down;
                    else
                        ns = idle;
                end
                move_up: begin
                    if (target_floor < current_floor)
                        ns = move_down;
                    else if (target_floor == current_floor)
                        ns = idle;
                    else
                        ns = move_up;
                end
                move_down: begin
                    if (target_floor > current_floor)
                        ns = move_up;
                    else if (target_floor == current_floor)
                        ns = idle;
                    else
                        ns = move_down;
                end
                emergency: begin
                    // emergency_stop is 0 here, so leave emergency
                    ns = idle;
                end
                default: ns = idle;
            endcase
        end
    end

    // Output logic
    always @(*) begin
        moving_up   = 1'b0;
        moving_down = 1'b0;
        motor_stop  = 1'b0;

        case (cs)
            move_up:   moving_up = 1'b1;
            move_down: moving_down = 1'b1;
            emergency: motor_stop = 1'b1;
            idle:      motor_stop = 1'b1;
            default:   motor_stop = 1'b1;
        endcase
    end

endmodule
