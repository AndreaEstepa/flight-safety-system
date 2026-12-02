with Kernel.Serial_Output;

with Current_Speed_Altitude_Manager;

procedure Altitude_RTA is
    pragma Priority(System.Priority'First);
    Init_Time: Duration;
    End_Time: Duration;
    Difference: Duration;
    Task_Duration: Float;
begin
    Init_Time := Clock;

    Current_Speed_Altitude_Manager.Altitude;

    End_Time := Clock;
    Difference := End_Time - Init_Time;

    Task_Duration := Float (Difference);

    Kernel.Serial_Output.Put (Task_Duration);
end Altitude_RTA;
