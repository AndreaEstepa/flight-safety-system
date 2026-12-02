with Ada.Real_Time;
with System;
with Kernel.Serial_Output;

with Button_Interrupt;

procedure Interrupt_RTA is
    pragma Priority(System.Priority'First);
    Init_Time: Duration;
    End_Time: Duration;
    Difference: Duration;
    Task_Duration: Float;
begin
    Init_Time := Ada.Real_Time.Clock;

    Button_Interrupt.Interrupt;

    End_Time := Ada.Real_Time.Clock;
    Difference := End_Time - Init_Time;

    Task_Duration := Float (Difference);

    Kernel.Serial_Output.Put (Task_Duration);
end Interrupt_RTA;
