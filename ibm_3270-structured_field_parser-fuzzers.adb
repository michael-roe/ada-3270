with AUnit; use AUnit;
with AUnit.Test_Cases; use AUnit.Test_Cases;
with Byte_Vectors;
with Random_Bytes;
with Random_Byte_Vectors;
with IBM_3270.Drivers;

package body IBM_3270.Structured_Field_Parser.Fuzzers is

   type Test_Driver is new IBM_3270.Drivers.Driver with null record;

   procedure Update_Code_Page (
     D : in out Test_Driver;
     Code_Page : Integer);

   procedure Update_Highlighting (
      D : in out Test_Driver;
      Highlighting : IBM_3270_Orders.Highlighting);

   procedure Update_Reply_Mode (
      D : in out Test_Driver;
      Reply_Mode : IBM_3270_Orders.Reply_Mode);

   procedure Update_Code_Page (
     D : in out Test_Driver;
     Code_Page : Integer) is
   begin

      null;

   end Update_Code_Page;

   procedure Update_Highlighting (
      D : in out Test_Driver;
      Highlighting : IBM_3270_Orders.Highlighting) is
   begin

      null;

   end Update_Highlighting;

   procedure Update_Reply_Mode (
      D : in out Test_Driver;
      Reply_Mode : IBM_3270_Orders.Reply_Mode) is
   begin

      null;

   end Update_Reply_Mode;

   D : aliased Test_Driver;

   procedure Fuzz_Parser (T : in out AUnit.Test_Cases.Test_Case'Class) is
      Bytes_In : Byte_Vectors.Vector;
      Gen : Random_Bytes.Generator;
   begin

      Random_Bytes.Reset (Gen);

      for J in 1 .. 1000 loop
         Bytes_In.Clear;
         Random_Byte_Vectors.Random (Bytes_In, Gen);
         Parse (Bytes_In, D'Access);
      end loop;

   end Fuzz_Parser;

   procedure Register_Tests (T : in out Structured_Field_Fuzzer) is
      use AUnit.Test_Cases.Registration;
   begin

      Register_Routine (T, Fuzz_Parser'Access,
         "Fuzz_Parser");

   end Register_Tests;

   function Name (T : Structured_Field_Fuzzer) return Message_String is
   begin
      return Format ("IBM_3270.Structured_Field_Parser.Fuzzer");
   end Name;

end IBM_3270.Structured_Field_Parser.Fuzzers;
