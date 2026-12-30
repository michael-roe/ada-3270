with Lines;
with IBM_3270_Orders;

package Highlighted_Lines is

   type Highlight_Array is
      array (1 .. Lines.Max_Length) of IBM_3270_Orders.Highlighting;

   type Color_Array is
      array (1 .. Lines.Max_Length) of IBM_3270_Orders.Color;

   type Highlighted_Line is record
      Text : Lines.Bounded_Wide_String;
      Highlights : Highlight_Array;
   end record;

end Highlighted_Lines;
