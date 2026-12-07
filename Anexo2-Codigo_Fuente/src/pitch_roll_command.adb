with display_manager; use display_manager;
with collision_manager; use collision_manager;
with mode_control; 

package body pitch_roll_command is
    task body Pitch_Roll is
      Current_J: Joystick_Samples_Type := (0,0);
      Target_Pitch: Pitch_Samples_Type := 0;
      Target_Roll: Roll_Samples_Type := 0;
      Aircraft_Pitch: Pitch_Samples_Type;
      Aircraft_Roll: Roll_Samples_Type;
      Emergency_Roll : Roll_Samples_Type;
      Emergency_Mode : Boolean := False;
      Current_A: Altitude_Samples_Type := 8000;
      Current_M : PilotButton_Samples_Type;
      Siguiente_instance : Time;
      Intervalo : Time_Span := Milliseconds(200);
      Emergency_Interval : Time_Span := Milliseconds(3000);
    begin
      Siguiente_instance := Big_Bang + Intervalo;
         loop
            Console_Protector.Log_Start ("Pitch_Roll");
            Read_Joystick (Current_J);
            Current_A := Read_Altitude;
            Current_M := mode_control.Button_controller.Read_Mode;
            if ((Current_J(x) < -3) or (Current_J(x) > 3)) then
              Target_Pitch := Pitch_Samples_Type (Current_J(x));
            else
              Target_Pitch := 0;
            end if;
            if ((Current_J(y) < -3) or (Current_J(y) > 3)) then
               Target_Roll := Roll_Samples_Type (Current_J(y));
            else
              Target_Roll := 0;
            end if;
            if(Target_Pitch > 30) then
              Target_Pitch := Pitch_Samples_Type (30);
            elsif (Target_Pitch < -30) then
              Target_Pitch := Pitch_Samples_Type (-30);
            end if;
            if(Target_Roll > 45) then
              Target_Roll := Roll_Samples_Type (45);
            elsif (Target_Roll < -45) then
              Target_Roll := Roll_Samples_Type (-45);
            end if;
            if (Current_A <= 2000) then
              if (Target_Pitch < 0) then
                Target_Pitch := Pitch_Samples_Type (0);
              end if;
              Target_Roll := Roll_Samples_Type (0);
            end if;
            if (Current_A >= 10000) then
              if (Target_Pitch > 0) then
                Target_Pitch := Pitch_Samples_Type (0);
              end if;
              Target_Roll := Roll_Samples_Type (0);
            end if;
            Emergency_Drift.Get_Drift (Emergency_Mode, Emergency_Roll);
            if Emergency_Mode then
              Target_Roll := Emergency_Roll;
            end if;
            Flight_Command.Register_Maneuver(Target_Pitch, Target_Roll);
            if(Emergency_Mode = True) then
               Target_Roll := Emergency_Roll;
             end if;
             
            if(Current_M = 0) then
               Set_Aircraft_Pitch (Target_Pitch);
               Set_Aircraft_Roll (Target_Roll);
            end if;
            
            Aircraft_Pitch := Read_Pitch;
            Aircraft_Roll := Read_Roll;
            if(Aircraft_Roll > 35) then
              Console_Protector.Print_Alert("Alabeo en zona critica");
            elsif (Aircraft_Roll < -35) then
              Console_Protector.Print_Alert("Alabeo en zona critica");
            end if;
            Console_Protector.Log_Finish ("Pitch_Roll");
            delay until (Siguiente_instance);
            Siguiente_instance := Siguiente_instance + Intervalo;
         end loop;
    end Pitch_Roll;
end pitch_roll_command;
