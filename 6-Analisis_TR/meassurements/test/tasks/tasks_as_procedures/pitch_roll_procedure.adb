with DevicesFss_V1;
use DevicesFss_V1;

with Collision_Manager;
with Display_Manager;
with Mode_Control;
with Pitch_Roll_Command;

package body Pitch_Roll_Procedure_Package is
   procedure Pitch_Roll_Procedure is
      Current_J : DevicesFss_V1.Joystick_Samples_Type := (0, 0);
      Target_Pitch : DevicesFss_V1.Pitch_Samples_Type := 0;
      Target_Roll : DevicesFss_V1.Roll_Samples_Type := 0;
      Aircraft_Pitch : DevicesFss_V1.Pitch_Samples_Type;
      Aircraft_Roll : DevicesFss_V1.Roll_Samples_Type;
      Emergency_Roll : DevicesFss_V1.Roll_Samples_Type;
      Emergency_Mode : Boolean := False;
      Current_A : DevicesFss_V1.Altitude_Samples_Type := 8000;
      Current_M : DevicesFss_V1.PilotButton_Samples_Type;
   begin
      Display_Manager.Console_Protector.Log_Start ("Pitch_Roll");
      DevicesFss_V1.Read_Joystick (Current_J);
      Current_A := DevicesFss_V1.Read_Altitude;
      Current_M := Mode_Control.Button_controller.Read_Mode;
      if ((Current_J (x) < -3) or (Current_J (x) > 3)) then
         Target_Pitch := DevicesFss_V1.Pitch_Samples_Type (Current_J (x));
      else
         Target_Pitch := 0;
      end if;
      if ((Current_J (y) < -3) or (Current_J (y) > 3)) then
         Target_Roll := DevicesFss_V1.Roll_Samples_Type (Current_J (y));
      else
         Target_Roll := 0;
      end if;
      if (Target_Pitch > 30) then
         Target_Pitch := DevicesFss_V1.Pitch_Samples_Type (30);
      elsif (Target_Pitch < -30) then
         Target_Pitch := DevicesFss_V1.Pitch_Samples_Type (-30);
      end if;
      if (Target_Roll > 45) then
         Target_Roll := DevicesFss_V1.Roll_Samples_Type (45);
      elsif (Target_Roll < -45) then
         Target_Roll := DevicesFss_V1.Roll_Samples_Type (-45);
      end if;
      if (Current_A <= 2000) then
         if (Target_Pitch < 0) then
            Target_Pitch := DevicesFss_V1.Pitch_Samples_Type (0);
         end if;
         Target_Roll := DevicesFss_V1.Roll_Samples_Type (0);
      end if;
      if (Current_A >= 10000) then
         if (Target_Pitch > 0) then
            Target_Pitch := DevicesFss_V1.Pitch_Samples_Type (0);
         end if;
         Target_Roll := DevicesFss_V1.Roll_Samples_Type (0);
      end if;
      Collision_Manager.Emergency_Drift.Get_Drift (Emergency_Mode, Emergency_Roll);
      if Emergency_Mode then
         Target_Roll := Emergency_Roll;
      end if;
      Collision_Manager.Flight_Command.Register_Maneuver (Target_Pitch, Target_Roll);
      if (Emergency_Mode = True) then
         Target_Roll := Emergency_Roll;
      end if;

      if (Current_M = 0) then
         DevicesFss_V1.Set_Aircraft_Pitch (Target_Pitch);
         DevicesFss_V1.Set_Aircraft_Roll (Target_Roll);
      end if;

      Aircraft_Pitch := DevicesFss_V1.Read_Pitch;
      Aircraft_Roll := DevicesFss_V1.Read_Roll;
      if (Aircraft_Roll > 35) then
         Display_Manager.Console_Protector.Print_Alert ("Alabeo en zona critica");
      elsif (Aircraft_Roll < -35) then
         Display_Manager.Console_Protector.Print_Alert ("Alabeo en zona critica");
      end if;
      Display_Manager.Console_Protector.Log_Finish ("Pitch_Roll");
   end Pitch_Roll_Procedure;
end Pitch_Roll_Procedure_Package;
