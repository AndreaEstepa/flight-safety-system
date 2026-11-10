with Devices;

package Alarm_Adapter is
   type Alarm is new Devices.Actuator with private;
   procedure Write (Data_In : in Integer);
private
   type Alarm is new Devices.Actuator with record
      null;
   end record;
end Alarm_Adapter;
