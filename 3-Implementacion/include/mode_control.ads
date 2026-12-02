with Ada.Real_Time; use Ada.Real_Time;
with System; use System;
with Ada.Interrupts;       use Ada.Interrupts;
with Ada.Interrupts.Names; use Ada.Interrupts.Names;
with Tools; use Tools;
with devicesFSS_V1; use devicesFSS_V1;
with button_interrupt; 

package mode_control is
   
   protected Button_controller is 
      pragma Priority (button_interrupt.Priority_Of_External_Interrupts_2); 

      procedure Interruption;
      pragma Attach_Handler (Interruption, External_Interrupt_2);

      entry Esperar_Evento;
      procedure Set_Mode (New_Mode : in PilotButton_Samples_Type);
      function Read_Mode return PilotButton_Samples_Type;

   private
      Llamada_Pendiente : Boolean := False; 
      Operation_Mode    : PilotButton_Samples_Type := 0; -- Arranca en automático (0)
   end Button_controller;

   
   task Mode is
      pragma Priority (4);
   end Mode;

end mode_control;
