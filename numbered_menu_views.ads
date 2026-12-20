with Buffer;
with Buffer_Queues;
with Byte_Vectors;
with Paged_Views;
with Code_Pages;
with JSON_Views;
with Lines;
with Highlighted_Lines;

package Numbered_Menu_Views is

   type Label_Array is array (1 .. 10) of Lines.Bounded_Wide_String;

   type Numbered_Menu_View is new Paged_Views.Paged_View
     and JSON_Views.JSON_View with private;

   procedure To_Physical (
      V : Numbered_Menu_View;
      Bytes_Out : in out Byte_Vectors.Vector;
      P : Code_Pages.Code_Page_Access);

   procedure From_Physical (
      V : in out Numbered_Menu_View;
      Bytes_In : Byte_Vectors.Vector;
      P : Code_Pages.Code_Page_Access);

   procedure Update_AID (
      V : in out Numbered_Menu_View;
      AID : Buffer.Byte);

   procedure Update_Cursor (
      V : in out Numbered_Menu_View;
      X : Natural;
      Y : Natural);

   procedure Update_Field (
      V : in out Numbered_Menu_View;
      X : Natural;
      Y : Natural;
      L : Lines.Bounded_Wide_String;
      H : Highlighted_Lines.Highlight_Array);

   function Get_AID (V : Numbered_Menu_View) return Buffer.Byte;

   procedure Set_Title (
      V : in out Numbered_Menu_View;
      L : Lines.Bounded_Wide_String);

   procedure Prev_Page (V : in out Numbered_Menu_View);

   procedure Next_Page (V : in out Numbered_Menu_View);

   procedure To_JSON (
      V   : Numbered_Menu_View;
      TX2 : access Buffer_Queues.Queue);

   procedure Set_Label (
      V : in out Numbered_Menu_View;
      N : Natural;
      L : Lines.Bounded_Wide_String);

   procedure Set_Intro (
      V : in out Numbered_Menu_View;
      L : Lines.Bounded_Wide_String);

   function Get_Option (V : Numbered_Menu_View) return Natural;

private

   type Numbered_Menu_View is new Paged_Views.Paged_View
     and JSON_Views.JSON_View with record
      AID : Buffer.Byte := 0;
      Title : Lines.Bounded_Wide_String;
      Intro : Lines.Bounded_Wide_String;
      Subtitle : Lines.Bounded_Wide_String;
      Option : Natural;
      Option_Labels : Label_Array;
   end record;

end Numbered_Menu_Views;
