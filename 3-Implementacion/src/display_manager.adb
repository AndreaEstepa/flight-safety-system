package body display_manager is
    protected Console_Protector is
        pragma Priority (10);
        procedure Log_Start (Name : String);
        procedure Log_Finish (Name : String);
        procedure Print_Alert (Message : String);
        procedure Update_Display (Pitch_N : Pitch_Samples_Type;
                                  Roll_N  : Roll_Samples_Type;
                                  Alt_N   : Altitude_Samples_Type;
                                  Speed_N : Speed_Samples_Type;
                                  Pow_N   : Power_Samples_Type;
                                  Joy_N   : Joystick_Samples_Type);
    end Console_Protector;

   task body Display_Task is
      Current_A: Altitude_Samples_Type := 0;
      Current_Pw: Power_Samples_Type := 0;
      Current_J: Joystick_Samples_Type := (0,0);
      Current_S : Speed_Samples_Type := 0;
      Pitch_N   : Pitch_Samples_Type;
      Roll_N    : Roll_Samples_Type;
      Siguiente_instance : Time;
      Intervalo : Time_Span := Milliseconds(1000);
   begin
      Siguiente_instance := Big_Bang + Intervalo;
      loop
         Console_Protector.Log_Start ("Display_Monitor");
         Current_A := Read_Altitude;
         Read_Power (Current_Pw);
         Current_S := Read_Speed;
         Read_Joystick (Current_J);
         Pitch_N := Read_Pitch;
         Roll_N := Read_Roll;
         Console_Protector.Update_Display (Pitch_N, Roll_N, Current_A, Current_S, Current_Pw, Current_J);
         Console_Protector.Log_Finish ("Display_Monitor");
         delay until (Siguiente_instance);
         Siguiente_instance := Siguiente_instance + Intervalo;
      end loop;
   end Display_Task;
end display_manager;
