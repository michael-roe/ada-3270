with AUnit; use AUnit;
with AUnit.Test_Cases; use AUnit.Test_Cases;

package Login_Views.Fuzzers is

   type Login_View_Fuzzer is new Test_Cases.Test_Case with null record;

   procedure Fuzz_Printable (T : in out Test_Cases.Test_Case'Class);

   procedure Register_Tests (T : in out Login_View_Fuzzer);

   function Name (T : Login_View_Fuzzer) return Message_String;

end Login_Views.Fuzzers;
