with AUnit; use AUnit;
with AUnit.Test_Cases; use AUnit.Test_Cases;

package IBM_3270.Structured_Field_Parser.Fuzzers is

   type Structured_Field_Fuzzer is new Test_Cases.Test_Case with null record;

   procedure Register_Tests (T : in out Structured_Field_Fuzzer);

   function Name (T : Structured_Field_Fuzzer) return Message_String;

   procedure Fuzz_Parser (T : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Fuzz_Parser_2 (T : in out AUnit.Test_Cases.Test_Case'Class);

end IBM_3270.Structured_Field_Parser.Fuzzers;
