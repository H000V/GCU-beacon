with Ada.Real_Time;
with Beacon.Topic.Timed;

package body Beacon.Bridge is

   type Transport_Ref is access all Transport.Transport'Class;

   package Local_Timed is new Local.Timed;

   --  How long a task waits for work before it looks at Life again, and
   --  so the longest an idle bridge takes to notice Stop.
   Poll_Timeout : constant Duration := 0.1;
   Poll_Span    : constant Ada.Real_Time.Time_Span :=
     Ada.Real_Time.To_Time_Span (Poll_Timeout);

   --  Declared here and not in the egress task: the topic's registry
   --  keeps an access value to it for as long as the topic lives, which
   --  is longer than the task does.
   Egress_Sub : aliased Local.Subscriber (Egress_Mode);

   --------------
   -- Counters --
   --------------

   --  Each has one writer, the task it belongs to, so Atomic is enough.
   Rejected    : Natural := 0 with Atomic;
   Gaps        : Natural := 0 with Atomic;
   Undelivered : Natural := 0 with Atomic;
   Out_Faults  : Natural := 0 with Atomic;
   In_Faults   : Natural := 0 with Atomic;

   function Next (Counter : Natural) return Natural is
     (if Counter = Natural'Last then Counter else Counter + 1);

   ----------
   -- Life --
   ----------

   --  What the tasks and Stop / Shutdown tell each other.
   protected Life is
      procedure Egress_Up;
      procedure Ingress_Up;
      procedure Request_Stop;
      procedure Request_End;
      --  A task calls it once, when it will not touch the transport again.
      procedure Release_Transport;
      procedure Egress_Down;

      function Has_Egress return Boolean;
      function Has_Ingress return Boolean;
      function Stopping return Boolean;
      function Ending return Boolean;

      entry Wait_Transport_Free;
      entry Wait_Egress_Down;
   private
      Egress_On, Ingress_On   : Boolean := False;
      Stop_Asked, End_Asked   : Boolean := False;
      Egress_Runs             : Boolean := False;
      Users                   : Natural := 0;
   end Life;

   protected body Life is

      procedure Egress_Up is
      begin
         Egress_On   := True;
         Egress_Runs := True;
         Users       := Users + 1;
      end Egress_Up;

      procedure Ingress_Up is
      begin
         Ingress_On := True;
         Users      := Users + 1;
      end Ingress_Up;

      procedure Request_Stop is
      begin
         Stop_Asked := True;
      end Request_Stop;

      procedure Request_End is
      begin
         End_Asked := True;
      end Request_End;

      procedure Release_Transport is
      begin
         Users := Users - 1;
      end Release_Transport;

      procedure Egress_Down is
      begin
         Egress_Runs := False;
      end Egress_Down;

      function Has_Egress  return Boolean is (Egress_On);
      function Has_Ingress return Boolean is (Ingress_On);
      function Stopping    return Boolean is (Stop_Asked);
      function Ending      return Boolean is (End_Asked);

      entry Wait_Transport_Free when Users = 0 is
      begin
         null;
      end Wait_Transport_Free;

      entry Wait_Egress_Down when not Egress_Runs is
      begin
         null;
      end Wait_Egress_Down;

   end Life;

   ------------
   -- Egress --
   ------------

   task type Egress_Task is
      entry Start (T : Transport_Ref);
   end Egress_Task;

   task body Egress_Task is
      Net      : Transport_Ref;
      Msg      : Local.Message_Type;
      Sequence : Wire.Sequence_Type := 0;
      Got      : Boolean;

      --  Sends Msg as one frame. Any exception is counted here, so it
      --  costs this message and not the task.
      procedure Forward;
      procedure Forward is
         Payload : Wire.Byte_Array (1 .. Wire.Max_Payload);
         PL      : Natural;
         Frame   : Wire.Byte_Array (1 .. Wire.Max_Frame);
         FL      : Natural;
      begin
         Serialize (Msg, Payload, PL);
         Wire.Encode (Topic_Id, Sequence, Payload (1 .. PL), Frame, FL);
         Net.Send (Frame (1 .. FL));
      exception
         when others =>
            Out_Faults := Next (Out_Faults);
      end Forward;

      use type Wire.Sequence_Type;
   begin
      --  Register inside the rendezvous, so Start_Egress returns only
      --  once Egress_Sub is in the registry (Task 3.7). A refused
      --  registration raises in the caller.
      accept Start (T : Transport_Ref) do
         Net := T;
         Local.Create_Subscriber (Egress_Sub);
         Life.Egress_Up;
      end Start;

      while not Life.Stopping loop
         Local_Timed.Receive (Egress_Sub, Msg, Poll_Span, Got);
         --  Look again: Stop may have come while this task waited, and
         --  then Msg is one to discard.
         if Got and then not Life.Stopping then
            Forward;
            --  Also after a failure: the receiver must see the gap.
            Sequence := Sequence + 1;
         end if;
      end loop;
      Life.Release_Transport;

      --  The registry is locked, so Egress_Sub stays registered and every
      --  Publish still reaches it. Keep it from filling.
      while not Life.Ending loop
         Local_Timed.Receive (Egress_Sub, Msg, Poll_Span, Got);
      end loop;
      Life.Egress_Down;
   end Egress_Task;

   -------------
   -- Ingress --
   -------------

   task type Ingress_Task is
      entry Start (T : Transport_Ref);
   end Ingress_Task;

   task body Ingress_Task is
      Pub      : Local.Publisher;
      Net      : Transport_Ref;
      Frame    : Wire.Byte_Array (1 .. Wire.Max_Frame);
      Count    : Natural;
      Expected : Wire.Sequence_Type := 0;
      First    : Boolean := True;

      --  Publishes the Count bytes in Frame locally, or counts why not.
      procedure Handle_Frame;
      procedure Handle_Frame is
         Topic    : Wire.Topic_Id_Type;
         Seq      : Wire.Sequence_Type;
         Payload  : Wire.Byte_Array (1 .. Wire.Max_Payload);
         PL       : Natural;
         Status   : Wire.Decode_Status;
         Msg      : Local.Message_Type;
         Valid    : Boolean;
         Accepted : Boolean;
         use type Wire.Decode_Status;
         use type Wire.Topic_Id_Type;
         use type Wire.Sequence_Type;
      begin
         Wire.Decode (Frame (1 .. Count), Topic, Seq, Payload, PL, Status);
         if Status /= Wire.Ok or else Topic /= Topic_Id then
            Rejected := Next (Rejected);
            return;
         end if;

         if not First and then Seq /= Expected then
            Gaps := Next (Gaps);
         end if;
         First := False;
         Expected := Seq + 1;

         Deserialize (Payload (1 .. PL), Msg, Valid);
         if not Valid then
            Rejected := Next (Rejected);
            return;
         end if;

         --  Try, not block: a stuck local subscriber must not stall the
         --  network reader.
         Local.Try_Publish (Pub, Msg, Accepted);
         if not Accepted then
            Undelivered := Next (Undelivered);
         end if;
      exception
         when others =>
            In_Faults := Next (In_Faults);
      end Handle_Frame;

   begin
      --  Take the Publisher slot inside the rendezvous, so Start_Ingress
      --  returns only once Has_Publisher is True.
      accept Start (T : Transport_Ref) do
         Net := T;
         Local.Create_Publisher (Pub);
         Life.Ingress_Up;
      end Start;

      while not Life.Stopping loop
         begin
            Net.Receive (Frame, Count, Poll_Timeout);
         exception
            when others =>
               In_Faults := Next (In_Faults);
               Count := 0;
               --  A broken transport fails at once, every time. Do not spin.
               delay Poll_Timeout;
         end;
         if Count > 0 then
            Handle_Frame;
         end if;
      end loop;
      Life.Release_Transport;
   end Ingress_Task;

   ---------------------------------------------------------------------

   type Egress_Access  is access Egress_Task;
   type Ingress_Access is access Ingress_Task;
   --  Allocated at most once each, never freed. Desktop only (src/net),
   --  so a heap is fine.

   Egress  : Egress_Access;
   Ingress : Ingress_Access;

   procedure Start_Egress
     (T : not null access Transport.Transport'Class) is
   begin
      Egress := new Egress_Task;
      Egress.Start (Transport_Ref (T));
   end Start_Egress;

   procedure Start_Ingress
     (T : not null access Transport.Transport'Class) is
   begin
      Ingress := new Ingress_Task;
      Ingress.Start (Transport_Ref (T));
   end Start_Ingress;

   procedure Stop is
   begin
      Life.Request_Stop;
      Life.Wait_Transport_Free;
   end Stop;

   procedure Shutdown is
   begin
      Stop;
      Life.Request_End;
      Life.Wait_Egress_Down;
   end Shutdown;

   function Egress_Started   return Boolean is (Life.Has_Egress);
   function Ingress_Started  return Boolean is (Life.Has_Ingress);
   function Is_Stopped       return Boolean is (Life.Stopping);

   function Rejected_Frames  return Natural is (Rejected);
   function Sequence_Gaps    return Natural is (Gaps);
   function Ingress_Drops    return Natural is (Undelivered);
   function Egress_Drops     return Natural is (Local.Dropped (Egress_Sub));
   function Egress_Failures  return Natural is (Out_Faults);
   function Ingress_Failures return Natural is (In_Faults);

end Beacon.Bridge;
