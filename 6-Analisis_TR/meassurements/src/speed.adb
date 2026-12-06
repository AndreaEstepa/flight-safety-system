with display_manager; use display_manager;
with collision_manager; use collision_manager;
with mode_control;

package body speed is
   procedure Step is
      Current_S : Speed_Samples_Type := 0;
      Current_M : PilotButton_Samples_Type;
      Base_Speed : Speed_Samples_type := 0;
      Calculated_S : Speed_Samples_type := 0;
      Current_Pw : Power_Samples_Type := 0;
   begin
      Console_Protector.Log_Start ("Control_Velocidad");
      Read_Power (Current_Pw);
      Current_M := mode_control.Button_controller.Read_Mode;
      Base_Speed := Speed_Samples_type (float (Current_Pw) * 1.2);
      Flight_Command.Maneuver_To_Speed (Base_Speed, Calculated_S);
      -- 4c 4d
      if (Calculated_S >= 1000) then
         Calculated_S := 1000;
         Light_2 (On);
      elsif Calculated_S <= 300 then
         Calculated_S := 300;
         Light_2 (On);
      else
         Light_2 (Off);
      end if;
      if (Current_M = 0) then
         Set_Speed (Calculated_S);
      end if;
      Console_Protector.Log_Finish ("Control_Velocidad");
   end Step;
end speed;
