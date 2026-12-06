with DevicesFss_V1;
use DevicesFss_V1;

with Display_Manager;
with Mode_Control;

package body Mode_Procedure_Package is
   procedure Mode_Procedure is
      Current_M : DevicesFss_V1.PilotButton_Samples_Type;
   begin
      Mode_Control.Button_Controller.Esperar_Evento;
      Current_M := Mode_Control.Button_controller.Read_Mode;
      if (Current_M = 1) then
         Mode_Control.Button_controller.Set_Mode (0);
         Display_Manager.Console_Protector.Print_Alert ("Modo automatico activado");
      else
         Mode_Control.Button_controller.Set_Mode (1);
         Display_Manager.Console_Protector.Print_Alert ("Modo manual activado");
      end if;
   end Mode_Procedure;
end Mode_Procedure_Package;
