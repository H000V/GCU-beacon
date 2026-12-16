--  Beacon.Transport: how a frame leaves and enters the process.
--
--  Beacon.Bridge talks to this interface. Two implementations: UDP
--  multicast between processes (Beacon.Transport.UDP), and an in-memory
--  frame queue inside one process, for tests (Beacon.Transport.Loopback).
--  Beacon.Transport.Lossy wraps either one and loses frames on purpose.

with Beacon.Wire;

package Beacon.Transport is

   type Transport is limited interface;

   procedure Send
     (T : in out Transport; Frame : Wire.Byte_Array) is abstract;

   --  Blocks up to Timeout. Count = 0 on timeout.
   procedure Receive
     (T       : in out Transport;
      Frame   : out Wire.Byte_Array;
      Count   : out Natural;
      Timeout : Duration) is abstract;

end Beacon.Transport;
