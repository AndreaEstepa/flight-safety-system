with Ada.Real_Time;
with System;
with Kernel.Serial_Output;

with Mode_Control;

procedure Mode_RTA is
    pragma Priority(System.Priority'First);
    Init_Time: Duration;
    End_Time: Duration;
    Difference: Duration;
    Task_Duration: Float;
begin
    Init_Time := Ada.Real_Time.Clock;

    Mode_Control.Mode;

    End_Time := Ada.Real_Time.Clock;
    Difference := End_Time - Init_Time;

    Task_Duration := Float (Difference);

    Kernel.Serial_Output.Put (Task_Duration);
end Mode_RTA;
