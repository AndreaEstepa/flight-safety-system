--  RTA test for the Collision task.
--
--  Runs the body of exactly one activation and prints how long it took.
--  The task itself is not started: it loops forever, so its body is
--  reproduced by RTA_Support.Run_Collision, which also forces the worst-case
--  obstacle so that the alarm and the emergency drift are exercised.

with Ada.Real_Time; use Ada.Real_Time;
with System;
with RTA_Support;

procedure RTA_Collision_Manager is
   pragma Priority (System.Priority'First);

   Start_Time : Time;
   End_Time : Time;
begin
   Start_Time := Clock;
   RTA_Support.Run_Collision;
   End_Time := Clock;

   RTA_Support.Report ("Collision", End_Time - Start_Time);
end RTA_Collision_Manager;
