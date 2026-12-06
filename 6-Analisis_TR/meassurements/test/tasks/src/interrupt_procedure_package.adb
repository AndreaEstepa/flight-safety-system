with Ada.Real_Time;

with Button_Interrupt;
with Force_External_Interrupt_2;

package body Interrupt_Procedure_Package is
   procedure Interrupt_Procedure is
      Tamanio_Tabla_Retardos : constant Integer := 10;
      type Indice_Retardos is mod Tamanio_Tabla_Retardos;
      type Tabla_Retardos is array (Indice_Retardos) of Ada.Real_Time.Time_Span;
      periodoInterrupcion : Tabla_Retardos := (
                                               Button_Interrupt.Interr_1,
                                               Button_Interrupt.Interr_2,
                                               Button_Interrupt.Interr_3,
                                               Button_Interrupt.Interr_4,
                                               Button_Interrupt.Interr_5,
                                               Button_Interrupt.Interr_6,
                                               Button_Interrupt.Interr_7,
                                               Button_Interrupt.Interr_8,
                                               Button_Interrupt.Interr_9,
                                               Button_Interrupt.Interr_10
                                              );
      j : Indice_Retardos := Indice_Retardos'First;
   begin
      Force_External_Interrupt_2;
      j := j + 1;
   end Interrupt_Procedure;
end Interrupt_Procedure_Package;
