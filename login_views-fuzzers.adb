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
with Random_Characters.Random_Latin_1_Math;

package body Login_Views.Fuzzers is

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

   procedure Fuzz_Printable (T : in out Test_Cases.Test_Case'Class) is
      V : Login_View;
      Bytes_Out : Byte_Vectors.Vector;
      Bytes_In : Byte_Vectors.Vector;
      L : Lines.Bounded_Wide_String;
      Password : Lines.Bounded_Wide_String;
      User_Id : Lines.Bounded_Wide_String;
      G : Random_Characters.Random_Latin_1_Math.Generator;
   begin

      Lines.Set_Bounded_Wide_String (L, "Login ");
      V.Set_Title (L);

      V.To_Physical (Bytes_Out, P500'Access);

      Field_Count := 0;
      Parse (Bytes_Out);

      Assert (Field_Count = 2, "Field_Count should be 2");

      Random_Characters.Random_Latin_1_Math.Reset (G);

      for J in 1 .. 200 loop

         Lines.Set_Bounded_Wide_String (User_Id, "");

         for K in 1 .. 8 loop
            Lines.Append (
               User_Id,
               Random_Characters.Random_Latin_1_Math.Random (G));
         end loop;

         Lines.Trim (User_Id, Ada.Strings.Right);

         Lines.Set_Bounded_Wide_String (Password, "");

         for K in 1 .. 6 loop
            Lines.Append (
               Password,
               Random_Characters.Random_Latin_1_Math.Random (G));
         end loop;

         Lines.Trim (Password, Ada.Strings.Right);

         Bytes_In.Clear;
         Bytes_In.Append (IBM_3270.AID_Enter);
         IBM_3270_Orders.Append_Buffer_Address (Bytes_In, 0, 0);
         IBM_3270_Orders.Set_Buffer_Address (Bytes_In,
            Cursor_X_1 + 1,
            Cursor_Y_1);
         P500.Append (Bytes_In, Lines.To_Wide_String (User_Id));
         IBM_3270_Orders.Set_Buffer_Address (Bytes_In,
            Cursor_X_2 + 1,
            Cursor_Y_2);
         P500.Append (Bytes_In, Lines.To_Wide_String (Password));

         V.From_Physical (Bytes_In, P500'Access);

         Assert (V.Get_User_Id = User_Id,
            "Incorrect user_id");

         Assert (V.Get_Password = Password,
            "Incorrect password");

      end loop;

   end Fuzz_Printable;

   procedure Register_Tests (T : in out Login_View_Fuzzer) is
      use AUnit.Test_Cases.Registration;
   begin

      Register_Routine (T, Fuzz_Printable'Access,
         "Fuzz_Printable");

   end Register_Tests;

   function Name (T : Login_View_Fuzzer) return Message_String is
   begin
      return Format ("Login_Views.Fuzzers");
   end Name;

end Login_Views.Fuzzers;
