with Kernel.Serial_Output;

with Pitch_Roll_Command;

procedure Pitch_Roll_RTA is
    pragma Priority(System.Priority'First);
    Init_Time: Duration;
    End_Time: Duration;
    Difference: Duration;
    Task_Duration: Float;
begin
    Init_Time := Clock;

    Pitch_Roll_Command.Pitch_Roll;

    End_Time := Clock;
    Difference := End_Time - Init_Time;

    Task_Duration := Float (Difference);

    Kernel.Serial_Output.Put (Task_Duration);
end Pitch_Roll_RTA;
