with Ada.Real_Time;
use type Ada.Real_Time.Time;

with Kernel.Serial_Output;
with System;
with System.Task_Primitives.Operations;
pragma Elaborate_All (System.Task_Primitives.Operations);

with Altitude_Procedure;
with Collision_Procedure;
with Control_Velocidad_Task_Procedure;
with Display_Task_Procedure;
with Interrupt_Procedure;
with Mode_Procedure;
with Pitch_Roll_Procedure;

procedure Meassure_Rtas is
   pragma Priority (System.Priority'First);
   Init_Time : Ada.Real_Time.Time;
   End_Time : Ada.Real_Time.Time;
   Time_Difference : Ada.Real_Time.Time_Span;
   Task_Duration : Standard.Duration;
   Task_Time : Float;
begin
   Init_Time := Ada.Real_Time.Clock;
   Altitude_Procedure;
   End_Time := Ada.Real_Time.Clock;
   Time_Difference := End_Time - Init_Time;
   Task_Duration := Ada.Real_Time.To_Duration (Time_Difference);
   Task_Time := Float (Task_Duration);
   Kernel.Serial_Output.Put (Task_Time);

   Init_Time := Ada.Real_Time.Clock;
   Collision_Procedure;
   End_Time := Ada.Real_Time.Clock;
   Time_Difference := End_Time - Init_Time;
   Task_Duration := Ada.Real_Time.To_Duration (Time_Difference);
   Task_Time := Float (Task_Duration);
   Kernel.Serial_Output.Put (Task_Time);

   Init_Time := Ada.Real_Time.Clock;
   Control_Velocidad_Task_Procedure;
   End_Time := Ada.Real_Time.Clock;
   Time_Difference := End_Time - Init_Time;
   Task_Duration := Ada.Real_Time.To_Duration (Time_Difference);
   Task_Time := Float (Task_Duration);
   Kernel.Serial_Output.Put (Task_Time);

   Init_Time := Ada.Real_Time.Clock;
   Display_Task_Procedure;
   End_Time := Ada.Real_Time.Clock;
   Time_Difference := End_Time - Init_Time;
   Task_Duration := Ada.Real_Time.To_Duration (Time_Difference);
   Task_Time := Float (Task_Duration);
   Kernel.Serial_Output.Put (Task_Time);

   Init_Time := Ada.Real_Time.Clock;
   Interrupt_Procedure;
   End_Time := Ada.Real_Time.Clock;
   Time_Difference := End_Time - Init_Time;
   Task_Duration := Ada.Real_Time.To_Duration (Time_Difference);
   Task_Time := Float (Task_Duration);
   Kernel.Serial_Output.Put (Task_Time);

   Init_Time := Ada.Real_Time.Clock;
   Mode_Procedure;
   End_Time := Ada.Real_Time.Clock;
   Time_Difference := End_Time - Init_Time;
   Task_Duration := Ada.Real_Time.To_Duration (Time_Difference);
   Task_Time := Float (Task_Duration);
   Kernel.Serial_Output.Put (Task_Time);

   Init_Time := Ada.Real_Time.Clock;
   Pitch_Roll_Procedure;
   End_Time := Ada.Real_Time.Clock;
   Time_Difference := End_Time - Init_Time;
   Task_Duration := Ada.Real_Time.To_Duration (Time_Difference);
   Task_Time := Float (Task_Duration);
   Kernel.Serial_Output.Put (Task_Time);
end Meassure_Rtas;
