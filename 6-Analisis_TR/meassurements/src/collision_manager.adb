with display_manager; use display_manager;
with mode_control;

package body collision_manager is
   function Time_To_Collission (Current_S : Speed_Samples_Type; Current_D : Distance_Samples_Type) return Time_Span is
   begin
      -- Distancia en m y velocidad en km/h: t (s) = D / (S / 3.6)
      if Current_S = 0 then
         return Time_Span_Last;
      end if;
      return Ada.Real_Time.To_Time_Span
         (Duration (Float (Current_D) * 3.6 / Float (Current_S)));
   end Time_To_Collission;

   protected body Flight_Command is
      procedure Register_Maneuver (Actual_Pitch : in Pitch_Samples_Type; Actual_Roll : in Roll_Samples_Type) is
         Addition_Speed : Speed_Samples_Type := 0;
      begin
         if ((abs (Last_Pitch) < abs (Actual_Pitch)) and then (abs (Last_Roll) < abs (Actual_Roll))) then
            Addition_Speed := 200;
            -- 4e
         elsif (abs (Last_Pitch) < abs (Actual_Pitch)) then
            Addition_Speed := 150;
            -- 4f
         elsif (abs (Last_Roll) < abs (Actual_Roll)) then
            Addition_Speed := 100;
         else
            Addition_Speed := 0;
         end if;
         if (Addition_Speed > Increased_Speed) then
            Increased_Speed := Addition_Speed;
         end if;
         Last_Pitch := Actual_Pitch;
         Last_Roll := Actual_Roll;
      end Register_Maneuver;

      procedure Maneuver_To_Speed (Initial_Speed : in Speed_Samples_Type; Final_Speed : out Speed_Samples_Type) is
      begin
         if ((Initial_Speed + Increased_Speed) <= 1000) then
            Final_Speed := Initial_Speed + Increased_Speed;
         else
            Final_Speed := 1000;
         end if;
         Increased_Speed := 0;
      end Maneuver_To_Speed;
   end Flight_Command;

   protected body Emergency_Drift is
      procedure Set_Drift is
      begin
         Saved_Roll := 45;
         Is_Emergency_Active := True;
         End_Maneuver_Time := Ada.Real_Time.Clock + Ada.Real_Time.Milliseconds (3000);
      end Set_Drift;
      procedure Get_Drift (Evasion_Mode : out Boolean; Final_Roll : out Roll_Samples_Type) is
      begin
         if (Is_Emergency_Active = True) then
            if (Ada.Real_Time.Clock < End_Maneuver_Time) then
               Evasion_Mode := True;
               Final_Roll := Saved_Roll;
            else
               Evasion_Mode := False;
               Is_Emergency_Active := False;
               Final_Roll := 0;
            end if;
         else
            Evasion_Mode := False;
         end if;
      end Get_Drift;
   end Emergency_Drift;

   task body Collision is
      Current_D : Distance_Samples_Type;
      Current_S : Speed_Samples_Type := 0;
      Current_L : Light_Samples_Type;
      Current_M : PilotButton_Samples_Type;
      T_Col : Time_Span;
      Activation : Time;
      Siguiente_instance : Time;
      Intervalo : Time_Span := Milliseconds (250);
      -- 5i 5g
      procedure Order_Drift is
      begin
         Emergency_Drift.Set_Drift;
         if Clock - Activation > Milliseconds (80) then
            Console_Protector.Print_Alert ("Desvio fuera de plazo (80 ms)");
         end if;
      end Order_Drift;
   begin
      Siguiente_instance := Big_Bang + Intervalo;
      loop
         Activation := Clock;
         Console_Protector.Log_Start ("Collision");
         Read_Distance (Current_D);
         Read_Light_Intensity (Current_L);
         Current_S := Read_Speed;
         Current_M := mode_control.Button_controller.Read_Mode;
         -- 5b
         if (Current_D <= 5000) then
            T_Col := Time_To_Collission (Current_S, Current_D);
            if ((Current_L < 500) or Read_PilotPresence /= 1) then
               -- 5e
               if (T_Col < Ada.Real_Time.Milliseconds (15000)) then
                  if (T_Col < Ada.Real_Time.Milliseconds (10000)) then
                     Alarm (4);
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
         Console_Protector.Log_Finish ("Collision");
         delay until (Siguiente_instance);
         Siguiente_instance := Siguiente_instance + Intervalo;
      end loop;
   end Collision;
end collision_manager;
