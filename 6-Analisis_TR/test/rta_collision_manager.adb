with Ada.Real_Time; use Ada.Real_Time;

with Collision_Manager;
with Display_Manager; use Display_Manager;
with Mode_Control;

procedure Rta_Collision_Manager is
   Current_D : Distance_Samples_Type;
   Current_S : Speed_Samples_Type := 0;
   Current_L : Light_Samples_Type;
   Current_M : PilotButton_Samples_Type;
   T_Col : Time_Span;
   Activation : Time;
begin
   Activation := Clock;
   Console_Protector.Log_Start ("Collision");
   Read_Distance (Current_D);
   Read_Light_Intensity (Current_L);
   Current_S := Read_Speed;
   Current_M := Mode_Control.Button_controller.Read_Mode;
   if (Current_D <= 5000) then
      T_Col := Time_To_Collission (Current_S, Current_D);
      if ((Current_L < 500) or Read_PilotPresence /= 1) then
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
end Rta_Collision_Manager;
