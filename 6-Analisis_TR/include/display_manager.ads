with Kernel.Serial_Output; use Kernel.Serial_Output;
with Ada.Real_Time; use Ada.Real_Time;
with System; use System;
with Tools; use Tools;
with devicesFSS_V1; use devicesFSS_V1;

package display_manager is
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

    task display_task is
      pragma Priority (4);
    end display_task;
end display_manager;
