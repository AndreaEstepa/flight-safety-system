with display_manager; use display_manager;
with collision_manager; use collision_manager;

package body speed is
   task body Control_Velocidad_Task is
      Current_S: Speed_Samples_Type := 0;
      Base_Speed: Speed_Samples_type := 0;
      Calculated_S: Speed_Samples_type := 0;
      Current_Pw: Power_Samples_Type := 0;
      Siguiente_instance : Time;
      Intervalo : Time_Span := Milliseconds(300);
      begin
        Siguiente_instance := Big_Bang + Intervalo;
        loop
          Console_Protector.Log_Start ("Control_Velocidad");
          Read_Power (Current_Pw);
          Base_Speed := Speed_Samples_type (float (Current_Pw) * 1.2);
          Flight_Command.Maneuver_To_Speed(Base_Speed, Calculated_S);
          -- 4c 4d
          if (Calculated_S >= 1000) then
               Calculated_S := 1000;
               Light_2 (On);
          elsif Calculated_S <= 300 then
               Calculated_S := 300;
               Light_2 (On);
          else
               Light_2 (Off);
          end if;
          Set_Speed (Calculated_S);
          Console_Protector.Log_Finish ("Control_Velocidad");
          delay until (Siguiente_instance);
          Siguiente_instance := Siguiente_instance + Intervalo;
        end loop;
    end Control_Velocidad_Task;
end speed;
