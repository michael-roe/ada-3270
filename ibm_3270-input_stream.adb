with Ada.Text_IO;
with Ada.Wide_Text_IO;
with Ada.Strings;
with Byte_Text_IO;
with Code_Page_500;
with Code_Page_310;
with IBM_3270;
with IBM_3270_Orders;
with Buffer;
use type Buffer.Byte;
with Lines;
with Highlighted_Lines;
with Views;

package body IBM_3270.Input_Stream is

   P : Code_Page_500.Page_500;

   procedure Parse (
      V : in out Views.View'Class;
      P : Code_Pages.Code_Page_Access;
      Bytes_In : Byte_Vectors.Vector) is
      L : Lines.Bounded_Wide_String;
      To_Do : Natural;
      Index : Natural;
      X : Natural;
      Y : Natural;
      First_Field : Boolean;
      Attribute_Count : Natural;
      Highlight_Mode : IBM_3270_Orders.Highlighting;
      Foreground_Color : IBM_3270_Orders.Color;
      Symbol_Set : Buffer.Byte;
      H : Highlighted_Lines.Highlight_Array;
      FG : Highlighted_Lines.Color_Array;
      C : Wide_Character;
   begin
      To_Do := Bytes_In.Last_Index - Bytes_In.First_Index + 1;
      Index := Bytes_In.First_Index;
      First_Field := True;
      X := 0;
      Y := 0;

      if To_Do >= 1 then
         Views.Update_AID (V, Bytes_In.Element (Index));
      else
         Views.Update_AID (V, 0);
      end if;

      if To_Do >= 3 then

         IBM_3270_Orders.To_Buffer_Address (
            Bytes_In.Element (Index + 1),
            Bytes_In.Element (Index + 2),
            X,
            Y);

         Views.Update_Cursor (V, X, Y);

         --
         --  Skip over the Attention ID and the cursor address
         --
         To_Do := To_Do - 3;
         Index := Index + 3;

         Lines.Set_Bounded_Wide_String (L, "");
         for J in 1 .. Lines.Max_Length loop
            H (J) := IBM_3270_Orders.Default_Highlighted;
         end loop;

         while To_Do /= 0 loop
            case Bytes_In.Element (Index) is
               when IBM_3270.Set_Buffer_Address =>
                  if not First_Field then
                     Lines.Trim (L, Ada.Strings.Right);
                     Views.Update_Field (V, X, Y, L, H);
                     Lines.Set_Bounded_Wide_String (L, "");
                     for J in 1 .. Lines.Max_Length loop
                        H (J) :=
                           IBM_3270_Orders.Default_Highlighted;
                     end loop;
                  end if;
                  if To_Do >= 3 then
                     IBM_3270_Orders.To_Buffer_Address (
                        Bytes_In.Element (Index + 1),
                        Bytes_In.Element (Index + 2),
                        X,
                        Y);
                     Highlight_Mode :=
                        IBM_3270_Orders.Default_Highlighted;
                     Foreground_Color :=
                        IBM_3270_Orders.Default_Color;
                     Symbol_Set := 0;
                     To_Do := To_Do - 3;
                     Index := Index + 3;
                     First_Field := False;
                  else
                     To_Do := 0;
                  end if;
               when IBM_3270.Graphic_Escape =>
                  if To_Do >= 2 then
                     Lines.Append (
                        L,
                        Code_Page_310.To_Wide_Character (
                           Bytes_In.Element (Index + 1)),
                           Ada.Strings.Right);
                     To_Do := To_Do - 2;
                     Index := Index + 2;
                  else
                     To_Do := 0;
                  end if;
               when IBM_3270.Duplicate =>
                  To_Do := To_Do - 1;
                  Index := Index + 1;
               when IBM_3270.Field_Mark =>
                  To_Do := To_Do - 1;
                  Index := Index + 1;
               when IBM_3270.Start_Field_Extended =>
                  --  Ada.Text_IO.Put_Line (
                  --     "Input_Stream: Start Field Extended");
                  if To_Do >= 2 then
                     Attribute_Count := Natural (Bytes_In.Element (Index + 1));
                     if To_Do >= 2 + 2 * Attribute_Count then
                        for J in 0 .. Attribute_Count - 1 loop
                           case Bytes_In.Element (Index + 2 * J + 2) is
                              when IBM_3270.Attribute_Basic =>
                                 --  Ada.Text_IO.Put_Line ("Basic");
                                 null;
                              when IBM_3270.Attribute_Highlight =>
                                 --  Ada.Text_IO.Put_Line ("Highlight");
                                 null;
                              when IBM_3270.Attribute_Foreground_Color =>
                                 --  Ada.Text_IO.Put_Line ("Foreground Color");
                                 null;
                              when IBM_3270.Attribute_Background_Color =>
                                 --  Ada.Text_IO.Put_Line ("Background Color");
                                 null;
                              when IBM_3270.Attribute_Validation =>
                                 --  Ada.Text_IO.Put_Line ("Validation");
                                 null;
                              when others =>
                                 --  Byte_Text_IO.Put (Bytes_In.Element (
                                 --     Index + 2 * J + 2), Base => 16);
                                 --  Ada.Text_IO.New_Line;
                                 null;
                           end case;
                        end loop;
                        To_Do := To_Do - (2 + 2 * Attribute_Count);
                        Index := Index + 2 + 2 * Attribute_Count;
                     else
                        To_Do := 0;
                     end if;
                  else
                     To_Do := 0;
                  end if;
               when IBM_3270.Set_Attribute =>
                  if To_Do >= 3 then
                     if Bytes_In.Element (Index + 1) =
                        IBM_3270.Attribute_Highlight
                     then
                        case Bytes_In.Element (Index + 2) is
                           when 0 =>
                              --  Ada.Text_IO.Put_Line
                              --     ("Default Highlighting");
                              Highlight_Mode :=
                                 IBM_3270_Orders.Default_Highlighted;
                           when 16#f0# =>
                              --  Ada.Text_IO.Put_Line
                              --     ("No Highlighting");
                              Highlight_Mode :=
                                 IBM_3270_Orders.Not_Highlighted;
                           when IBM_3270.Highlight_Blink =>
                              Highlight_Mode :=
                                 IBM_3270_Orders.Blink_Highlighted;
                           when IBM_3270.Highlight_Reverse_Video =>
                              --  Ada.Text_IO.Put_Line ("Reverse Video");
                              Highlight_Mode :=
                                 IBM_3270_Orders.Reverse_Video_Highlighted;
                           when IBM_3270.Highlight_Underscore =>
                              --  Ada.Text_IO.Put_Line ("Underscore");
                              Highlight_Mode :=
                                 IBM_3270_Orders.Underscore_Highlighted;
                           when IBM_3270.Highlight_Intensity =>
                              Highlight_Mode :=
                                 IBM_3270_Orders.Intensity_Highlighted;
                           when others =>
                              Highlight_Mode :=
                                 IBM_3270_Orders.Not_Highlighted;
                        end case;
                     elsif Bytes_In.Element (Index + 1) =
                        IBM_3270.Attribute_Foreground_Color
                     then
                        case Bytes_In.Element (Index + 2) is
                           when 0 =>
                              Foreground_Color :=
                                 IBM_3270_Orders.Default_Color;
                           when 16#f0# =>
                              Foreground_Color :=
                                 IBM_3270_Orders.Neutral_Background;
                           when IBM_3270.Color_Blue =>
                              Foreground_Color :=
                                 IBM_3270_Orders.Blue;
                           when IBM_3270.Color_Red =>
                              Foreground_Color :=
                                 IBM_3270_Orders.Red;
                           when IBM_3270.Color_Magenta =>
                              Foreground_Color :=
                                 IBM_3270_Orders.Magenta;
                           when IBM_3270.Color_Green =>
                              Foreground_Color :=
                                 IBM_3270_Orders.Green;
                           when IBM_3270.Color_Cyan =>
                              Foreground_Color :=
                                 IBM_3270_Orders.Cyan;
                           when IBM_3270.Color_Yellow =>
                              Foreground_Color :=
                                 IBM_3270_Orders.Yellow;
                           when 16#f7# =>
                              Foreground_Color :=
                                 IBM_3270_Orders.Neutral_Foreground;
                           when others =>
                              Foreground_Color :=
                                 IBM_3270_Orders.Neutral_Foreground;
                        end case;
                     elsif Bytes_In.Element (Index + 1) =
                        IBM_3270.Attribute_Symbols
                     then
                        Symbol_Set :=
                           Bytes_In.Element (Index + 2);
                     end if;
                     To_Do := To_Do - 3;
                     Index := Index + 3;
                  else
                     To_Do := 0;
                  end if;
               when others =>
                  C := P.To_Wide_Character (Bytes_In.Element (Index));
                  if C < Wide_Character'Val (32) then
                     null;
                  elsif C > Wide_Character'Val (126) and
                     C < Wide_Character'Val (160)
                  then
                     null;
                  else
                     Lines.Append (
                        L,
                        C,
                        Ada.Strings.Right);
                     H (Lines.Length (L)) := Highlight_Mode;
                     FG (Lines.Length (L)) := Foreground_Color;
                  end if;
                  To_Do := To_Do - 1;
                  Index := Index + 1;
            end case;
         end loop;
         if not First_Field then
            Lines.Trim (L, Ada.Strings.Right);
            Views.Update_Field (V, X, Y, L, H);
         end if;
      end if;
   end Parse;

end IBM_3270.Input_Stream;
