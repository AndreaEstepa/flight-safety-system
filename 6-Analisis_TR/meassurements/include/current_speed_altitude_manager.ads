with Kernel.Serial_Output; use Kernel.Serial_Output;
with Ada.Real_Time; use Ada.Real_Time;
with System; use System;
with Tools; use Tools;
with devicesFSS_V1; use devicesFSS_V1;

package current_speed_altitude_manager is
   task Altitude is
      pragma Priority (9);
   end altitude;
end current_speed_altitude_manager;
