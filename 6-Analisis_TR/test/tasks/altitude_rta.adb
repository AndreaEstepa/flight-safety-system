with Ada.Real_Time;
with Kernel.Serial_Output;
with Standard;
with System;

with Current_Speed_Altitude_Manager;

procedure Altitude_RTA is
    pragma Priority(System.Priority'First);
    Init_Time: Standard.Duration;
    End_Time: Standard.Duration;
    Difference: Standard.Duration;
    Task_Duration: Float;
begin
    Init_Time := Ada.Real_Time.Clock;

    Current_Speed_Altitude_Manager.Altitude;

    End_Time := Ada.Real_Time.Clock;
    Difference := End_Time - Init_Time;

    Task_Duration := Float (Difference);

    Kernel.Serial_Output.Put (Task_Duration);
end Altitude_RTA;
