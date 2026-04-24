// Code your design here
 

// Module: body_temp_monitor_fpga_display_led_buzzer
// Description: Temperature monitor with LED and buzzer display messages

module body_temp_monitor_fpga_display_led_buzzer (
    input        clk,           // System clock
    input        reset,         // Active-high reset
    input  [7:0] temp,          // 8-bit temperature input
    output reg   low_temp_led,     // LED ON for low temperature
    output reg   normal_temp_led,  // LED ON for normal temperature
    output reg   high_temp_led,    // LED ON for high temperature
    output reg   buzzer,           // ON when temp > 38°C
    output reg [7:0] temp_out      // Mirror of temperature input
);

    // Temperature thresholds
    parameter LOW_THRESHOLD  = 8'd36;
    parameter HIGH_THRESHOLD = 8'd38;

    integer print_count;

    // Initialization (for simulation)
    initial begin
        print_count = 0;
        buzzer = 0;
        low_temp_led = 0;
        normal_temp_led = 0;
        high_temp_led = 0;
        temp_out = 0;
    end

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            buzzer          <= 0;
            low_temp_led    <= 0;
            normal_temp_led <= 0;
            high_temp_led   <= 0;
            temp_out        <= 0;
            print_count     <= 0;
        end 
        else begin
            temp_out <= temp;

            // Default LED states
            low_temp_led    <= 0;
            normal_temp_led <= 0;
            high_temp_led   <= 0;

            // Determine LED and buzzer states based on temperature
            if (temp < LOW_THRESHOLD) begin
                low_temp_led <= 1;
                normal_temp_led <= 0;
                high_temp_led <= 0;
                buzzer <= 0;
            end 
            else if (temp <= HIGH_THRESHOLD) begin
                low_temp_led <= 0;
                normal_temp_led <= 1;
                high_temp_led <= 0;
                buzzer <= 0;
            end 
            else begin
                low_temp_led <= 0;
                normal_temp_led <= 0;
                high_temp_led <= 1;
                buzzer <= 1;
            end

            // Display all information (limit to 20 prints)
            if (print_count < 20) begin
                $display("Time %0t ns | Temp = %0d°C | LowLED=%b | NormalLED=%b | HighLED=%b | Buzzer=%b",
                         $time, temp, low_temp_led, normal_temp_led, high_temp_led, buzzer);
                
                if (temp < LOW_THRESHOLD)
                    $display("   --> LOW TEMPERATURE! Move to warm area.\n");
                else if (temp <= HIGH_THRESHOLD)
                    $display("   --> NORMAL TEMPERATURE.\n");
                else
                    $display("   --> HIGH TEMPERATURE! Check doctor, buzzer ON!\n");

                print_count = print_count + 1;
            end
        end
    end
endmodule
