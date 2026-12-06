with DevicesFss_V1;
use DevicesFss_V1;

with Display_Manager;

package body Altitude_Procedure_Package is
   procedure Altitude_Procedure is
      Current_A : DevicesFss_V1.Altitude_Samples_Type := 8000;
   begin
      Display_Manager.Console_Protector.Log_Start ("Altitude");
      Current_A := DevicesFss_V1.Read_Altitude;
      if ((Current_A > 9500) or (Current_A < 2500)) then
         Light_1 (On);
      else
         Light_1 (Off);
      end if;
      Display_Manager.Console_Protector.Log_Finish ("Altitude");
   end Altitude_Procedure;
end Altitude_Procedure_Package;
