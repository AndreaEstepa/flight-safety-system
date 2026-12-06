with Ada.Real_Time;
use type Ada.Real_Time.Time;

with Ada.Text_IO;
with System;

with Altitude_Procedure_Package;
with Collision_Procedure_Package;
with Control_Velocidad_Task_Procedure_Package;
with Display_Task_Procedure_Package;
with Interrupt_Procedure_Package;
with Mode_Procedure_Package;
with Pitch_Roll_Procedure_Package;

procedure Meassure_Rtas is
   pragma Priority (System.Priority'First);
   Init_Time : Ada.Real_Time.Time;
   End_Time : Ada.Real_Time.Time;
   Time_Difference : Ada.Real_Time.Time_Span;
   Task_Duration : Standard.Duration;
   Task_Time : Float;
begin
   Init_Time := Ada.Real_Time.Clock;
   Altitude_Procedure_Package.Altitude_Procedure;
   End_Time := Ada.Real_Time.Clock;
   Time_Difference := End_Time - Init_Time;
   Task_Duration := Ada.Real_Time.To_Duration (Time_Difference);
   Task_Time := Float (Task_Duration);
   Ada.Text_IO.Put ("[RTA] Altitude: ")
   Ada.Text_IO.Put_Line (Float'Image (Task_Time));

   Init_Time := Ada.Real_Time.Clock;
   Collision_Procedure_Package.Collision_Procedure;
   End_Time := Ada.Real_Time.Clock;
   Time_Difference := End_Time - Init_Time;
   Task_Duration := Ada.Real_Time.To_Duration (Time_Difference);
   Task_Time := Float (Task_Duration);
   Ada.Text_IO.Put ("[RTA] Collision: ")
   Ada.Text_IO.Put_Line (Float'Image (Task_Time));

   Init_Time := Ada.Real_Time.Clock;
   Control_Velocidad_Task_Procedure_Package.Control_Velocidad_Task_Procedure;
   End_Time := Ada.Real_Time.Clock;
   Time_Difference := End_Time - Init_Time;
   Task_Duration := Ada.Real_Time.To_Duration (Time_Difference);
   Task_Time := Float (Task_Duration);
   Ada.Text_IO.Put ("[RTA] Control_Velocidad_Task: ")
   Ada.Text_IO.Put_Line (Float'Image (Task_Time));

   Init_Time := Ada.Real_Time.Clock;
   Display_Task_Procedure_Package.Display_Task_Procedure;
   End_Time := Ada.Real_Time.Clock;
   Time_Difference := End_Time - Init_Time;
   Task_Duration := Ada.Real_Time.To_Duration (Time_Difference);
   Task_Time := Float (Task_Duration);
   Ada.Text_IO.Put ("[RTA] Display_Task: ")
   Ada.Text_IO.Put_Line (Float'Image (Task_Time));

   Init_Time := Ada.Real_Time.Clock;
   Interrupt_Procedure_Package.Interrupt_Procedure;
   End_Time := Ada.Real_Time.Clock;
   Time_Difference := End_Time - Init_Time;
   Task_Duration := Ada.Real_Time.To_Duration (Time_Difference);
   Task_Time := Float (Task_Duration);
   Ada.Text_IO.Put ("[RTA] Interrupt: ")
   Ada.Text_IO.Put_Line (Float'Image (Task_Time));

   Init_Time := Ada.Real_Time.Clock;
   Mode_Procedure_Package.Mode_Procedure;
   End_Time := Ada.Real_Time.Clock;
   Time_Difference := End_Time - Init_Time;
   Task_Duration := Ada.Real_Time.To_Duration (Time_Difference);
   Task_Time := Float (Task_Duration);
   Ada.Text_IO.Put ("[RTA] Mode: ")
   Ada.Text_IO.Put_Line (Float'Image (Task_Time));

   Init_Time := Ada.Real_Time.Clock;
   Pitch_Roll_Procedure_Package.Pitch_Roll_Procedure;
   End_Time := Ada.Real_Time.Clock;
   Time_Difference := End_Time - Init_Time;
   Task_Duration := Ada.Real_Time.To_Duration (Time_Difference);
   Task_Time := Float (Task_Duration);
   Ada.Text_IO.Put ("[RTA] Pitch_Roll: ")
   Ada.Text_IO.Put_Line (Float'Image (Task_Time));
end Meassure_Rtas;
