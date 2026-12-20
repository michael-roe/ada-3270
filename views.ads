with Buffer;
with Byte_Vectors;
with Code_Pages;
with Lines;
with Highlighted_Lines;

package Views is

   type View is abstract tagged null record;

   procedure To_Physical (
      V : View;
      Bytes_Out : in out Byte_Vectors.Vector;
      P : Code_Pages.Code_Page_Access) is abstract;

   procedure From_Physical (
      V : in out View;
      Bytes_In : Byte_Vectors.Vector;
      P : Code_Pages.Code_Page_Access) is abstract;

   procedure Update_AID (
      V : in out View;
      AID : Buffer.Byte) is abstract;

   procedure Update_Cursor (
      V : in out View;
      X : Natural;
      Y : Natural) is abstract;

   procedure Update_Field (
      V : in out View;
      X : Natural;
      Y : Natural;
      L : Lines.Bounded_Wide_String;
      H : Highlighted_Lines.Highlight_Array) is abstract;

   function Get_AID (V : View) return Buffer.Byte is abstract;

   procedure Set_Title (
      V : in out View;
      L : Lines.Bounded_Wide_String) is abstract;

   type View_Access is access all View'Class;

end Views;
