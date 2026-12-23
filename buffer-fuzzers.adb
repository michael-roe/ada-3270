with Ada.Text_IO;
with Ada.Wide_Text_IO;
with Ada.Integer_Text_IO;
with Ada.Containers; use type Ada.Containers.Count_Type;
with Ada.Strings;
with AUnit.Assertions; use AUnit.Assertions;
with Buffer;
use type Buffer.Byte;
with Random_Bytes;

package body Buffer.Fuzzers is

   procedure Fuzz_Enqueue_Dequeue (T : in out Test_Cases.Test_Case'Class) is
      B : Buffer.Byte;
      Data : array (1 .. 100) of Buffer.Byte;
      G : Random_Bytes.Generator;
      Buff : Buffer.T;
      Success : Boolean;
   begin

      Random_Bytes.Reset (G);

      --
      --  This assumes that Data is small enough to fit in the buffer
      --

      for J in Data'Range loop
         Data (J) := Random_Bytes.Random (G);
         Success := Enqueue_Tail (Buff, Data (J));
         Assert (Success, "Enqueue_Tail failed");
      end loop;

      B := 0;

      for J in Data'Range loop
         Success := Dequeue_Head (Buff, B);
         Assert (Success, "Dequeue_Head failed");
         Assert (B = Data (J), "Incorrect byte dequeued");
      end loop;

   end Fuzz_Enqueue_Dequeue;

   procedure Register_Tests (T : in out Buffer_Fuzzer) is
      use AUnit.Test_Cases.Registration;
   begin

      Register_Routine (T, Fuzz_Enqueue_Dequeue'Access,
         "Fuzz_Enqueue_Dequeue");

   end Register_Tests;

   function Name (T : Buffer_Fuzzer) return Message_String is
   begin
      return Format ("Buffer.Fuzzers");
   end Name;

end Buffer.Fuzzers;
