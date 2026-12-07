with AUnit; use AUnit;
with AUnit.Test_Cases; use AUnit.Test_Cases;

package Telnet.Environ.Fuzzers is

   type Environment_Fuzzer is new Test_Cases.Test_Case with null record;

   procedure Register_Tests (T : in out Environment_Fuzzer);

   function Name (T : Environment_Fuzzer) return Message_String;

   procedure Fuzz_Parser (T : in out AUnit.Test_Cases.Test_Case'Class);

end Telnet.Environ.Fuzzers;
