   task body Mode is
      Current_M : PilotButton_Samples_Type;
      begin
         loop
            Button_Controller.Esperar_Evento;
            Current_M := Button_controller.Read_Mode;
            if(Current_M = 1) then  
               Button_controller.Set_Mode(0);
               Console_Protector.Print_Alert("Modo automatico activado"); ----AUTOMATICO = 0
            else
               Button_controller.Set_Mode(1);
               Console_Protector.Print_Alert("Modo manual activado"); ----MANUAL = 1
            end if;

          end loop;
   end Mode;
