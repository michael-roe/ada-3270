with AUnit; use AUnit;
with AUnit.Test_Cases; use AUnit.Test_Cases;

package Buffer.Fuzzers is

   type Buffer_Fuzzer is new Test_Cases.Test_Case with null record;

   procedure Fuzz_Enqueue_Dequeue (T : in out Test_Cases.Test_Case'Class);

   procedure Register_Tests (T : in out Buffer_Fuzzer);

   function Name (T : Buffer_Fuzzer) return Message_String;

end Buffer.Fuzzers;
