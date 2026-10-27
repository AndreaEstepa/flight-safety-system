package body display_manager is

  protected body Console_Protector is
        procedure Log_Start (Name : String) is
        begin
            Start_Activity (Name);
        end Log_Start;
        procedure Log_Finish (Name : String) is
        begin
            Finish_Activity (Name);
        end Log_Finish;
        procedure Print_Alert (Message : String) is
        begin
            Display_Message (Message);
        end Print_Alert;
        procedure Update_Display (Pitch_N : Pitch_Samples_Type;
                                  Roll_N  : Roll_Samples_Type;
                                  Alt_N   : Altitude_Samples_Type;
                                  Speed_N : Speed_Samples_Type;
                                  Pow_N   : Power_Samples_Type;
                                  Joy_N   : Joystick_Samples_Type) is
        begin
            Display_Pitch (Pitch_N);
            Display_Roll (Roll_N);
            Display_Altitude (Alt_N);
            Display_Speed (Speed_N);
            Display_Pilot_Power (Pow_N);
            Display_Joystick (Joy_N);
        end Update_Display;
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
