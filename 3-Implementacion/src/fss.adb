-- Copyright (C) 2026
-- Estepa Robles, Andrea
-- McNeilis Franqueza, Daniel
-- Navarro Muñoz, Alberto
-- Romera Oliva, Víctor

with Kernel.Serial_Output; use Kernel.Serial_Output;
with Ada.Real_Time; use Ada.Real_Time;
with System; use System;
with Tools; use Tools;
with devicesFSS_V1; use devicesFSS_V1;

with collision_manager;
with current_speed_altitude_manager;
with display_manager; use display_manager;
with pitch_roll_command;
with speed;

package body fss is
    procedure Background is
    begin
      loop
        null;
      end loop;
    end Background;
-- 1b
begin
  Console_Protector.Log_Start ("Programa Principal");
  Console_Protector.Log_Finish ("Programa Principal");
end fss;
