enum 50504 "Tipo Linea Proyecto"
{
    Extensible = true;

    value(0; " ") { Caption = ' '; }
    value(1; Coste)
    {
        //General lineas en el diario de proyectos
        Caption = 'Coste';
    }
    value(2; Factura)
    {
        //General lineas de planificacion para las facturas de venta.
        Caption = 'Factura';

    }
}