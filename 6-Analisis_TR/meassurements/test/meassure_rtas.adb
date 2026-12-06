with Ada.Real_Time;
use type Ada.Real_Time.Time;

with Kernel.Serial_Output;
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
   Kernel.Serial_Output.Put ("[RTA] Altitude: ");
   Kernel.Serial_Output.Put_Line (Float'Image (Task_Time));

   Init_Time := Ada.Real_Time.Clock;
   Collision_Procedure_Package.Collision_Procedure;
   End_Time := Ada.Real_Time.Clock;
   Time_Difference := End_Time - Init_Time;
   Task_Duration := Ada.Real_Time.To_Duration (Time_Difference);
   Task_Time := Float (Task_Duration);
   Kernel.Serial_Output.Put ("[RTA] Collision: ");
   Kernel.Serial_Output.Put_Line (Float'Image (Task_Time));

   Init_Time := Ada.Real_Time.Clock;
   Control_Velocidad_Task_Procedure_Package.Control_Velocidad_Task_Procedure;
   End_Time := Ada.Real_Time.Clock;
   Time_Difference := End_Time - Init_Time;
   Task_Duration := Ada.Real_Time.To_Duration (Time_Difference);
   Task_Time := Float (Task_Duration);
   Kernel.Serial_Output.Put ("[RTA] Control_Velocidad_Task: ");
   Kernel.Serial_Output.Put_Line (Float'Image (Task_Time));

   Init_Time := Ada.Real_Time.Clock;
   Display_Task_Procedure_Package.Display_Task_Procedure;
   End_Time := Ada.Real_Time.Clock;
   Time_Difference := End_Time - Init_Time;
   Task_Duration := Ada.Real_Time.To_Duration (Time_Difference);
   Task_Time := Float (Task_Duration);
   Kernel.Serial_Output.Put ("[RTA] Display_Task: ");
   Kernel.Serial_Output.Put_Line (Float'Image (Task_Time));

   Init_Time := Ada.Real_Time.Clock;
   Interrupt_Procedure_Package.Interrupt_Procedure;
   End_Time := Ada.Real_Time.Clock;
   Time_Difference := End_Time - Init_Time;
   Task_Duration := Ada.Real_Time.To_Duration (Time_Difference);
   Task_Time := Float (Task_Duration);
   Kernel.Serial_Output.Put ("[RTA] Interrupt: ");
   Kernel.Serial_Output.Put_Line (Float'Image (Task_Time));

   Init_Time := Ada.Real_Time.Clock;
   Mode_Procedure_Package.Mode_Procedure;
   End_Time := Ada.Real_Time.Clock;
   Time_Difference := End_Time - Init_Time;
   Task_Duration := Ada.Real_Time.To_Duration (Time_Difference);
   Task_Time := Float (Task_Duration);
   Kernel.Serial_Output.Put ("[RTA] Mode: ");
   Kernel.Serial_Output.Put_Line (Float'Image (Task_Time));

   Init_Time := Ada.Real_Time.Clock;
   Pitch_Roll_Procedure_Package.Pitch_Roll_Procedure;
   End_Time := Ada.Real_Time.Clock;
   Time_Difference := End_Time - Init_Time;
   Task_Duration := Ada.Real_Time.To_Duration (Time_Difference);
   Task_Time := Float (Task_Duration);
   Kernel.Serial_Output.Put ("[RTA] Pitch_Roll: ");
   Kernel.Serial_Output.Put_Line (Float'Image (Task_Time));
end Meassure_Rtas;
