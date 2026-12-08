--  RTA test for the Display_Monitor task.
--
--  Runs the body of exactly one activation and prints how long it took.
--  The task itself is not started: it loops forever, so its body is
--  reproduced by RTA_Support.Run_Display.

with Ada.Real_Time; use Ada.Real_Time;
with System;
with RTA_Support;

procedure RTA_Display_Manager is
   pragma Priority (System.Priority'First);

   Start_Time : Time;
   End_Time : Time;
begin
   Start_Time := Clock;
   RTA_Support.Run_Display;
   End_Time := Clock;

   RTA_Support.Report ("Display_Monitor", End_Time - Start_Time);
end RTA_Display_Manager;
