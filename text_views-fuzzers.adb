with Ada.Text_IO;
with Ada.Wide_Text_IO;
with Ada.Integer_Text_IO;
with Ada.Containers; use type Ada.Containers.Count_Type;
with Ada.Strings;
with AUnit.Assertions; use AUnit.Assertions;
with Lines;
use type Lines.Bounded_Wide_String;
with Byte_Vectors;
with Line_Vectors;
with IBM_3270;
with IBM_3270_Orders;
with IBM_3270.Output_Stream;
with Code_Page_500;
with Buffer; use type Buffer.Byte;
with Random_Bytes;
with Random_Byte_Vectors;

package body Text_Views.Fuzzers is

   P500 : aliased Code_Page_500.Page_500;

   Field_Count : Natural;

   Cursor_X_1 : Natural;

   Cursor_Y_1 : Natural;

   Cursor_X_2 : Natural;

   Cursor_Y_2 : Natural;

   procedure Update_Field (X : Natural; Y : Natural);

   procedure Update_Field (X : Natural; Y : Natural) is
   begin

      if Field_Count = 0 then
         Cursor_X_1 := X;
         Cursor_Y_1 := Y;
      elsif Field_Count = 1 then
         Cursor_X_2 := X;
         Cursor_Y_2 := Y;
      end if;

      Field_Count := Field_Count + 1;

   end Update_Field;

   procedure Parse is new IBM_3270.Output_Stream.Parse (
      Update_Field => Update_Field);

   procedure Fuzz (T : in out Test_Cases.Test_Case'Class) is
      V : Text_View;
      Bytes_Out : Byte_Vectors.Vector;
      Bytes_In : Byte_Vectors.Vector;
      L : Lines.Bounded_Wide_String;
      Gen : Random_Bytes.Generator;
   begin

      V.To_Physical (Bytes_Out, P500'Access);

      Field_Count := 0;
      Parse (Bytes_Out);

      Random_Bytes.Reset (Gen);

      for J in 1 .. 200 loop

         Bytes_In.Clear;
         Bytes_In.Append (IBM_3270.AID_Enter);
         IBM_3270_Orders.Append_Buffer_Address (Bytes_In, 0, 0);
         IBM_3270_Orders.Set_Buffer_Address (Bytes_In,
            Cursor_X_1 + 1,
            Cursor_Y_1);
         Random_Byte_Vectors.Random (Bytes_In, Gen);
         V.From_Physical (Bytes_In, P500'Access);

      end loop;

   end Fuzz;

   procedure Register_Tests (T : in out Text_View_Fuzzer) is
      use AUnit.Test_Cases.Registration;
   begin

      Register_Routine (T, Fuzz'Access,
         "Fuzz");

   end Register_Tests;

   function Name (T : Text_View_Fuzzer) return Message_String is
   begin
      return Format ("Text_Views.Fuzzers");
   end Name;

end Text_Views.Fuzzers;
