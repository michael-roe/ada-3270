with Ada.Text_IO;
with AUnit; use AUnit;
with AUnit.Test_Cases; use AUnit.Test_Cases;
with Buffer;
with Byte_Vectors;
with Random_Bytes;
with Random_Byte_Vectors;
with IBM_3270.Drivers;

package body IBM_3270.Structured_Field_Parser.Fuzzers is

   type Test_Driver is new IBM_3270.Drivers.Driver with null record;

   procedure Update_Code_Page (
     D         : in out Test_Driver;
     Code_Page : Integer;
     Local_Id  : Buffer.Byte);

   procedure Update_Color (
      D : in out Test_Driver;
      Color : IBM_3270_Orders.Color);

   procedure Update_Highlighting (
      D : in out Test_Driver;
      Highlighting : IBM_3270_Orders.Highlighting);

   procedure Update_Reply_Mode (
      D : in out Test_Driver;
      Reply_Mode : IBM_3270_Orders.Reply_Mode);

   procedure Update_Code_Page (
     D         : in out Test_Driver;
     Code_Page : Integer;
     Local_Id  : Buffer.Byte) is
   begin

      null;

   end Update_Code_Page;

   procedure Update_Color (
      D : in out Test_Driver;
      Color : IBM_3270_Orders.Color) is
   begin

      null;

   end Update_Color;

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
         Parse (D, Bytes_In);
      end loop;

   end Fuzz_Parser;

   procedure Fuzz_Parser_2 (T : in out AUnit.Test_Cases.Test_Case'Class) is
      Bytes_In : Byte_Vectors.Vector;
      Gen : Random_Bytes.Generator;
      Len : Buffer.Byte;
   begin

      Random_Bytes.Reset (Gen);

      for J in 1 .. 1000 loop
         Bytes_In.Clear;
         Len := Random_Bytes.Random (Gen);
         if Len = 0 then
            Len := 1;
         end if;
         Bytes_In.Append (Random_Bytes.Random (Gen));
         Bytes_In.Append (0);
         Bytes_In.Append (Len);
         Bytes_In.Append (16#81#);
         for K in 1 .. Len - 1 loop
            Bytes_In.Append (Random_Bytes.Random (Gen));
         end loop;
         Parse (D, Bytes_In);
      end loop;

   end Fuzz_Parser_2;

   procedure Register_Tests (T : in out Structured_Field_Fuzzer) is
      use AUnit.Test_Cases.Registration;
   begin

      Register_Routine (T, Fuzz_Parser'Access,
         "Fuzz_Parser");

      Register_Routine (T, Fuzz_Parser_2'Access,
         "Fuzz_Parser_2");

   end Register_Tests;

   function Name (T : Structured_Field_Fuzzer) return Message_String is
   begin
      return Format ("IBM_3270.Structured_Field_Parser.Fuzzers");
   end Name;

end IBM_3270.Structured_Field_Parser.Fuzzers;
