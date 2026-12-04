procedure Interrupt_Procedure is
   Tamanio_Tabla_Retardos : constant Integer := 10;
   type Indice_Retardos is mod Tamanio_Tabla_Retardos;
   type Tabla_Retardos is array (Indice_Retardos) of Ada.Real_Time.Time_Span;
   periodoInterrupcion : Tabla_Retardos := (Interr_1, Interr_2, Interr_3, Interr_4, Interr_5,
                                            Interr_6, Interr_7, Interr_8, Interr_9, Interr_10);
   j : Indice_Retardos := Indice_Retardos'First;
begin
   Force_External_Interrupt_2;
   j := j + 1;
end Interrupt_Procedure;
