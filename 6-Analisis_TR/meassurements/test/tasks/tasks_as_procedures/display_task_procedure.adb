with DevicesFss_V1;

with Display_Manager;

package body Display_Task_Procedure_Package is
   procedure Display_Task_Procedure is
      Current_A : DevicesFss_V1.Altitude_Samples_Type := 0;
      Current_Pw : DevicesFss_V1.Power_Samples_Type := 0;
      Current_J : DevicesFss_V1.Joystick_Samples_Type := (0, 0);
      Current_S : DevicesFss_V1.Speed_Samples_Type := 0;
      Pitch_N : DevicesFss_V1.Pitch_Samples_Type;
      Roll_N : DevicesFss_V1.Roll_Samples_Type;
   begin
      Display_Manager.Console_Protector.Log_Start ("Display_Monitor");
      Current_A := DevicesFss_V1.Read_Altitude;
      DevicesFss_V1.Read_Power (Current_Pw);
      Current_S := DevicesFss_V1.Read_Speed;
      DevicesFss_V1.Read_Joystick (Current_J);
      Pitch_N := DevicesFss_V1.Read_Pitch;
      Roll_N := DevicesFss_V1.Read_Roll;
      Display_Manager.Console_Protector.Update_Display (Pitch_N, Roll_N, Current_A, Current_S, Current_Pw, Current_J);
      Display_Manager.Console_Protector.Log_Finish ("Display_Monitor");
   end Display_Task_Procedure;
end Display_Task_Procedure_Package;
