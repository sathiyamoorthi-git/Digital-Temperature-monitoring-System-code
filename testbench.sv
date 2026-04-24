
// Testbench: tb_body_temp_monitor_fpga_display_led_buzzer

module tb_body_temp_monitor_fpga_display_led_buzzer;
    reg clk;
    reg reset;
    reg [7:0] sensor_temp;
    wire low_temp_led;
    wire normal_temp_led;
    wire high_temp_led;
    wire buzzer;
    wire [7:0] temp_out;

    // Instantiate DUT
    body_temp_monitor_fpga_display_led_buzzer uut (
        .clk(clk),
        .reset(reset),
        .temp(sensor_temp),
        .low_temp_led(low_temp_led),
        .normal_temp_led(normal_temp_led),
        .high_temp_led(high_temp_led),
        .buzzer(buzzer),
        .temp_out(temp_out)
    );

    // 50 MHz clock (20 ns period)
    initial clk = 0;
    always #10 clk = ~clk;

    // Reset and initial conditions
    initial begin
        reset = 1;
        sensor_temp = 8'd35;
        #25 reset = 0; // release reset after 25 ns
    end

    // Temperature changing behavior
    reg direction = 1; // 1 = increasing, 0 = decreasing
    always @(posedge clk) begin
        if (!reset) begin
            if (direction)
                sensor_temp <= sensor_temp + 1;
            else
                sensor_temp <= sensor_temp - 1;

            // Reverse direction at limits (oscillating pattern)
            if (sensor_temp >= 41)
                direction <= 0;
            else if (sensor_temp <= 34)
                direction <= 1;
        end
    end

    // Waveform dump and simulation time
    initial begin
        $dumpfile("body_temp_display_led_buzzer.vcd");
        $dumpvars(0, tb_body_temp_monitor_fpga_display_led_buzzer);
        #250 $finish;
    end
endmodule
