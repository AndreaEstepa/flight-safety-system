--  Support for the per-task execution-time tests.
--
--  The real application tasks loop forever, so a test cannot simply start
--  one of them and wait for it to finish.  The objects and the bodies of one
--  activation of each task are therefore reproduced here, without the
--  surrounding loop.  The protected objects are library-level because the
--  Ravenscar profile forbids local protected objects.
--
--  The tests call one of the Run_* procedures between two Clock reads.  The
--  code of the Run_* procedures is a direct copy of the corresponding task
--  body in src/, including its calls to the device package.  Consequently,
--  the simulated device access costs (Tools.Execution_Time) are part of the
--  measured time, exactly as they are in the real tasks.

with Ada.Real_Time; use Ada.Real_Time;
with System;
with DevicesFSS_V1; use DevicesFSS_V1;

package RTA_Support is

   ---------------------------------------------------------------------
   --  Console serialization (same object as display_manager)
   ---------------------------------------------------------------------
   protected Console_Protector is
      pragma Priority (10);

      procedure Log_Start (Name : String);
      procedure Log_Finish (Name : String);
      procedure Print_Alert (Message : String);
      procedure Update_Display (Pitch_N : Pitch_Samples_Type;
                                Roll_N : Roll_Samples_Type;
                                Alt_N : Altitude_Samples_Type;
                                Speed_N : Speed_Samples_Type;
                                Pow_N : Power_Samples_Type;
                                Joy_N : Joystick_Samples_Type);
   end Console_Protector;

   ---------------------------------------------------------------------
   --  Shared objects of collision_manager
   ---------------------------------------------------------------------
   protected Flight_Command is
      procedure Register_Maneuver (Actual_Pitch : in Pitch_Samples_Type;
                                   Actual_Roll : in Roll_Samples_Type);
      procedure Maneuver_To_Speed (Initial_Speed : in Speed_Samples_Type;
                                   Final_Speed : out Speed_Samples_Type);
   private
      Last_Roll : Roll_Samples_Type := 0;
      Last_Pitch : Pitch_Samples_Type := 0;
      Increased_Speed : Speed_Samples_Type := 0;
   end Flight_Command;

   protected Emergency_Drift is
      procedure Set_Drift;
      procedure Get_Drift (Evasion_Mode : out Boolean;
                           Final_Roll : out Roll_Samples_Type);
   private
      Saved_Roll : Roll_Samples_Type := 0;
      Is_Emergency_Active : Boolean := False;
      End_Maneuver_Time : Time := Time_First;
   end Emergency_Drift;

   ---------------------------------------------------------------------
   --  Mode button (same object as mode_control)
   ---------------------------------------------------------------------
   protected Button_Controller is
      pragma Priority (10);

      procedure Interruption;
      entry Waiting_Event;
      procedure Set_Mode (New_Mode : in PilotButton_Samples_Type);
      function Read_Mode return PilotButton_Samples_Type;
   private
      Pending_Call : Boolean := False;
      Operation_Mode : PilotButton_Samples_Type := 0;
   end Button_Controller;

   ---------------------------------------------------------------------
   --  One complete activation of each application task
   ---------------------------------------------------------------------
   procedure Run_Collision;
   procedure Run_Display;
   procedure Run_Altitude;
   procedure Run_Mode;
   procedure Run_Pitch_Roll;
   procedure Run_Speed;

   --  Arm the emergency drift used by the Pitch_Roll worst-case path.
   procedure Arm_Emergency_Drift;

   --  Print one measured execution time.
   procedure Report (Name : String; Value : Time_Span);

end RTA_Support;
