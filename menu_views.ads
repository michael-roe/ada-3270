with Buffer;
with Buffer_Queues;
with Byte_Vectors;
with Code_Pages;
with Views;
with Paged_Views;
with JSON_Views;
with Lines;
with Highlighted_Lines;

package Menu_Views is

   Max_Items : constant := 6;

   type Label_Array is array (1 .. Max_Items) of Lines.Bounded_Wide_String;

   type Menu_View is new Paged_Views.Paged_View
     and JSON_Views.JSON_View with private;

   procedure To_Physical (
      V : Menu_View;
      Bytes_Out : in out Byte_Vectors.Vector;
      P : Code_Pages.Code_Page_Access);

   procedure From_Physical (
      V : in out Menu_View;
      Bytes_In : Byte_Vectors.Vector;
      P : Code_Pages.Code_Page_Access);

   procedure Update_AID (
      V : in out Menu_View;
      AID : Buffer.Byte);

   procedure Update_Cursor (
      V : in out Menu_View;
      X : Natural;
      Y : Natural);

   procedure Update_Field (
      V : in out Menu_View;
      X : Natural;
      Y : Natural;
      L : Lines.Bounded_Wide_String;
      H : Highlighted_Lines.Highlight_Array);

   function Get_AID (V : Menu_View) return Buffer.Byte;

   procedure Set_Title (
      V : in out Menu_View;
      L : Lines.Bounded_Wide_String);

   procedure Prev_Page (V : in out Menu_View);

   procedure Next_Page (V : in out Menu_View);

   procedure To_JSON (
      V   : Menu_View;
      TX2 : access Buffer_Queues.Queue);

   procedure Set_Label (
      V : in out Menu_View;
      N : Natural;
      L : Lines.Bounded_Wide_String);

   procedure Set_Intro (
      V : in out Menu_View;
      L : Lines.Bounded_Wide_String);

   function Get_Option (V : Menu_View) return Natural;

private

   type Menu_View is new Paged_Views.Paged_View
     and JSON_Views.JSON_View with record
      AID    : Buffer.Byte;
      Title  : Lines.Bounded_Wide_String;
      Intro  : Lines.Bounded_Wide_String;
      Labels : Label_Array;
      Last_Item : Natural := 1;
      Option : Natural;
   end record;

end Menu_Views;
