with Ada.Real_Time;
use Ada.Real_Time;

with DevicesFss_V1;
use DevicesFss_V1;

with Collision_Manager;
with Display_Manager;
with Mode_Control;

package body Collision_Procedure_Package is
   procedure Collision_Procedure is
      Current_D : DevicesFss_V1.Distance_Samples_Type;
      Current_S : DevicesFss_V1.Speed_Samples_Type := 0;
      Current_L : DevicesFss_V1.Light_Samples_Type;
      Current_M : DevicesFss_V1.PilotButton_Samples_Type;
      T_Col : Ada.Real_Time.Time_Span;
      Activation : Ada.Real_Time.Time;
      -- 5i 5g
      procedure Order_Drift is
      begin
         Collision_Manager.Emergency_Drift.Set_Drift;
         if Ada.Real_Time.Clock - Activation > Ada.Real_Time.Milliseconds (80) then
            Display_Manager.Console_Protector.Print_Alert ("Desvio fuera de plazo (80 ms)");
         end if;
      end Order_Drift;
   begin
      Activation := Ada.Real_Time.Clock;
      Display_Manager.Console_Protector.Log_Start ("Collision");
      DevicesFss_V1.Read_Distance (Current_D);
      DevicesFss_V1.Read_Light_Intensity (Current_L);
      Current_S := DevicesFss_V1.Read_Speed;
      Current_M := Mode_Control.Button_controller.Read_Mode;
      -- 5b
      if (Current_D <= 5000) then
         T_Col := Collision_Manager.Time_To_Collission (Current_S, Current_D);
         if ((Current_L < 500) or DevicesFss_V1.Read_PilotPresence /= 1) then
            -- 5e
            if (T_Col < Ada.Real_Time.Milliseconds (15000)) then
               if (T_Col < Ada.Real_Time.Milliseconds (10000)) then
                  DevicesFss_V1.Alarm (4);
                  if (Current_M = 0) then
                     Order_Drift;
                  end if;
               else
                  Alarm (4);
               end if;
            end if;
         else
            -- 5c
            if (T_Col < Ada.Real_Time.Milliseconds (10000)) then
               Alarm (4);
            end if;
            if (T_Col < Ada.Real_Time.Milliseconds (5000)) then
               if (Current_M = 0) then
                  Order_Drift;
               end if;
            end if;
         end if;
      end if;
      Display_Manager.Console_Protector.Log_Finish ("Collision");
   end Collision_Procedure;
end Collision_Procedure_Package;
