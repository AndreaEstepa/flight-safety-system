with Ada.Real_Time;
with Kernel.Serial_Output;
with System.Task_Primitives.Operations;
with System;

with Pitch_Roll_Command;

pragma Elaborate_All (System.Task_Primitives.Operations);

procedure Pitch_Roll_RTA is
    pragma Priority (System.Priority'First);
    Init_Time: Ada.Real_Time.Time;
    End_Time: Ada.Real_Time.Time;
    Time_Difference: Ada.Real_Time.Time_Span;
    Task_Duration: Ada.Real_Time.Duration;
    Task_Time: Float;
begin
    Init_Time := Ada.Real_Time.Clock;

    Pitch_Roll_Command.Pitch_Roll;

    End_Time := Ada.Real_Time.Clock;
    Time_Difference := End_Time - Init_Time;

    Task_Duration := Ada.Real_Time.To_Duration (Time_Difference);
    Task_Time := Float (Task_Duration);

    Kernel.Serial_Output.Put (Task_Time);
end Pitch_Roll_RTA;
