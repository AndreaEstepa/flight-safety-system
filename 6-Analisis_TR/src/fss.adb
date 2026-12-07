-- Copyright (C) 2026
-- Estepa Robles, Andrea
-- McNeilis Franqueza, Daniel
-- Navarro Muñoz, Alberto
-- Romera Oliva, Víctor
--
-- Tareas implementadas (paquete, periodo, prioridad):
--   Pitch_Roll             (pitch_roll_command)              200 ms   10
--   Altitude               (current_speed_altitude_manager)  200 ms    9
--   collision              (collision_manager)               250 ms    8
--   Control_Velocidad_Task (speed)                           300 ms    5
--   display_task           (display_manager)                1000 ms    4
--
-- Objetos protegidos implementados (paquete):
--   Console_Protector (display_manager)   exclusion mutua en la consola
--   Flight_Command    (collision_manager) aumento de velocidad por maniobras
--   Emergency_Drift   (collision_manager) maniobra de desvio por colision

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
with mode_control;

with Ada.Interrupts.Names;
with button_interrupt; use button_interrupt;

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
