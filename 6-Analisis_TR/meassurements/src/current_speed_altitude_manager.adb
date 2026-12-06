with display_manager; use display_manager;

package body current_speed_altitude_manager is
   procedure Step is
      Current_A : Altitude_Samples_Type := 8000;
   begin
      Console_Protector.Log_Start ("Altitude");
      Current_A := Read_Altitude;
      if ((Current_A > 9500) or (Current_A < 2500)) then
         Light_1 (On);
      else
         Light_1 (Off);
      end if;
      Console_Protector.Log_Finish ("Altitude");
   end Step;
end current_speed_altitude_manager;
