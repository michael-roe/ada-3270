with AUnit; use AUnit;
with AUnit.Test_Cases; use AUnit.Test_Cases;

package Text_Views.Fuzzers is

   type Text_View_Fuzzer is new Test_Cases.Test_Case with null record;

   procedure Fuzz (T : in out Test_Cases.Test_Case'Class);

   procedure Fuzz_Printable (T : in out Test_Cases.Test_Case'Class);

   procedure Register_Tests (T : in out Text_View_Fuzzer);

   function Name (T : Text_View_Fuzzer) return Message_String;

end Text_Views.Fuzzers;
