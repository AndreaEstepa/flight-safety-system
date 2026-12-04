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
