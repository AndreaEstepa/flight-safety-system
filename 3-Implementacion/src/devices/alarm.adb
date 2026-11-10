with Alarm_Adapter;
with Devicesfss_V1;

package body Alarm_Adapter is
   procedure Write (Data_In : in Volume) is
      Devicesfss_V1.Alarm (Data_In);
   end Write;
end Alarm_Adapter;
