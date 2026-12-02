with Kernel.Serial_Output; use Kernel.Serial_Output;
with Ada.Real_Time; use Ada.Real_Time;
with System; use System;
with Tools; use Tools;
with devicesFSS_V1; use devicesFSS_V1;

package pitch_roll_command is
    task Pitch_Roll is
      pragma Priority(10);
    end Pitch_Roll;
end pitch_roll_command;
