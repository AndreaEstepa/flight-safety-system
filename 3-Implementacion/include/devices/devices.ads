package Devices is
   type Actuator is interface;
   procedure Write (Data_In : in Integer) is abstract;

   type Sensor is interface;
   function Read return Integer is abstract;
end Devices;
