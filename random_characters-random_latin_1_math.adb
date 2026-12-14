with Ada.Text_IO;
with Unicode.Names.Mathematical_Operators;
with Buffer;
use type Buffer.Byte;
with Byte_Text_IO;

package body Random_Characters.Random_Latin_1_Math is

   subtype Symbol_Index is Buffer.Byte range 0 .. 6;

   Symbols : constant array (Symbol_Index) of Wide_Character := (
      Wide_Character'Val (
         Unicode.Names.Mathematical_Operators.Identical_To),
      Wide_Character'Val (
         Unicode.Names.Mathematical_Operators.Less_Than_Or_Equal_To),
      Wide_Character'Val (
         Unicode.Names.Mathematical_Operators.Greater_Than_Or_Equal_To),
      Wide_Character'Val (
         Unicode.Names.Mathematical_Operators.Not_Equal_To),
      Wide_Character'Val (
         Unicode.Names.Mathematical_Operators.Superset_Of),
      Wide_Character'Val (
         Unicode.Names.Mathematical_Operators.Logical_And),
      Wide_Character'Val (
         Unicode.Names.Mathematical_Operators.Logical_Or));

   function Random (Gen : Generator) return Wide_Character is
      B : Buffer.Byte;
      Index : Symbol_Index;
   begin

      B := R.Random (R.Generator (Gen));
      if B > 190 then
         Index := B - 191;
         --  Byte_Text_IO.Put (B - 191);
         --  Ada.Text_IO.New_Line;
         return Symbols (Index);
      elsif B > 94 then
         return Wide_Character'Val (B + 65);
      else
         return Wide_Character'Val (B + 32);
      end if;

   end Random;

   procedure Reset (
      Gen : Generator;
      Initiator : Integer) is
   begin

      R.Reset (R.Generator (Gen), Initiator);

   end Reset;

   procedure Reset (
      Gen : Generator) is
   begin

      R.Reset (R.Generator (Gen));

   end Reset;

end Random_Characters.Random_Latin_1_Math;
