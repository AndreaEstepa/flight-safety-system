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
