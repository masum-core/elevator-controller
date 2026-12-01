`timescale 1ns / 1ps
// Testbench for elevator_controller
// Clock: 10 ns period (100 MHz), same as the design expects.
// floor_req is one-hot: 0001 = floor 0, 0010 = floor 1,
// 0100 = floor 2, 1000 = floor 3.

module tb_elevator_controller;

    reg clk = 0;
    reg rst = 1;
    reg [3:0] floor_req = 4'b0000;
    reg emergency_stop = 0;

    wire moving_up, moving_down, motor_stop;
    wire [1:0] current_floor;

    elevator_controller dut (
        .clk(clk),
        .rst(rst),
        .floor_req(floor_req),
        .emergency_stop(emergency_stop),
        .moving_up(moving_up),
        .moving_down(moving_down),
        .motor_stop(motor_stop),
        .current_floor(current_floor)
    );

    // 10 ns clock
    always #5 clk = ~clk;

    // Wait for N clock cycles
    task wait_cycles(input integer n);
        integer i;
        begin
            for (i = 0; i < n; i = i + 1)
                @(posedge clk);
        end
    endtask

    // Check the floor and print PASS / FAIL
    task check_floor(input [1:0] expected, input [127:0] test_name);
        begin
            if (current_floor == expected)
                $display("PASS: %0s - floor = %0d (expected %0d)",
                         test_name, current_floor, expected);
            else
                $display("FAIL: %0s - floor = %0d (expected %0d)",
                         test_name, current_floor, expected);
        end
    endtask

    initial begin
        $display("Time  rst req  emerg floor up down stop");
        $monitor("%0t  %b  %b  %b  %0d  %b  %b  %b",
                 $time, rst, floor_req, emergency_stop,
                 current_floor, moving_up, moving_down, motor_stop);

        // --- Test 1: Reset (check while rst is still 1) ---
        wait_cycles(2);
        check_floor(2'd0, "Reset");
        rst = 0;
        wait_cycles(2);

        // --- Test 2: Go to floor 2 ---
        $display("\n--- Request floor 2 ---");
        floor_req = 4'b0100;
        wait_cycles(10);
        floor_req = 4'b0000;
        wait_cycles(2);
        check_floor(2'd2, "Go to floor 2");

        // --- Test 3: Go down to floor 0 ---
        $display("\n--- Request floor 0 ---");
        floor_req = 4'b0001;
        wait_cycles(10);
        floor_req = 4'b0000;
        wait_cycles(2);
        check_floor(2'd0, "Go to floor 0");

        // --- Test 4: Go to floor 3 ---
        $display("\n--- Request floor 3 ---");
        floor_req = 4'b1000;
        wait_cycles(10);
        floor_req = 4'b0000;
        wait_cycles(2);
        check_floor(2'd3, "Go to floor 3");

        // --- Test 5: Emergency stop ---
        $display("\n--- Emergency stop ---");
        floor_req = 4'b0100;
        wait_cycles(2);
        emergency_stop = 1;
        wait_cycles(3);
        if (motor_stop == 1'b1 && moving_up == 1'b0 && moving_down == 1'b0)
            $display("PASS: Emergency - motor stopped");
        else
            $display("FAIL: Emergency - up=%b down=%b stop=%b",
                     moving_up, moving_down, motor_stop);
        emergency_stop = 0;
        floor_req = 4'b0000;
        wait_cycles(3);

        $display("\n--- Simulation finished ---");
        $finish;
    end

endmodule
