with AUnit; use AUnit;
with AUnit.Test_Cases; use AUnit.Test_Cases;
with Views;
with Highlighted_Lines;

package IBM_3270.Input_Stream.Fuzzers is

   type Test_View is new Views.View with record
      Last_Highlights : Highlighted_Lines.Highlight_Array;
   end record;

   procedure To_Physical (
      V : Test_View;
      Bytes_Out : in out Byte_Vectors.Vector;
      P : Code_Pages.Code_Page_Access);

   procedure From_Physical (
      V : in out Test_View;
      Bytes_In : Byte_Vectors.Vector;
      P : Code_Pages.Code_Page_Access);

   procedure Update_AID (
      V : in out Test_View;
      AID : Buffer.Byte);

   procedure Update_Cursor (
      V : in out Test_View;
      X : Natural;
      Y : Natural);

   procedure Update_Field (
      V : in out Test_View;
      X : Natural;
      Y : Natural;
      L : Lines.Bounded_Wide_String;
      H : Highlighted_Lines.Highlight_Array);

   function Get_AID (V : Test_View) return Buffer.Byte;

   procedure Set_Title (
      V : in out Test_View;
      L : Lines.Bounded_Wide_String);

   type Input_Stream_Fuzzer is new Test_Cases.Test_Case with null record;

   procedure Register_Tests (T : in out Input_Stream_Fuzzer);

   function Name (T : Input_Stream_Fuzzer) return Message_String;

   procedure Fuzz_Parser (T : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Fuzz_Highlights (T : in out AUnit.Test_Cases.Test_Case'Class);

end IBM_3270.Input_Stream.Fuzzers;
