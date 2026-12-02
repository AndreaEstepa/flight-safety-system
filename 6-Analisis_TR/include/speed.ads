with Kernel.Serial_Output; use Kernel.Serial_Output;
with Ada.Real_Time; use Ada.Real_Time;
with System; use System;
with Tools; use Tools;
with devicesFSS_V1; use devicesFSS_V1;

package speed is
   task Control_Velocidad_Task is
      pragma Priority (5);
    end Control_Velocidad_Task;
end speed;
