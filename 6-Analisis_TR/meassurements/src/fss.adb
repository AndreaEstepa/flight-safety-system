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
--   Mode                   (mode_control)                    evento    4
--
-- Objetos protegidos implementados (paquete):
--   Console_Protector (display_manager)   exclusion mutua en la consola
--   Flight_Command    (collision_manager) aumento de velocidad por maniobras
--   Emergency_Drift   (collision_manager) maniobra de desvio por colision
--   Button_controller (mode_control)      gestion de interrupcion/modo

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

   task Pitch_Roll_Task is
      pragma Priority (10);
   end Pitch_Roll_Task;

   task Altitude_Task is
      pragma Priority (9);
   end Altitude_Task;

   task Collision_Task is
      pragma Priority (8);
   end Collision_Task;

   task Control_Velocidad_Task is
      pragma Priority (6);
   end Control_Velocidad_Task;

   task Display_Task is
      pragma Priority (2);
   end Display_Task;

   task Mode_Task is
      pragma Priority (4);
   end Mode_Task;

   task body Pitch_Roll_Task is
      Siguiente_Instance : Time;
      Intervalo : constant Time_Span := Milliseconds (200);
   begin
      Siguiente_Instance := Big_Bang + Intervalo;
      loop
         pitch_roll_command.Step;
         delay until Siguiente_Instance;
         Siguiente_Instance := Siguiente_Instance + Intervalo;
      end loop;
   end Pitch_Roll_Task;

   task body Altitude_Task is
      Siguiente_Instance : Time;
      Intervalo : constant Time_Span := Milliseconds (200);
   begin
      Siguiente_Instance := Big_Bang + Intervalo;
      loop
         current_speed_altitude_manager.Step;
         delay until Siguiente_Instance;
         Siguiente_Instance := Siguiente_Instance + Intervalo;
      end loop;
   end Altitude_Task;

   task body Collision_Task is
      Siguiente_Instance : Time;
      Intervalo : constant Time_Span := Milliseconds (250);
   begin
      Siguiente_Instance := Big_Bang + Intervalo;
      loop
         collision_manager.Step;
         delay until Siguiente_Instance;
         Siguiente_Instance := Siguiente_Instance + Intervalo;
      end loop;
   end Collision_Task;

   task body Control_Velocidad_Task is
      Siguiente_Instance : Time;
      Intervalo : constant Time_Span := Milliseconds (300);
   begin
      Siguiente_Instance := Big_Bang + Intervalo;
      loop
         speed.Step;
         delay until Siguiente_Instance;
         Siguiente_Instance := Siguiente_Instance + Intervalo;
      end loop;
   end Control_Velocidad_Task;

   task body Display_Task is
      Siguiente_Instance : Time;
      Intervalo : constant Time_Span := Milliseconds (1000);
   begin
      Siguiente_Instance := Big_Bang + Intervalo;
      loop
         display_manager.Step;
         delay until Siguiente_Instance;
         Siguiente_Instance := Siguiente_Instance + Intervalo;
      end loop;
   end Display_Task;

   task body Mode_Task is
   begin
      loop
         mode_control.Handle_Mode_Event;
      end loop;
   end Mode_Task;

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
