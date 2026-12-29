with AUnit.Assertions; use AUnit.Assertions;
with Ada.Text_IO;
with Ada.Integer_Text_IO;
with Byte_Text_IO;
with Byte_Vectors;
with IBM_3270_Orders;
with IBM_3270.Structured_Field_Parser;
with IBM_3270.Drivers;

package body IBM_3270.Structured_Field_Parser.Tests is

   type Test_Driver is new IBM_3270.Drivers.Driver with record
      Highlights  : IBM_3270_Orders.Highlighting_Array;
      Colors      : IBM_3270_Orders.Color_Array;
      Reply_Modes : IBM_3270_Orders.Reply_Mode_Array;
   end record;

   procedure Update_Code_Page (
     D         : in out Test_Driver;
     Code_Page : Integer;
     Local_Id  : Buffer.Byte);

   procedure Update_Color (
      D : in out Test_Driver;
      Color : IBM_3270_Orders.Color);

   procedure Update_Highlighting (
      D : in out Test_Driver;
      Highlighting : IBM_3270_Orders.Highlighting);

   procedure Update_Reply_Mode (
      D : in out Test_Driver;
      Reply_Mode : IBM_3270_Orders.Reply_Mode);

   Read_Partition_Reply : array (Integer range 0 .. 179)
      of Buffer.Byte := (
16#88#, 16#0#, 16#E#, 16#81#, 16#80#, 16#80#, 16#81#, 16#84#,
16#85#, 16#86#, 16#87#, 16#88#, 16#95#, 16#A1#, 16#A6#, 16#0#,
16#17#, 16#81#, 16#81#, 16#1#, 16#0#, 16#0#, 16#50#, 16#0#,
16#2B#, 16#1#, 16#0#, 16#A#, 16#2#, 16#E5#, 16#0#, 16#2#,
16#0#, 16#6F#, 16#9#, 16#C#, 16#D#, 16#70#, 16#0#, 16#8#,
16#81#, 16#84#, 16#0#, 16#D#, 16#70#, 16#0#, 16#0#, 16#1B#,
16#81#, 16#85#, 16#82#, 16#0#, 16#9#, 16#C#, 16#0#, 16#0#,
16#0#, 16#0#, 16#7#, 16#0#, 16#10#, 16#0#, 16#2#, 16#B9#,
16#1#, 16#F4#, 16#1#, 16#0#, 16#F1#, 16#3#, 16#C3#, 16#1#,
16#36#, 16#0#, 16#26#, 16#81#, 16#86#, 16#0#, 16#10#, 16#0#,
16#F4#, 16#F1#, 16#F1#, 16#F2#, 16#F2#, 16#F3#, 16#F3#, 16#F4#,
16#F4#, 16#F5#, 16#F5#, 16#F6#, 16#F6#, 16#F7#, 16#F7#, 16#F8#,
16#F8#, 16#F9#, 16#F9#, 16#FA#, 16#FA#, 16#FB#, 16#FB#, 16#FC#,
16#FC#, 16#FD#, 16#FD#, 16#FE#, 16#FE#, 16#FF#, 16#FF#, 16#0#,
16#F#, 16#81#, 16#87#, 16#5#, 16#0#, 16#F0#, 16#F1#, 16#F1#,
16#F2#, 16#F2#, 16#F4#, 16#F4#, 16#F8#, 16#F8#, 16#0#, 16#7#,
16#81#, 16#88#, 16#0#, 16#1#, 16#2#, 16#0#, 16#C#, 16#81#,
16#95#, 16#0#, 16#0#, 16#40#, 16#0#, 16#40#, 16#0#, 16#1#,
16#1#, 16#0#, 16#12#, 16#81#, 16#A1#, 16#0#, 16#0#, 16#0#,
16#0#, 16#0#, 16#0#, 16#0#, 16#0#, 16#6#, 16#A7#, 16#F3#,
16#F2#, 16#F7#, 16#F0#, 16#0#, 16#11#, 16#81#, 16#A6#, 16#0#,
16#0#, 16#B#, 16#1#, 16#0#, 16#0#, 16#50#, 16#0#, 16#18#,
16#0#, 16#50#, 16#0#, 16#2B#);

   Has_Page_500 : Boolean;

   Has_Page_310 : Boolean;

   procedure Update_Code_Page (
      D         : in out Test_Driver;
      Code_Page : Integer;
      Local_Id  : Buffer.Byte) is
   begin

      if Local_Id = 16#F1# and Code_Page = 310 then
         Has_Page_310 := True;
      elsif Local_Id = 0 and Code_Page = 500 then
         Has_Page_500 := True;
      end if;

   end Update_Code_Page;

   procedure Update_Color (
      D : in out Test_Driver;
      Color : IBM_3270_Orders.Color) is
   begin

      D.Colors (Color) := True;

   end Update_Color;

   procedure Update_Highlighting (
      D : in out Test_Driver;
      Highlighting : IBM_3270_Orders.Highlighting) is
   begin

      --  Ada.Text_IO.Put_Line (
      --     IBM_3270_Orders.Highlighting'Image (Highlighting));

      D.Highlights (Highlighting) := True;

   end Update_Highlighting;

   procedure Update_Reply_Mode (
      D : in out Test_Driver;
      Reply_Mode : IBM_3270_Orders.Reply_Mode) is
   begin

      D.Reply_Modes (Reply_Mode) := True;

   end Update_Reply_Mode;

   TD : aliased Test_Driver;

   procedure Test_Code_Page (T : in out Test_Cases.Test_Case'Class) is
      Bytes_In : Byte_Vectors.Vector;
   begin

      for J in Read_Partition_Reply'Range loop
         Bytes_In.Append (Read_Partition_Reply (J));
      end loop;

      Has_Page_310 := False;
      Has_Page_500 := False;

      for J in IBM_3270_Orders.Color loop
         TD.Colors (J) := False;
      end loop;

      for J in IBM_3270_Orders.Highlighting loop
         TD.Highlights (J) := False;
      end loop;

      for J in IBM_3270_Orders.Reply_Mode loop
         TD.Reply_Modes (J) := False;
      end loop;

      IBM_3270.Structured_Field_Parser.Parse (TD, Bytes_In);

      Assert (Has_Page_310, "Code Page 310 not reported");
      Assert (Has_Page_500, "Code Page 500 not reported");

      Assert (TD.Colors (IBM_3270_Orders.Blue),
         "Color Blue not supported");

      Assert (TD.Reply_Modes (IBM_3270_Orders.Field_Mode),
         "Field Mode not supported");
      Assert (TD.Reply_Modes (IBM_3270_Orders.Extended_Mode),
         "Extended Mode not supported");
      Assert (TD.Reply_Modes (IBM_3270_Orders.Character_Mode),
         "Character Mode not supported");

   end Test_Code_Page;

   procedure Register_Tests (T : in out SF_Parser_Test) is
      use AUnit.Test_Cases.Registration;
   begin

      Register_Routine (T, Test_Code_Page'Access,
         "Test_Code_Page");

   end Register_Tests;

   function Name (T : SF_Parser_Test) return Message_String is
   begin

      return Format ("IBM_3270.Structured_Field_Parser.Tests");

   end Name;

end IBM_3270.Structured_Field_Parser.Tests;
