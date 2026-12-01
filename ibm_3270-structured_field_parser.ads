with Byte_Vectors;
with IBM_3270_Orders;
with IBM_3270.Drivers;

package IBM_3270.Structured_Field_Parser is

   procedure Parse (
      D : in out IBM_3270.Drivers.Driver'Class;
      Bytes_In : Byte_Vectors.Vector);

end IBM_3270.Structured_Field_Parser;
