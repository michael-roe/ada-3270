with Ada.Text_IO;
with Ada.Wide_Text_IO;
with Ada.Strings.UTF_Encoding;
with Ada.Strings.UTF_Encoding.Wide_Strings;
with Ada.Containers;
use type Ada.Containers.Count_Type;
with Ada.Characters.Latin_1;
with Byte_Text_IO;
with Code_Page_310;
with Code_Page_500;
with Box_Drawing;
with IBM_3270_Orders;
with IBM_3270.Input_Stream;
with Panel_Elements;

package body Split_Views is

   function Normal_Text return IBM_3270_Orders.Intensity renames
      IBM_3270_Orders.Normal_Text;

   LMH : array (1 .. 3) of Wide_Character := ('L', 'M', 'H');

   procedure To_Physical (
      V : Split_View;
      Bytes_Out : in out Byte_Vectors.Vector;
      P : Code_Pages.Code_Page_Access) is
      B : Byte_Vectors.Vector;
      Line_Number : Natural;
      Last_Page : Natural;
   begin

      Panel_Elements.Box_Top (0, P, Bytes_Out);

      Panel_Elements.Text_Line (1, P, V.Title, Bytes_Out);

      Panel_Elements.Horizontal_Rule (2, P, Bytes_Out);

      Panel_Elements.Left_Box_Side (3,
         P,
         Bytes_Out);

      if V.History.Length = 0 then
         Last_Page := 0;
      else
         Last_Page := (Natural (V.History.Length) - 1) / 16;
      end if;

      Panel_Elements.Right_Scroll_Up_Down (3,
         P,
         V.Page_Number /= 0,
         V.Page_Number < Last_Page,
         Bytes_Out);

      for J in 4 .. 19 loop
         Line_Number := J - 4 + 16 * V.Page_Number;
         if Line_Number <= V.History.Last_Index then
            Panel_Elements.Text_Line (J,
               P,
               V.History (Line_Number),
               Bytes_Out);
         else
            Panel_Elements.Box_Sides (J, P, Bytes_Out);
         end if;
      end loop;

      Panel_Elements.Horizontal_Rule (20, P, Bytes_Out);

      Panel_Elements.Left_Input_Label (21, P, V.Subtitle, Bytes_Out);

      Panel_Elements.Right_Selection (21, P,
         LMH (V.Option),
         Bytes_Out);

      for J in 22 .. 39 loop
         Panel_Elements.Input_Line (J,
            P,
            V.Edit (J - 22),
            J = 22,
            Bytes_Out);

      end loop;

      Panel_Elements.Horizontal_Rule (40, P, Bytes_Out);

      Code_Page_310.Append (Bytes_Out, Box_Drawing.Vertical);
      P.Append (Bytes_Out, " PF1=Help");
      P.Append (Bytes_Out, " PF3=Exit");
      P.Append (Bytes_Out, " PF7=Prev");
      P.Append (Bytes_Out, " PF8=Next");
      P.Append (Bytes_Out, " PF11=Undo");
      IBM_3270_Orders.Set_Buffer_Address (Bytes_Out, 79, 41);
      Code_Page_310.Append (Bytes_Out, Box_Drawing.Vertical);

      Panel_Elements.Box_Bottom (42, P, Bytes_Out);

   end To_Physical;

   procedure From_Physical (
      V : in out Split_View;
      Bytes_In : Byte_Vectors.Vector;
      P : Code_Pages.Code_Page_Access) is
   begin
      IBM_3270.Input_Stream.Parse (V, P, Bytes_In);
   end From_Physical;

   procedure Update_AID (
      V : in out Split_View;
      AID : Buffer.Byte) is
   begin

      V.AID := AID;

   end Update_AID;

   procedure Update_Cursor (
      V : in out Split_View;
      X : Natural;
      Y : Natural) is
   begin

      null;

   end Update_Cursor;

   procedure Update_Field (
      V : in out Split_View;
      X : Natural;
      Y : Natural;
      L : Lines.Bounded_Wide_String;
      H : Highlighted_Lines.Highlight_Array) is
   begin

      if Y = 21 then
         if X = 77 and Lines.Length (L) >= 1 then
            --  Ada.Text_IO.Put ("Updating tickbox");
            --  Ada.Text_IO.Put (Natural'Image (X));
            case Lines.Element (L, 1) is
               when 'L' =>
                  V.Option := 1;
               when 'M' =>
                  V.Option := 2;
               when 'H' =>
                  V.Option := 3;
               when others =>
                  null;
            end case;
         end if;
      elsif Y > 21 and Y < 40 then
         V.Edit (Y - 22) := L;
      end if;

   end Update_Field;

   function Get_AID (V : Split_View) return Buffer.Byte is
   begin

      return V.AID;

   end Get_AID;

   procedure Set_Title (
      V : in out Split_View;
      L : Lines.Bounded_Wide_String) is
   begin

      V.Title := L;

   end Set_Title;

   procedure Prev_Page (V : in out Split_View) is
   begin

      if V.Page_Number > 0 then
         V.Page_Number := V.Page_Number - 1;
      end if;

   end Prev_Page;

   procedure Next_Page (V : in out Split_View) is
   begin

      if V.Page_Number < Natural (V.History.Length / 16) then
         V.Page_Number := V.Page_Number + 1;
      end if;

   end Next_Page;

   function Get_Option (V : Split_View) return Natural is
   begin

      return V.Option;

   end Get_Option;

   type Paragraph_State is (At_Start, Nonblank_Line, Blank_Line);

   procedure To_JSON (
      V : Split_View;
      TX2 : access Buffer_Queues.Queue) is
      State : Paragraph_State;
      New_Line : String := "" & Character'Val (10);
   begin

      State := At_Start;

      TX2.Enqueue (Character'Pos ('"'));
      for J in V.Edit'Range loop
         if Lines.Length (V.Edit (J)) = 0 then
            if State /= At_Start then
               State := Blank_Line;
            end if;
         else
            if State = Blank_Line then
               TX2.Enqueue (Character'Pos ('\'));
               TX2.Enqueue (Character'Pos ('n'));
               TX2.Enqueue (Character'Pos ('\'));
               TX2.Enqueue (Character'Pos ('n'));
            elsif State = Nonblank_Line then
               TX2.Enqueue (Character'Pos (' '));
            end if;
            State := Nonblank_Line;
         end if;
         declare
            Encoded : Ada.Strings.UTF_Encoding.UTF_8_String :=
               Ada.Strings.UTF_Encoding.Wide_Strings.Encode (
                  Lines.To_Wide_String (V.Edit (J)));
         begin
            for J in Encoded'Range loop
               --
               --  Escaping quotes on the UTF-8 encoded version of the string
               --  is a bit inelegant, but works due to property of the
               --  UTF-8 encoding.
               --
               if Encoded (J) = '\' then
                  TX2.Enqueue (Character'Pos ('\'));
                  TX2.Enqueue (Character'Pos ('\'));
               elsif Encoded (J) = '"' then
                  TX2.Enqueue (Character'Pos ('\'));
                  TX2.Enqueue (Character'Pos ('"'));
               else
                  TX2.Enqueue (Character'Pos (Encoded (J)));
               end if;
            end loop;
         end;
      end loop;
      if State /= At_Start then
         null;
         TX2.Enqueue (Character'Pos ('\'));
         TX2.Enqueue (Character'Pos ('n'));
      end if;
      TX2.Enqueue (Character'Pos ('"'));

   end To_JSON;

   procedure Set_Subtitle (
      V : in out Split_View;
      L : Lines.Bounded_Wide_String) is
   begin

      V.Subtitle := L;

   end Set_Subtitle;

   procedure Edit_To_History (V : in out Split_View) is
      Last_Line : Natural;
      L : Lines.Bounded_Wide_String;
   begin

      Last_Line := V.Edit'Last;

      while Last_Line > V.Edit'First and
         Lines.Length (V.Edit (Last_Line)) = 0
      loop
         Last_Line := Last_Line - 1;
      end loop;

      for J in V.Edit'First .. Last_Line loop
         Line_Vectors.Append (V.History, V.Edit (J));
      end loop;

      for J in V.Edit'Range loop
         Lines.Set_Bounded_Wide_String (V.Edit (J), "");
      end loop;

   end Edit_To_History;

   procedure Put_Character (
      V : in out Split_View;
      C : Wide_Character) is
      L : Lines.Bounded_Wide_String;
      L2 : Lines.Bounded_Wide_String;
      Last_Space : Natural;
   begin

      if V.History.Length = 0 then
         Lines.Set_Bounded_Wide_String (L, "");
         Line_Vectors.Append (V.History, L);
      end if;

      if Lines.Length (V.History.Element (V.History.Last_Index)) > 75 then
         L := V.History.Element (V.History.Last_Index);
         Last_Space := Lines.Length (L);
         while (Last_Space > 0) and
            (Lines.Element (L, Last_Space) /= ' ')
         loop
            Last_Space := Last_Space - 1;
         end loop;
         if  Lines.Element (L, Last_Space) /= ' ' then
            --
            --  There's nowhere to break the line
            --
            Lines.Set_Bounded_Wide_String (L, "");
            Line_Vectors.Append (V.History, L);
         elsif Last_Space = Lines.Length (L) then
            --
            --  The line ends in a space
            --  (ought to trim it)
            --
            Lines.Set_Bounded_Wide_String (L, "");
            Line_Vectors.Append (V.History, L);
         else
            Lines.Bounded_Slice (L, L2, Last_Space + 1, Lines.Length (L));
            Lines.Head (L, Last_Space - 1, ' ');
            Line_Vectors.Replace_Element (V.History, V.History.Last_Index, L);
            Line_Vectors.Append (V.History, L2);
         end if;
      end if;

      --
      --  This is inefficient. There must be a better way to do it.
      --

      L := V.History.Element (V.History.Last_Index);
      Lines.Append (L, "" & C);
      Line_Vectors.Replace_Element (V.History, V.History.Last_Index, L);

   end Put_Character;

   procedure New_Line (V : in out Split_View) is
      L : Lines.Bounded_Wide_String;
   begin

      Lines.Set_Bounded_Wide_String (L, "");
      Line_Vectors.Append (V.History, L);

   end New_Line;

end Split_Views;
