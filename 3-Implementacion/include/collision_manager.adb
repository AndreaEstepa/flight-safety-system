package collision_manager is
    function Time_To_Collission (Current_S : Speed_Samples_Type; Current_D : Distance_Samples_Type) return Time.Time_Span;

    protected Flight_Command is
      procedure Register_Maneuver (Actual_Pitch : in Pitch_Samples_Type; Actual_Roll : in Roll_Samples_Type);
      procedure Maneuver_To_Speed (Initial_Speed : in Speed_Samples_Type; Final_Speed : out Speed_Samples_Type);
    private
        Last_Roll : Roll_Samples_Type := 0;
        Last_Pitch : Pitch_Samples_Type := 0;
        Increased_Speed : Speed_Samples_Type := 0;
    end Flight_Command;

    protected Emergency_Drift is
      procedure Set_Drift;
      procedure Get_Drift (Evasion_Mode : out Boolean; Final_Roll : out Roll_Samples_Type);
    private
      Saved_Roll : Roll_Samples_Type := 0;
      Is_Emergency_Active : Boolean := False;
      End_Maneuver_Time : Time := Time_First;
    end Emergency_Drift;

    procedure Maneuver_To_Speed (Initial_Speed : in Speed_Samples_Type; Final_Speed : out Speed_Samples_Type) is
      begin
        if ((Initial_Speed + Increased_Speed) <= 1000) then
          Final_Speed := Initial_Speed + Increased_Speed;
        else
          Final_Speed := 1000;
        end if;
        Increased_Speed := 0;
    end Maneuver_To_Speed;
  end Flight_Command;

  task collision is
    procedure order_drift;
  end collision;
end collision_manager;
