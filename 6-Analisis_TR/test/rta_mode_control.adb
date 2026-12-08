--  RTA test for the Mode task.
--
--  Runs the body of exactly one activation and prints how long it took.
--  The task itself is not started: it waits forever for button events, so
--  its body (including one simulated event) is reproduced by
--  RTA_Support.Run_Mode.

with Ada.Real_Time; use Ada.Real_Time;
with System;
with RTA_Support;

procedure RTA_Mode_Control is
   pragma Priority (System.Priority'First);

   Start_Time : Time;
   End_Time : Time;
begin
   Start_Time := Clock;
   RTA_Support.Run_Mode;
   End_Time := Clock;

   RTA_Support.Report ("Mode", End_Time - Start_Time);
end RTA_Mode_Control;
