with AUnit.Assertions; use AUnit.Assertions;
with Ada.Text_IO;
with Random_Bytes;
with Byte_Vectors;
with Random_Byte_Vectors;
with Code_Page_500;
with IBM_3270_Orders;
use type IBM_3270_Orders.Highlighting;
with Random_Characters.Random_Latin_1;
with Random_Highlighting;

package body IBM_3270.Input_Stream.Fuzzers is

   P500 : aliased Code_Page_500.Page_500;

   procedure To_Physical (
      V : Test_View;
      Bytes_Out : in out Byte_Vectors.Vector;
      P : Code_Pages.Code_Page_Access) is
   begin

      null;

   end To_Physical;

   procedure From_Physical (
      V : in out Test_View;
      Bytes_In : Byte_Vectors.Vector;
      P : Code_Pages.Code_Page_Access) is
   begin

      Input_Stream.Parse (V, P, Bytes_In);

   end From_Physical;

   procedure Update_AID (
      V : in out Test_View;
      AID : Buffer.Byte) is
   begin

      --  V.AID := AID;
      --  V.AID_Set := True;
      null;

   end Update_AID;

   procedure Update_Cursor (
      V : in out Test_View;
      X : Natural;
      Y : Natural) is
   begin

      --  V.Cursor_X := X;
      --  V.Cursor_Y := Y;
      --  V.Cursor_Set := True;
      null;

   end Update_Cursor;

   procedure Update_Field (
      V : in out Test_View;
      X : Natural;
      Y : Natural;
      L : Lines.Bounded_Wide_String;
      H : Highlighted_Lines.Highlight_Array) is
   begin

      V.Last_Highlights := H;

      --  V.Last_Field := L;
      --  V.Last_X := X;
      --  V.Last_Y := Y;
      --  V.Field_Count := V.Field_Count + 1;
      --    if V.Field_Count = 1 then
      --       V.First_Field := L;
      --  end if;
      null;

   end Update_Field;

   function Get_AID (V : Test_View) return Buffer.Byte is
   begin

      return 0;

   end Get_AID;

   procedure Set_Title (
      V : in out Test_View;
      L : Lines.Bounded_Wide_String) is
   begin

      --  V.Title := L;
      null;

   end Set_Title;

   procedure Fuzz_Parser (T : in out AUnit.Test_Cases.Test_Case'Class) is
      Bytes_In : Byte_Vectors.Vector;
      V : Test_View;
      Gen : Random_Bytes.Generator;
   begin

      Random_Bytes.Reset (Gen);

      for J in 1 .. 1000 loop
         Bytes_In.Clear;
         Random_Byte_Vectors.Random (Bytes_In, Gen);
         IBM_3270.Input_Stream.Parse (V, P500'Access, Bytes_In);
      end loop;

   end Fuzz_Parser;

   procedure Fuzz_Highlights (T : in out AUnit.Test_Cases.Test_Case'Class) is
      Bytes_In : Byte_Vectors.Vector;
      V : Test_View;
      Gen_C : Random_Characters.Random_Latin_1.Generator;
      C : Wide_Character;
      Gen_H : Random_Highlighting.Generator;
      H : IBM_3270_Orders.Highlighting;
      HA : Highlighted_Lines.Highlight_Array;
   begin

      for J in 1 .. 100 loop

         Bytes_In.Clear;
         Bytes_In.Append (IBM_3270.AID_Enter);
         IBM_3270_Orders.Append_Buffer_Address (Bytes_In, 0, 0);
         IBM_3270_Orders.Set_Buffer_Address (Bytes_In, 0, 0);

         Random_Characters.Random_Latin_1.Reset (Gen_C);

         Random_Highlighting.Reset (Gen_H);

         for K in 1 .. 16 loop
            H := Random_Highlighting.Random (Gen_H);
            HA (K) := H;
            IBM_3270_Orders.Set_Highlighting (Bytes_In, H);
            C := Random_Characters.Random_Latin_1.Random (Gen_C);
            P500.Append (Bytes_In, "" & C);
         end loop;

         IBM_3270.Input_Stream.Parse (V, P500'Access, Bytes_In);

         for K in 1 .. 16 loop
            Assert (V.Last_Highlights (K) = HA (K),
               "Received highlight did not match");
         end loop;

      end loop;

   end Fuzz_Highlights;

   procedure Register_Tests (T : in out Input_Stream_Fuzzer) is
      use AUnit.Test_Cases.Registration;
   begin

      Register_Routine (T, Fuzz_Parser'Access,
         "Fuzz_Parser");

      Register_Routine (T, Fuzz_Highlights'Access,
         "Fuzz_Highlights");

   end Register_Tests;

   function Name (T : Input_Stream_Fuzzer) return Message_String is
   begin

      return Format ("IBM_3270.Input_Stream.Fuzzers");

   end Name;

end IBM_3270.Input_Stream.Fuzzers;
