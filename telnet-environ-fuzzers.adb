with Ada.Text_IO;
with AUnit; use AUnit;
with AUnit.Test_Cases; use AUnit.Test_Cases;
with Buffer;
with Byte_Vectors;
with Random_Bytes;
with Random_Byte_Vectors;

package body Telnet.Environ.Fuzzers is

   procedure Callback (
      N : Telnet_Strings.Bounded_String;
      V : Telnet_Strings.Bounded_String;
      User_Variable : Boolean);

   procedure Callback_Undef (
      N : Telnet_Strings.Bounded_String;
      User_Variable : Boolean);

   procedure Callback (
      N : Telnet_Strings.Bounded_String;
      V : Telnet_Strings.Bounded_String;
      User_Variable : Boolean) is
   begin

      null;

   end Callback;

   procedure Callback_Undef (
      N : Telnet_Strings.Bounded_String;
      User_Variable : Boolean) is
   begin

      null;

   end Callback_Undef;

   procedure Parse_Debug is new Telnet.Environ.Parse (
      Callback => Callback,
      Callback_Undef => Callback_Undef);

   procedure Fuzz_Parser (T : in out AUnit.Test_Cases.Test_Case'Class) is
      Bytes_In : Byte_Vectors.Vector;
      Gen : Random_Bytes.Generator;
   begin

      Random_Bytes.Reset (Gen);

      for J in 1 .. 1000 loop
         Bytes_In.Clear;
         Random_Byte_Vectors.Random (Bytes_In, Gen);
         Parse_Debug (Bytes_In);
      end loop;

   end Fuzz_Parser;

   procedure Register_Tests (T : in out Environment_Fuzzer) is
      use AUnit.Test_Cases.Registration;
   begin

      Register_Routine (T, Fuzz_Parser'Access,
         "Fuzz_Parser");

   end Register_Tests;

   function Name (T : Environment_Fuzzer) return Message_String is
   begin
      return Format ("Telnet.Environ.Fuzzers");
   end Name;

end Telnet.Environ.Fuzzers;
