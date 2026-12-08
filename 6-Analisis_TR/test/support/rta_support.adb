with Kernel.Serial_Output; use Kernel.Serial_Output;
with Tools; use Tools;

package body RTA_Support is

   ---------------------------------------------------------------------
   --  Console_Protector
   ---------------------------------------------------------------------
   protected body Console_Protector is
      procedure Log_Start (Name : String) is
      begin
         Start_Activity (Name);
      end Log_Start;

      procedure Log_Finish (Name : String) is
      begin
         Finish_Activity (Name);
      end Log_Finish;

      procedure Print_Alert (Message : String) is
      begin
         Display_Message (Message);
      end Print_Alert;

      procedure Update_Display (Pitch_N : Pitch_Samples_Type;
                                Roll_N : Roll_Samples_Type;
                                Alt_N : Altitude_Samples_Type;
                                Speed_N : Speed_Samples_Type;
                                Pow_N : Power_Samples_Type;
                                Joy_N : Joystick_Samples_Type) is
      begin
         Display_Pitch (Pitch_N);
         Display_Roll (Roll_N);
         Display_Altitude (Alt_N);
         Display_Speed (Speed_N);
         Display_Pilot_Power (Pow_N);
         Display_Joystick (Joy_N);
      end Update_Display;
   end Console_Protector;

   ---------------------------------------------------------------------
   --  Flight_Command
   ---------------------------------------------------------------------
   protected body Flight_Command is
      procedure Register_Maneuver (Actual_Pitch : in Pitch_Samples_Type;
                                   Actual_Roll : in Roll_Samples_Type) is
         Addition_Speed : Speed_Samples_Type := 0;
      begin
         if ((abs (Last_Pitch) < abs (Actual_Pitch))
             and then (abs (Last_Roll) < abs (Actual_Roll))) then
            Addition_Speed := 200;
         elsif (abs (Last_Pitch) < abs (Actual_Pitch)) then
            Addition_Speed := 150;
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

      procedure Maneuver_To_Speed (Initial_Speed : in Speed_Samples_Type;
                                   Final_Speed : out Speed_Samples_Type) is
      begin
         if ((Initial_Speed + Increased_Speed) <= 1000) then
            Final_Speed := Initial_Speed + Increased_Speed;
         else
            Final_Speed := 1000;
         end if;
         Increased_Speed := 0;
      end Maneuver_To_Speed;
   end Flight_Command;

   ---------------------------------------------------------------------
   --  Emergency_Drift
   ---------------------------------------------------------------------
   protected body Emergency_Drift is
      procedure Set_Drift is
      begin
         Saved_Roll := 45;
         Is_Emergency_Active := True;
         End_Maneuver_Time := Ada.Real_Time.Clock +
            Ada.Real_Time.Milliseconds (3000);
      end Set_Drift;

      procedure Get_Drift (Evasion_Mode : out Boolean;
                           Final_Roll : out Roll_Samples_Type) is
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
            Final_Roll := 0;
         end if;
      end Get_Drift;
   end Emergency_Drift;

   ---------------------------------------------------------------------
   --  Button_Controller
   ---------------------------------------------------------------------
   protected body Button_Controller is
      procedure Interruption is
      begin
         Pending_Call := True;
      end Interruption;

      entry Waiting_Event when Pending_Call is
      begin
         Pending_Call := False;
      end Waiting_Event;

      procedure Set_Mode (New_Mode : in PilotButton_Samples_Type) is
      begin
         Operation_Mode := New_Mode;
      end Set_Mode;

      function Read_Mode return PilotButton_Samples_Type is
      begin
         return Operation_Mode;
      end Read_Mode;
   end Button_Controller;

   ---------------------------------------------------------------------
   --  Collision task
   ---------------------------------------------------------------------
   function Time_To_Collision (Current_S : Speed_Samples_Type;
                               Current_D : Distance_Samples_Type)
      return Time_Span is
   begin
      if Current_S = 0 then
         return Time_Span_Last;
      end if;
      return Ada.Real_Time.To_Time_Span
         (Duration (Float (Current_D) * 3.6 / Float (Current_S)));
   end Time_To_Collision;

   procedure Run_Collision is
      Current_D : Distance_Samples_Type;
      Current_S : Speed_Samples_Type := 0;
      Current_L : Light_Samples_Type;
      Current_M : PilotButton_Samples_Type;
      T_Col : Time_Span;
      Activation : Time;

      procedure Order_Drift is
      begin
         Emergency_Drift.Set_Drift;
         if Clock - Activation > Milliseconds (80) then
            Console_Protector.Print_Alert ("Desvio fuera de plazo (80 ms)");
         end if;
      end Order_Drift;

   begin
      Activation := Clock;
      Console_Protector.Log_Start ("Collision");
      Read_Distance (Current_D);
      Read_Light_Intensity (Current_L);
      Current_S := Read_Speed;
      Current_M := Button_Controller.Read_Mode;

      --  Worst-case obstacle: D = 400 m at S = 1000 km/h gives T_Col = 1.44 s,
      --  so both the alarm and the emergency drift are executed.
      Current_D := Distance_Samples_Type (400);
      Current_S := Speed_Samples_Type (1000);
      Current_L := Light_Samples_Type (700);
      Current_M := 0;

      if (Current_D <= 5000) then
         T_Col := Time_To_Collision (Current_S, Current_D);
         if ((Current_L < 500) or Read_PilotPresence /= 1) then
            if (T_Col < Milliseconds (15000)) then
               if (T_Col < Milliseconds (10000)) then
                  Alarm (4);
                  if (Current_M = 0) then
                     Order_Drift;
                  end if;
               else
                  Alarm (4);
               end if;
            end if;
         else
            if (T_Col < Milliseconds (10000)) then
               Alarm (4);
            end if;
            if (T_Col < Milliseconds (5000)) then
               if (Current_M = 0) then
                  Order_Drift;
               end if;
            end if;
         end if;
      end if;
      Console_Protector.Log_Finish ("Collision");
   end Run_Collision;

   ---------------------------------------------------------------------
   --  Display task
   ---------------------------------------------------------------------
   procedure Run_Display is
      Current_A : Altitude_Samples_Type := 0;
      Current_Pw : Power_Samples_Type := 0;
      Current_J : Joystick_Samples_Type := (0, 0);
      Current_S : Speed_Samples_Type := 0;
      Pitch_N : Pitch_Samples_Type;
      Roll_N : Roll_Samples_Type;
   begin
      Console_Protector.Log_Start ("Display_Monitor");
      Current_A := Read_Altitude;
      Read_Power (Current_Pw);
      Current_S := Read_Speed;
      Read_Joystick (Current_J);
      Pitch_N := Read_Pitch;
      Roll_N := Read_Roll;
      Console_Protector.Update_Display
         (Pitch_N, Roll_N, Current_A, Current_S, Current_Pw, Current_J);
      Console_Protector.Log_Finish ("Display_Monitor");
   end Run_Display;

   ---------------------------------------------------------------------
   --  Altitude task
   ---------------------------------------------------------------------
   procedure Run_Altitude is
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
   end Run_Altitude;

   ---------------------------------------------------------------------
   --  Mode task
   ---------------------------------------------------------------------
   procedure Run_Mode is
      Current_M : PilotButton_Samples_Type;
   begin
      --  Simulate the external interrupt that triggers one activation.
      Button_Controller.Interruption;
      Button_Controller.Waiting_Event;
      Current_M := Button_Controller.Read_Mode;
      if (Current_M = 1) then
         Button_Controller.Set_Mode (0);
         Console_Protector.Print_Alert ("Modo automatico activado");
      else
         Button_Controller.Set_Mode (1);
         Console_Protector.Print_Alert ("Modo manual activado");
      end if;
   end Run_Mode;

   ---------------------------------------------------------------------
   --  Pitch_Roll task
   ---------------------------------------------------------------------
   procedure Run_Pitch_Roll is
      Current_J : Joystick_Samples_Type := (0, 0);
      Target_Pitch : Pitch_Samples_Type := 0;
      Target_Roll : Roll_Samples_Type := 0;
      Aircraft_Pitch : Pitch_Samples_Type;
      Aircraft_Roll : Roll_Samples_Type;
      Emergency_Roll : Roll_Samples_Type;
      Emergency_Mode : Boolean := False;
      Current_A : Altitude_Samples_Type := 8000;
      Current_M : PilotButton_Samples_Type;
   begin
      Console_Protector.Log_Start ("Pitch_Roll");
      Read_Joystick (Current_J);
      Current_A := Read_Altitude;
      Current_M := Button_Controller.Read_Mode;

      if ((Current_J (x) < -3) or (Current_J (x) > 3)) then
         Target_Pitch := Pitch_Samples_Type (Current_J (x));
      else
         Target_Pitch := 0;
      end if;
      if ((Current_J (y) < -3) or (Current_J (y) > 3)) then
         Target_Roll := Roll_Samples_Type (Current_J (y));
      else
         Target_Roll := 0;
      end if;
      if (Target_Pitch > 30) then
         Target_Pitch := Pitch_Samples_Type (30);
      elsif (Target_Pitch < -30) then
         Target_Pitch := Pitch_Samples_Type (-30);
      end if;
      if (Target_Roll > 45) then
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
      Flight_Command.Register_Maneuver (Target_Pitch, Target_Roll);
      if (Emergency_Mode = True) then
         Target_Roll := Emergency_Roll;
      end if;

      if (Current_M = 0) then
         Set_Aircraft_Pitch (Target_Pitch);
         Set_Aircraft_Roll (Target_Roll);
      end if;

      Aircraft_Pitch := Read_Pitch;
      Aircraft_Roll := Read_Roll;
      if (Aircraft_Roll > 35) then
         Console_Protector.Print_Alert ("Alabeo en zona critica");
      elsif (Aircraft_Roll < -35) then
         Console_Protector.Print_Alert ("Alabeo en zona critica");
      end if;
      Console_Protector.Log_Finish ("Pitch_Roll");
   end Run_Pitch_Roll;

   ---------------------------------------------------------------------
   --  Speed task
   ---------------------------------------------------------------------
   procedure Run_Speed is
      Current_S : Speed_Samples_Type := 0;
      Current_M : PilotButton_Samples_Type;
      Base_Speed : Speed_Samples_Type := 0;
      Calculated_S : Speed_Samples_Type := 0;
      Current_Pw : Power_Samples_Type := 0;
   begin
      Console_Protector.Log_Start ("Control_Velocidad");
      Read_Power (Current_Pw);
      Current_M := Button_Controller.Read_Mode;
      Base_Speed := Speed_Samples_Type (Float (Current_Pw) * 1.2);
      Flight_Command.Maneuver_To_Speed (Base_Speed, Calculated_S);
      if (Calculated_S >= 1000) then
         Calculated_S := 1000;
         Light_2 (On);
      elsif (Calculated_S <= 300) then
         Calculated_S := 300;
         Light_2 (On);
      else
         Light_2 (Off);
      end if;
      if (Current_M = 0) then
         Set_Speed (Calculated_S);
      end if;
      Console_Protector.Log_Finish ("Control_Velocidad");
   end Run_Speed;

   procedure Arm_Emergency_Drift is
   begin
      Emergency_Drift.Set_Drift;
   end Arm_Emergency_Drift;

   ---------------------------------------------------------------------
   --  Result output
   ---------------------------------------------------------------------
   procedure Report (Name : String; Value : Time_Span) is
   begin
      Print_Chrono;
      Put ("RTA ");
      Put (Name);
      Put (" execution time = ");
      Put (Duration'Image (To_Duration (Value)));
      Put (" s ");
      Put_Line ("");
   end Report;

end RTA_Support;
