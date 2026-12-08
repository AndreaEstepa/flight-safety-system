--  RTA test for the Control_Velocidad_Task.
--
--  Runs the body of exactly one activation and prints how long it took.
--  The task itself is not started: it loops forever, so its body is
--  reproduced by RTA_Support.Run_Speed.

with Ada.Real_Time; use Ada.Real_Time;
with System;
with RTA_Support;

procedure RTA_Speed is
   pragma Priority (System.Priority'First);

   Start_Time : Time;
   End_Time : Time;
begin
   Start_Time := Clock;
   RTA_Support.Run_Speed;
   End_Time := Clock;

   RTA_Support.Report ("Control_Velocidad", End_Time - Start_Time);
end RTA_Speed;
