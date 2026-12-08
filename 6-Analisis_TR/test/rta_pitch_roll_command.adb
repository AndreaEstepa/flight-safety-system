--  RTA test for the Pitch_Roll task.
--
--  Runs the body of exactly one activation and prints how long it took.
--  The task itself is not started: it loops forever, so its body is
--  reproduced by RTA_Support.Run_Pitch_Roll.  The emergency drift is armed
--  first so that the worst-case branch (emergency roll and critical-roll
--  alert) is also measured.

with Ada.Real_Time; use Ada.Real_Time;
with System;
with RTA_Support;

procedure RTA_Pitch_Roll_Command is
   pragma Priority (System.Priority'First);

   Start_Time : Time;
   End_Time : Time;
begin
   RTA_Support.Arm_Emergency_Drift;

   Start_Time := Clock;
   RTA_Support.Run_Pitch_Roll;
   End_Time := Clock;

   RTA_Support.Report ("Pitch_Roll", End_Time - Start_Time);
end RTA_Pitch_Roll_Command;
