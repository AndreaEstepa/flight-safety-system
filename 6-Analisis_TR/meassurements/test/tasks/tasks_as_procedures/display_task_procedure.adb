procedure Display_Task_Procedure is
   Current_A : Altitude_Samples_Type := 0;
   Current_Pw : Power_Samples_Type := 0;
   Current_J : Joystick_Samples_Type := (0, 0);
   Current_S : Speed_Samples_Type := 0;
   Pitch_N : Pitch_Samples_Type;
   Roll_N : Roll_Samples_Type;
begin
   Console_Protector.Log_Start ("Display_Monitor");
   Current_A := Read_Altitude;
   Read_Power (Current_Pw);
   Current_S := Read_Speed;
   Read_Joystick (Current_J);
   Pitch_N := Read_Pitch;
   Roll_N := Read_Roll;
   Console_Protector.Update_Display (Pitch_N, Roll_N, Current_A, Current_S, Current_Pw, Current_J);
   Console_Protector.Log_Finish ("Display_Monitor");
end Display_Task_procedure;
