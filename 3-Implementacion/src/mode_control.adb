with Kernel.Serial_Output; use Kernel.Serial_Output;
with System; use System;
with display_manager; use display_manager;
with devicesFSS_V1; 

--with Registro; use Registro;
with tools; use tools;

package body mode_control is

   --------------------------------------------------------------------------
   -- Tarea que fuerza la interrupcion externa 2 en los instantes indicados --
   --------------------------------------------------------------------------

   protected body Button_controller is
      procedure Interruption is
         begin 
            Llamada_Pendiente := True;                  ------------LLAMADA PENDIENTE VA A SER DEL OBJETO PROTEGIDO
      end Interruption;
      
      entry Esperar_Evento when Llamada_Pendiente is
         begin 
            Llamada_Pendiente := False;
         end Esperar_Evento;

      procedure Set_Mode (New_Mode : in PilotButton_Samples_Type) is
         begin
            Operation_Mode := New_Mode;
         end Set_Mode;
      
      function Read_Mode return PilotButton_Samples_Type is 
         begin 
            return Operation_Mode;
         end Read_Mode;

   end Button_controller;


----Como la diapositiva 45 transparencia 3
   task body Mode is
      Current_M : PilotButton_Samples_Type;
      begin
         loop
            Button_Controller.Esperar_Evento;
            Current_M := Button_controller.Operation_Mode;
            if(Current_M = 1) then  
               Button_controller.Set_Mode(0);
               Console_Protector.Print_Alert("Modo automatico activado"); ----AUTOMATICO = 0
            else
               Button_controller.Set_Mode(1);
               Console_Protector.Print_Alert("Modo manual activado"); ----MANUAL = 1
            end if;

          end loop;
   end Mode;



end mode_control;