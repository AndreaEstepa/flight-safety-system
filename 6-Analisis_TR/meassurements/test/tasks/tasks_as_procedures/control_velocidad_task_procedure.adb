with Ada.Real_Time;
use Ada.Real_Time;

with DevicesFss_V1;
use DevicesFss_V1;

with Collision_Manager;
with Display_Manager;
with Mode_Control;

package body Control_Velocidad_Task_Procedure_Package is
   procedure Control_Velocidad_Task_Procedure is
      Current_S : DevicesFss_V1.Speed_Samples_Type := 0;
      Current_M : DevicesFss_V1.PilotButton_Samples_Type;
      Base_Speed : DevicesFss_V1.Speed_Samples_type := 0;
      Calculated_S : DevicesFss_V1.Speed_Samples_type := 0;
      Current_Pw : DevicesFss_V1.Power_Samples_Type := 0;
   begin
      Display_Manager.Console_Protector.Log_Start ("Control_Velocidad");
      DevicesFss_V1.Read_Power (Current_Pw);
      Current_M := Mode_Control.Button_controller.Read_Mode;
      Base_Speed := DevicesFss_V1.Speed_Samples_type (float (Current_Pw) * 1.2);
      Collision_Manager.Flight_Command.Maneuver_To_Speed (Base_Speed, Calculated_S);
      -- 4c 4d
      if (Calculated_S >= 1000) then
         Calculated_S := 1000;
         DevicesFss_V1.Light_2 (On);
      elsif Calculated_S <= 300 then
         Calculated_S := 300;
         DevicesFss_V1.Light_2 (On);
      else
         DevicesFss_V1.Light_2 (Off);
      end if;
      if (Current_M = 0) then
         DevicesFss_V1.Set_Speed (Calculated_S);
      end if;
      Display_Manager.Console_Protector.Log_Finish ("Control_Velocidad");
   end Control_Velocidad_Task_Procedure;
end Control_Velocidad_Task_Procedure_Package;
