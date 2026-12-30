with AUnit.Test_Suites;
with Buffer.Fuzzers;
with Telnet.Environ.Fuzzers;
with IBM_3270.Input_Stream.Fuzzers;
with IBM_3270.Structured_Field_Parser.Fuzzers;
with Login_Views.Fuzzers;
with Text_Views.Fuzzers;

package body My_Fuzzers is

   Result : aliased AUnit.Test_Suites.Test_Suite;

   Fuzzer_1 : aliased Telnet.Environ.Fuzzers.Environment_Fuzzer;

   Fuzzer_2 : aliased IBM_3270.Input_Stream.Fuzzers.Input_Stream_Fuzzer;

   Fuzzer_3 : aliased
      IBM_3270.Structured_Field_Parser.Fuzzers.Structured_Field_Fuzzer;

   Fuzzer_4 : aliased
      Login_Views.Fuzzers.Login_View_Fuzzer;

   Fuzzer_5 : aliased
      Buffer.Fuzzers.Buffer_Fuzzer;

   Fuzzer_6 : aliased
      Text_Views.Fuzzers.Text_View_Fuzzer;

   function Suite return AUnit.Test_Suites.Access_Test_Suite is
   begin

      AUnit.Test_Suites.Add_Test (Result'Access, Fuzzer_1'Access);
      AUnit.Test_Suites.Add_Test (Result'Access, Fuzzer_2'Access);
      AUnit.Test_Suites.Add_Test (Result'Access, Fuzzer_3'Access);
      AUnit.Test_Suites.Add_Test (Result'Access, Fuzzer_4'Access);
      AUnit.Test_Suites.Add_Test (Result'Access, Fuzzer_5'Access);
      AUnit.Test_Suites.Add_Test (Result'Access, Fuzzer_6'Access);

      return Result'Access;

   end Suite;

end My_Fuzzers;
