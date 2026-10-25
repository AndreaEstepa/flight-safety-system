-----------Nombres
--Daniel McNeilis Franqueza
--Andrea Estepa Robles
--Alberto Navarro Muñoz
--Víctor Romera Oliva

--------------------------------------------------------------------------------
-- RESUMEN DE ACTUALIZACIONES Y CORRECCIONES:
-- 
-- 1. Objeto Protegido (Console_Protector): Se ha implementado para garantizar 
--    exclusión mutua en la terminal. Evita condiciones de carrera y la 
--    corrupción del texto al imprimir desde múltiples tareas concurrentes.
-- 2. Centralización de I/O: Todas las llamadas a Start_Activity, Finish_Activity, 
--    Display_Message y la actualización de los 6 sensores se han enrutado 
--    a través del Console_Protector.
-- 3. Corrección Lógica Altitud: Modificados los topes de 10.000m y 2.000m en 
--    la tarea Pitch_Roll. Ahora se evalúa la intención del piloto (Target_Pitch) 
--    para permitir recuperar la altitud sin que la aeronave quede atascada.
-- 4. Nomenclatura: Se han traducido los identificadores de los objetos 
--    protegidos y sus métodos al inglés según las preferencias del profesor.
-- 5. Eliminacion de las tareas de prueba
-- 6. COLLISION

--------------------------------------------------------------------------------


with Kernel.Serial_Output; use Kernel.Serial_Output;
with Ada.Real_Time; use Ada.Real_Time;
with System; use System;

with Tools; use Tools;
with devicesFSS_V1; use devicesFSS_V1;

-- NO ACTIVAR ESTE PAQUETE MIENTRAS NO SE TENGA PROGRAMADA LA INTERRUPCION
-- Packages needed to generate button interrupts
-- with Ada.Interrupts.Names;
-- with Button_Interrupt; use Button_Interrupt;


package body fss is

    ----------------------------------------------------------------------
    ------------- procedure exported
    ----------------------------------------------------------------------
    procedure Background is
    begin
      loop
        null;
      end loop;
    end Background;

    function Time_To_Collission (Current_S : Speed_Samples_Type; Current_D : Distance_Samples_Type) return Time.Time_Span is
      begin
         return Ada.Real_Time.To_Time_Span  (Current_D/ Current_S);  
    end Time_To_Collission;
    ----------------------------------------------------------------------

    -----------------------------------------------------------------------
    ------------- declaration of protected objects
    -----------------------------------------------------------------------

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

    -----------------------------------------------------------------------
    ------------- declaration of tasks
    -----------------------------------------------------------------------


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

    task Collision is
      pragma Priority(8); --ponemos mas prioridad a colision
    end Collision;


    ----------------------------------------------------------------------- -----------------------------------------------------------------------
    ------------- body of tasks
    ----------------------------------------------------------------------- -----------------------------------------------------------------------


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
          --1i + 4a
          Read_Power (Current_Pw);
          --4b
          Base_Speed := Speed_Samples_type (float (Current_Pw) * 1.2);
          Flight_Command.Maneuver_To_Speed(Base_Speed, Calculated_S); -- Llamada a la función del objeto protegido
          --4c y 4d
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


   --7a
   task body Display_Task is
      Current_A: Altitude_Samples_Type := 0;
      Current_Pw: Power_Samples_Type := 0;
      Current_J: Joystick_Samples_Type := (0,0);
      Current_S : Speed_Samples_Type := 0;
      Pitch_N   : Pitch_Samples_Type;
      Roll_N    : Roll_Samples_Type;
      --ajustes del delay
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

         -- Sustituimos las 6 llamadas individuales por la llamada protegida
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
      Emergency_Roll : Roll_Samples_Type;

      Emergency_Mode : Boolean := False;     

      Current_A: Altitude_Samples_Type := 8000;

      ----ajustes del delay
      Siguiente_instance : Time;
      Intervalo : Time_Span := Milliseconds(200);
      Emergency_Interval : Time_Span := Milliseconds(3000);
    begin
      -- 2.k
      Siguiente_instance := Big_Bang + Intervalo;
         loop
            Console_Protector.Log_Start ("Pitch_Roll");

            -- Lee Joystick y altura
            Read_Joystick (Current_J);
            Current_A := Read_Altitude;

            -- establece Pitch y Roll en la aeronave

            -- 1.g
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

            -- 1.h y 2.d
            if(Target_Pitch > 30) then
              Target_Pitch := Pitch_Samples_Type (30);
            elsif (Target_Pitch < -30) then
              Target_Pitch := Pitch_Samples_Type (-30);
            end if;

            -- 1.h
            if(Target_Roll > 45) then
              Target_Roll := Roll_Samples_Type (45);
            elsif (Target_Roll < -45) then
              Target_Roll := Roll_Samples_Type (-45);
            end if;

            --2.f 2.g
            if (Current_A <= 2000) then
              if (Target_Pitch < 0) then
                Target_Pitch := Pitch_Samples_Type (0);
              end if;
              Target_Roll := Roll_Samples_Type (0);
            end if;

            --2.i 2.j
            if (Current_A >= 10000) then
              if (Target_Pitch > 0) then
                Target_Pitch := Pitch_Samples_Type (0);
              end if;
              Target_Roll := Roll_Samples_Type (0);
            end if;

            
            Emergency_Drift.Get_Drift (Emergency_Mode, Emergency_Roll);
            if Emergency_Mode then
              Target_Roll := Emergency_Roll;
            end if;
            Flight_Command.Register_Maneuver(Target_Pitch, Target_Roll);

            if(Emergency_Mode = True) then
               Target_Roll := Emergency_Roll;
             end if;


            -------HAcer solo una vez el seteo
            Set_Aircraft_Pitch (Target_Pitch);
            Set_Aircraft_Roll (Target_Roll);



            Aircraft_Pitch := Read_Pitch;       -- lee la posición pitch de la aeronave
            Aircraft_Roll := Read_Roll;         -- lee la posición roll  de la aeronave

            --3.e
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
      ----ajustes del delay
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



task body Collision is
  Current_D: Distance_Samples_Type;
  Current_S : Speed_Samples_Type := 0;
  Current_L : Light_Samples_Type;
  T_Col : Time_Span;
  Activation : Time;

  Siguiente_instance : Time;
  Intervalo : Time_Span := Milliseconds(250); 

  ---5ig 
  procedure Order_Drift is
    begin
      Emergency_Drift.Set_Drift;
      if Clock - Activation > Milliseconds (80) then
        Console_Protector.Print_Alert ("Desvio fuera de plazo (80 ms)");
      end if;
  end Order_Drift;

  begin 
    Siguiente_instance := Big_Bang + Intervalo;
    loop
      Console_Protector.Log_Start ("Collision");

      Read_Distance(Current_D);
      Read_Light_Intensity(Current_L);
      Current_S := Read_Speed;
     

      ---5b
      if(Current_D <= 5000) then
        ---Creo que deberíamos de hacer una vez la llamada a la función Time_To_Collission
        T_Col := Time_To_Collission(Current_S, Current_D);

        if ((Current_L < 500) or  Read_PilotPresence /= 1) then
          --- 5e
          if(T_Col < Ada.Real_Time_Seconds(15)) then  --creo que la comparación es con Ada.Real_Time_Seconds(15)
            if(T_Col < Ada.Real_Time_Seconds(10)) then
              Alarm(4);
              Order_Drift; ----------------------------------------------------------------maniobra de 3 segundos
            else
              Alarm(4); ------haciendo este else solo activo la alarma una vez
            end if;
          end if;
          
        else 
          ---5C
          if(T_Col < Ada.Real_Time_Seconds(10)) then
            Alarm(4);
          end if;
          if(T_Col < Ada.Real_Time_Seconds(5)) then
            Order_Drift; ----------------------------------------------------------------maniobra de 3 segundos
          end if;
        end if;
      end if;

      Console_Protector.Log_Finish ("Collision");
      delay until (Siguiente_instance);
      Siguiente_instance := Siguiente_instance + Intervalo;
   end loop;



end Collision;


------------------------------------------------------------------------------------------------------------------------------------------
--Cuerpos de los objetos protegidos
------------------------------------------------------------------------------------------------------------------------------------------

   protected body Flight_Command is
    procedure Register_Maneuver (Actual_Pitch : in Pitch_Samples_Type; Actual_Roll : in Roll_Samples_Type) is
      Addition_Speed: Speed_Samples_Type := 0;
    begin

       -- 4g He puesto and then para que no haga falta que mire ambas condiciones: si la primera es falsa deja de evaluar.
      if ((abs(Last_Pitch) < abs(Actual_Pitch)) and then (abs(Last_Roll) < abs(Actual_Roll))) then
        Addition_Speed := 200;

      -- 4e
      elsif (abs(Last_Pitch) < abs(Actual_Pitch)) then
        Addition_Speed := 150;

      -- 4f
      elsif (abs(Last_Roll) < abs(Actual_Roll)) then
        Addition_Speed := 100;

      else
        Addition_Speed := 0;
      end if;

      if(Addition_Speed > Increased_Speed) then
        Increased_Speed := Addition_Speed;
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
        Increased_Speed := 0;
    end Maneuver_To_Speed;

  end Flight_Command;


   protected body Emergency_Drift is

     procedure Set_Drift is
     begin
         
        Saved_Roll := 45;
        Is_Emergency_Active := True;
        End_Maneuver_Time := Ada.Real_Time.Clock + Ada.Real_Time.Seconds(3);
    
      end Set_Drift;

     procedure Get_Drift (Evasion_Mode : out Boolean; Final_Roll : out Roll_Samples_Type) is
     begin
         if(Is_Emergency_Active = True) then
            if(Ada.Real_Time.Clock < End_Maneuver_Time) then
               Evasion_Mode := True;
               Final_Roll := Saved_Roll;

            else
               Evasion_Mode := False;
               Is_Emergency_Active := False;
               Final_Roll := 0; 

            end if;   
         
         else
            Evasion_Mode := False;

         end if;
      end Get_Drift;

   end Emergency_Drift;
    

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



    ---------------------------------------------------------------------- -----------------------------------------------------------------------
    ------------- procedimientos para probar los dispositivos
    ------------- SE DEBERÁN QUITAR PARA EL PROYECTO
    ---------------------------------------------------------------------- -----------------------------------------------------------------------

--1b las tareas arrancan automáticamente al iniciar el programa
begin
  Console_Protector.Log_Start ("Programa Principal");

  Console_Protector.Log_Finish ("Programa Principal");
end fss;