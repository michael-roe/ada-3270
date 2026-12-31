with AUnit.Assertions; use AUnit.Assertions;
with Ada.Containers; use type Ada.Containers.Count_Type;
with Ada.Text_IO;
with Ada.Integer_Text_IO;
with Ada.Wide_Text_IO;
with Lines;
use type Lines.Bounded_Wide_String;
with Byte_Vectors;
with Line_Vectors;
with IBM_3270;
with IBM_3270_Orders;
with IBM_3270.Output_Stream;
with Buffer; use type Buffer.Byte;
with Code_Page_500;

package body Text_Views.Tests is

   procedure Update_Field (X : Natural; Y : Natural);

   P500 : aliased Code_Page_500.Page_500;

   First_Field : Boolean;

   Cursor_X : Natural;

   Cursor_Y : Natural;

   procedure Update_Field (X : Natural; Y : Natural) is
   begin

      if First_Field then
         Cursor_X := X;
         Cursor_Y := Y;
         First_Field := False;
      --   Ada.Text_IO.Put ("(");
      --   Ada.Integer_Text_IO.Put (X);
      --   Ada.Text_IO.Put (",");
      --   Ada.Integer_Text_IO.Put (Y);
      --   Ada.Text_IO.Put (")");
      --   Ada.Text_IO.New_Line;
      end if;

   end Update_Field;

   procedure Parse is new IBM_3270.Output_Stream.Parse (
      Update_Field => Update_Field);

   procedure Test_Short_Read (T : in out Test_Cases.Test_Case'Class) is
      V : Text_View;
      Bytes_Out : Byte_Vectors.Vector;
      Bytes_In : Byte_Vectors.Vector;
   begin

      V.To_Physical (Bytes_Out, P500'Access);

      First_Field := True;
      Parse (Bytes_Out);

      Bytes_In.Append (IBM_3270.AID_PA1);

      V.From_Physical (Bytes_In, P500'Access);

      Assert (V.Get_AID = IBM_3270.AID_PA1, "AID should be PA1");

   end Test_Short_Read;

   procedure Test_Enter (T : in out Test_Cases.Test_Case'Class) is
      V : Text_View;
      Bytes_Out : Byte_Vectors.Vector;
      Bytes_In : Byte_Vectors.Vector;
      HL : Highlighted_Lines.Highlighted_Line;
   begin

      Lines.Set_Bounded_Wide_String (HL.Text, "Blank line");
      for J in 1 .. Lines.Max_Length loop
         HL.Highlights (J) := IBM_3270_Orders.Default_Highlighted;
      end loop;
      Highlighted_Vectors.Append (V.Text, HL);

      V.To_Physical (Bytes_Out, P500'Access);

      First_Field := True;
      Parse (Bytes_Out);

      Bytes_In.Append (IBM_3270.AID_Enter);
      IBM_3270_Orders.Append_Buffer_Address (Bytes_In, 0, 0);
      --  Bytes_In.Append (16#40#);
      --  Bytes_In.Append (16#40#);
      IBM_3270_Orders.Set_Buffer_Address (Bytes_In, Cursor_X + 1, Cursor_Y);
      P500.Append (Bytes_In, "Hello World!");

      V.From_Physical (Bytes_In, P500'Access);

      Lines.Set_Bounded_Wide_String (HL.Text, "Hello World!");
      Assert (V.Text.Element (V.Text.First_Index).Text = HL.Text,
         "Text should be Hello World!");

   end Test_Enter;

   procedure Test_Highlights (T : in out Test_Cases.Test_Case'Class) is
      V : Text_View;
      Bytes_Out : Byte_Vectors.Vector;
      Bytes_In : Byte_Vectors.Vector;
      HL : Highlighted_Lines.Highlighted_Line;
   begin

      Lines.Set_Bounded_Wide_String (HL.Text, "Blank line");
      for J in 1 .. Lines.Max_Length loop
         HL.Highlights (J) := IBM_3270_Orders.Default_Highlighted;
      end loop;
      Highlighted_Vectors.Append (V.Text, HL);

      V.To_Physical (Bytes_Out, P500'Access);

      First_Field := True;
      Parse (Bytes_Out);

      Bytes_In.Append (IBM_3270.AID_Enter);
      IBM_3270_Orders.Append_Buffer_Address (Bytes_In, 0, 0);
      IBM_3270_Orders.Set_Buffer_Address (Bytes_In, Cursor_X + 1, Cursor_Y);
      IBM_3270_Orders.Set_Highlighting (
         Bytes_In,
         IBM_3270_Orders.Underscore_Highlighted);
      P500.Append (Bytes_In, "Hello World!");
      IBM_3270_Orders.Set_Highlighting (
         Bytes_In,
         IBM_3270_Orders.Default_Highlighted);

      V.From_Physical (Bytes_In, P500'Access);

      Lines.Set_Bounded_Wide_String (HL.Text, "Hello World!");
      Assert (V.Text.Element (V.Text.First_Index).Text = HL.Text,
         "Text should be Hello World!");

   end Test_Highlights;

   procedure Register_Tests (T : in out Text_View_Test) is
      use AUnit.Test_Cases.Registration;
   begin

      Register_Routine (T, Test_Short_Read'Access,
         "Test_Short_Read");

      Register_Routine (T, Test_Enter'Access,
         "Test_Enter");

      Register_Routine (T, Test_Highlights'Access,
         "Test_Highlights");

   end Register_Tests;

   function Name (T : Text_View_Test) return Message_String is
   begin
      return Format ("Text_Views_Tests");
   end Name;

end Text_Views.Tests;
