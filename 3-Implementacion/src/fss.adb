-----------Nombres
--Daniel McNeilis Franqueza
--Andrea Estepa Robles
--Alberto Navarro Muñoz
--Víctor Romera Oliva

with Kernel.Serial_Output; use Kernel.Serial_Output;
with Ada.Real_Time; use Ada.Real_Time;
with System; use System;
with Tools; use Tools;
with devicesFSS_V1; use devicesFSS_V1;
package body fss is
    procedure Background is
    begin
      loop
        null;
      end loop;
    end Background;
    protected Maneuver_Data is
        procedure Register_Maneuver (Actual_Pitch : in Pitch_Samples_Type; Actual_Roll : in Roll_Samples_Type);
        procedure Maneuver_To_Speed (Initial_Speed : in Speed_Samples_Type; Final_Speed : out Speed_Samples_Type);
    private
        Last_Roll : Roll_Samples_Type := 0;
        Last_Pitch : Pitch_Samples_Type := 0;
        Increased_Speed : Speed_Samples_Type := 0;
    end Maneuver_Data;
    protected Console_Protector is
        pragma Priority (10); -- Prioridad alta para evitar inversión de prioridades
        procedure Log_Start (Name : String);
        procedure Log_Finish (Name : String);
        procedure Print_Alert (Message : String);
        procedure Update_Display (Pitch_N : Pitch_Samples_Type;
                                  Roll_N  : Roll_Samples_Type;
                                  Alt_N   : Altitude_Samples_Type;
                                  Speed_N : Speed_Samples_Type;
                                  Pow_N   : Power_Samples_Type;
                                  Joy_N   : Joystick_Samples_Type);
    end Console_Protector;
   task Control_Velocidad_Task is
      pragma Priority (5);
   end Control_Velocidad_Task;
   task Display_Task is
      pragma Priority (4);
   end Display_Task;
    task Pitch_Roll is
      pragma Priority(5);
    end Pitch_Roll;
    task Altitude is
      pragma Priority(5);
    end Altitude;
   task body Control_Velocidad_Task is
      Current_S: Speed_Samples_Type := 0;
      Base_Speed: Speed_Samples_type := 0;
      Calculated_S: Speed_Samples_type := 0;
      Current_Pw: Power_Samples_Type := 0;
      Siguiente_instance : Time;
      Intervalo : Time_Span := Milliseconds(300);
      begin
        Siguiente_instance := Big_Bang + Intervalo;
        loop
          Console_Protector.Log_Start ("Control_Velocidad");
          Read_Power (Current_Pw);
          Base_Speed := Speed_Samples_type (float (Current_Pw) * 1.2);
          Maneuver_Data.Maneuver_To_Speed(Base_Speed, Calculated_S); -- Llamada a la función del objeto protegido
          if (Calculated_S >= 1000) then
               Calculated_S := 1000;
               Light_2 (On);
          elsif Calculated_S <= 300 then
               Calculated_S := 300;
               Light_2 (On);
          else
               Light_2 (Off);
          end if;
          Set_Speed (Calculated_S);
          Console_Protector.Log_Finish ("Control_Velocidad");
          delay until (Siguiente_instance);
          Siguiente_instance := Siguiente_instance + Intervalo;
        end loop;
    end Control_Velocidad_Task;
   task body Display_Task is
      Current_A: Altitude_Samples_Type := 0;
      Current_Pw: Power_Samples_Type := 0;
      Current_J: Joystick_Samples_Type := (0,0);
      Current_S : Speed_Samples_Type := 0;
      Pitch_N   : Pitch_Samples_Type;
      Roll_N    : Roll_Samples_Type;
      Siguiente_instance : Time;
      Intervalo : Time_Span := Milliseconds(1000);
   begin
      Siguiente_instance := Big_Bang + Intervalo;
      loop
         Console_Protector.Log_Start ("Display_Monitor");
         Current_A := Read_Altitude;
         Read_Power (Current_Pw);
         Current_S := Read_Speed;
         Read_Joystick (Current_J);
         Pitch_N := Read_Pitch;
         Roll_N := Read_Roll;
         Console_Protector.Update_Display (Pitch_N, Roll_N, Current_A, Current_S, Current_Pw, Current_J);
         Console_Protector.Log_Finish ("Display_Monitor");
         delay until (Siguiente_instance);
         Siguiente_instance := Siguiente_instance + Intervalo;
      end loop;
   end Display_Task;
    task body Pitch_Roll is
      Current_J: Joystick_Samples_Type := (0,0);
      Target_Pitch: Pitch_Samples_Type := 0;
      Target_Roll: Roll_Samples_Type := 0;
      Aircraft_Pitch: Pitch_Samples_Type;
      Aircraft_Roll: Roll_Samples_Type;
      Current_A: Altitude_Samples_Type := 8000;
      Siguiente_instance : Time;
      Intervalo : Time_Span := Milliseconds(200);
    begin
      Siguiente_instance := Big_Bang + Intervalo;
         loop
            Console_Protector.Log_Start ("Pitch_Roll");
            Read_Joystick (Current_J);
            Current_A := Read_Altitude;
            if ((Current_J(x) < -3) or (Current_J(x) > 3)) then
              Target_Pitch := Pitch_Samples_Type (Current_J(x));
            else
              Target_Pitch := 0;
            end if;
            if ((Current_J(y) < -3) or (Current_J(y) > 3)) then
               Target_Roll := Roll_Samples_Type (Current_J(y));
            else
              Target_Roll := 0;
            end if;
            if(Target_Pitch > 30) then
              Target_Pitch := Pitch_Samples_Type (30);
            elsif (Target_Pitch < -30) then
              Target_Pitch := Pitch_Samples_Type (-30);
            end if;
            if(Target_Roll > 45) then
              Target_Roll := Roll_Samples_Type (45);
            elsif (Target_Roll < -45) then
              Target_Roll := Roll_Samples_Type (-45);
            end if;
            if (Current_A <= 2000) then
              if (Target_Pitch < 0) then
                Target_Pitch := Pitch_Samples_Type (0);
              end if;
              Target_Roll := Roll_Samples_Type (0);
            end if;
            if (Current_A >= 10000) then
              if (Target_Pitch > 0) then
                Target_Pitch := Pitch_Samples_Type (0);
              end if;
              Target_Roll := Roll_Samples_Type (0);
            end if;
            Maneuver_Data.Register_Maneuver(Target_Pitch, Target_Roll);
            Set_Aircraft_Pitch (Target_Pitch);
            Set_Aircraft_Roll (Target_Roll);
            Aircraft_Pitch := Read_Pitch;       -- lee la posición pitch de la aeronave
            Aircraft_Roll := Read_Roll;         -- lee la posición roll  de la aeronave
            if(Aircraft_Roll > 35) then
              Console_Protector.Print_Alert("Alabeo en zona critica");
            elsif (Aircraft_Roll < -35) then
              Console_Protector.Print_Alert("Alabeo en zona critica");
            end if;
            Console_Protector.Log_Finish ("Pitch_Roll");
            delay until (Siguiente_instance);
            Siguiente_instance := Siguiente_instance + Intervalo;
         end loop;
    end Pitch_Roll;
   task body Altitude is
      Current_A: Altitude_Samples_Type := 8000;
      Siguiente_instance : Time;
      Intervalo : Time_Span := Milliseconds(200);
    begin
      Siguiente_instance := Big_Bang + Intervalo;
        loop
          Console_Protector.Log_Start ("Altitude");
          Current_A := Read_Altitude;
          if((Current_A > 9500) or (Current_A < 2500)) then ---2.h y 2.e
            Light_1 (On);
          else
            Light_1 (Off);
          end if;
          Console_Protector.Log_Finish ("Altitude");
          delay until (Siguiente_instance);
          Siguiente_instance := Siguiente_instance + Intervalo;
        end loop;
   end Altitude;
   protected body Maneuver_Data is
    procedure Register_Maneuver (Actual_Pitch : in Pitch_Samples_Type; Actual_Roll : in Roll_Samples_Type) is
    begin
      if ((abs(Last_Pitch) < abs(Actual_Pitch)) and then (abs(Last_Roll) < abs(Actual_Roll))) then
        Increased_Speed := 200;
      elsif (abs(Last_Pitch) < abs(Actual_Pitch)) then
        Increased_Speed := 150;
      elsif (abs(Last_Roll) < abs(Actual_Roll)) then
        Increased_Speed := 100;
      else
        Increased_Speed := 0;
      end if;
      Last_Pitch := Actual_Pitch;
      Last_Roll := Actual_Roll;
    end Register_Maneuver;
    procedure Maneuver_To_Speed (Initial_Speed : in Speed_Samples_Type; Final_Speed : out Speed_Samples_Type) is
      begin
        if ((Initial_Speed + Increased_Speed) <= 1000) then
          Final_Speed := Initial_Speed + Increased_Speed;
        else
          Final_Speed := 1000;
        end if;
    end Maneuver_To_Speed;
  end Maneuver_Data;
  protected body Console_Protector is
        procedure Log_Start (Name : String) is
        begin
            Start_Activity (Name);
        end Log_Start;
        procedure Log_Finish (Name : String) is
        begin
            Finish_Activity (Name);
        end Log_Finish;
        procedure Print_Alert (Message : String) is
        begin
            Display_Message (Message);
        end Print_Alert;
        procedure Update_Display (Pitch_N : Pitch_Samples_Type;
                                  Roll_N  : Roll_Samples_Type;
                                  Alt_N   : Altitude_Samples_Type;
                                  Speed_N : Speed_Samples_Type;
                                  Pow_N   : Power_Samples_Type;
                                  Joy_N   : Joystick_Samples_Type) is
        begin
            Display_Pitch (Pitch_N);
            Display_Roll (Roll_N);
            Display_Altitude (Alt_N);
            Display_Speed (Speed_N);
            Display_Pilot_Power (Pow_N);
            Display_Joystick (Joy_N);
        end Update_Display;
    end Console_Protector;
begin
  Console_Protector.Log_Start ("Programa Principal");
  Console_Protector.Log_Finish ("Programa Principal");
end fss;
