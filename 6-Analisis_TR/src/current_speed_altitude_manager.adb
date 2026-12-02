with display_manager; use display_manager;

package body current_speed_altitude_manager is
   task body Altitude is
      Current_A: Altitude_Samples_Type := 8000;
      Siguiente_instance : Time;
      Intervalo : Time_Span := Milliseconds(200);
    begin
      Siguiente_instance := Big_Bang + Intervalo;
        loop
          Console_Protector.Log_Start ("Altitude");
          Current_A := Read_Altitude;
          if((Current_A > 9500) or (Current_A < 2500)) then
            Light_1 (On);
          else
            Light_1 (Off);
          end if;
          Console_Protector.Log_Finish ("Altitude");
          delay until (Siguiente_instance);
          Siguiente_instance := Siguiente_instance + Intervalo;
        end loop;
   end Altitude;
end current_speed_altitude_manager;
