report 50505 "Pedidos Por Proveedores"
{
    DefaultLayout = RDLC;
    RDLCLayout = './PedidosPorProveedores.rdlc';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    Caption = 'Pedidos por Proveedor';
    PreviewMode = PrintLayout;


    dataset
    {
        dataitem(Vendor; Vendor)
        {
            RequestFilterFields = "No.", "Date Filter";

            column(No_Vendor; "No.")
            {
            }
            column(Name_Vendor; Name)
            {
            }
            column(FiltroFecha; FiltroFecha)
            {

            }
            column(LblFechaPedido; LblFechaPedido) { }
            column(LblFechaRegistro; LblFechaRegistro) { }
            column(LblImporte; LblImporte) { }
            column(LblNoDocumento; LblNoDocumento) { }
            column(LblPedidos; LblPedidos) { }
            column(LblPedidosPorAlbaranes; LblPedidosPorAlbaranes) { }
            column(LblProveedor; LblProveedor) { }
            column(LblTotalPedidos; LblTotalPedidos) { }
            column(LblTotalPedidosporAlbaranes; LblTotalPedidosporAlbaranes) { }
            column(Logo; CompanyInformacion.Picture) { }
            column(LblTotalesProveedore; LblTotalesProveedore) { }
            column(MostrarDetalle; MostrarDetalle) { }

            dataitem(AlbaranCompra; "Purch. Rcpt. Header")
            {

                DataItemLinkReference = Vendor;
                DataItemTableView = sorting("Posting Date", "Buy-from Vendor No.") where("Order No." = filter(<> ''));
                DataItemLink = "Buy-from Vendor No." = field("No.");

                //RequestFilterFields = "Order Date", "Buy-from Vendor No.", "Posting Date";
                column(No_AlbaranCompra; "No.")
                {
                }

                column(No_AlbaranCompraCaption; AlbaranCompra.FieldCaption("No."))
                {
                }

                column(BuyfromVendorNo_AlbaranCompra; "Buy-from Vendor No.")
                {

                }

                column(BuyfromVendorNo_AlbaranCompraCaption; AlbaranCompra.FieldCaption("Buy-from Vendor No."))
                {

                }
                column(BuyfromVendorName_AlbaranCompra; "Buy-from Vendor Name")
                {
                }
                column(BuyfromVendorName_AlbaranCompraCaption; AlbaranCompra.FieldCaption("Buy-from Vendor Name"))
                {
                }
                column(OrderDate_AlbaranCompra; "Order Date")
                {
                }
                column(OrderDate_AlbaranCompraCaption; AlbaranCompra.FieldCaption("Order Date"))
                {
                }
                column(PostingDate_AlbaranCompra; "Posting Date")
                {
                }
                column(PostingDate_AlbaranCompraCaption; AlbaranCompra.FieldCaption("Posting Date"))
                {
                }

                column(OrderNo_AlbaranCompra; "Order No.")
                {
                }
                column(OrderNo_AlbaranCompraCaption; AlbaranCompra.FieldCaption("Order No."))
                {
                }
                // column(Total1; PurchShippLine.Quantity * PurchShippLine."Unit Cost (LCY)") { }
                column(total; total) { }
                //albaran compra
                trigger OnPreDataItem()
                var

                begin
                    if Vendor.GetFilter("Date Filter") <> '' then begin
                        // AlbaranCompra.CopyFilter("Posting Date", Vendor."Date Filter");
                        AlbaranCompra.SetFilter("Posting Date", FiltroFecha);

                    end;

                end;

                trigger OnAfterGetRecord()
                begin
                    CalculoAlbaran(AlbaranCompra);
                end;
            }

            dataitem(PedidoCompra; "Purchase Header")
            {
                DataItemLinkReference = Vendor;
                DataItemTableView = sorting("Document Date", "Buy-from Vendor No.") where("Document Type" = filter(order));
                DataItemLink = "Buy-from Vendor No." = field("No.");

                column(No_PedidoCompra; PedidoCompra."No.")
                {
                }
                column(No_PedidoCompraCaption; PedidoCompra.FieldCaption("No."))
                {
                }
                column(BuyfromVendorNo_PedidoCompra; "Buy-from Vendor No.")
                {
                }
                column(BuyfromVendorNo_PedidoCompraCaption; PedidoCompra.FieldCaption("Buy-from Vendor No."))
                {
                }
                column(BuyfromVendorName_PedidoCompra; "Buy-from Vendor Name")
                {
                }
                column(BuyfromVendorName_PedidoCompraCaption; PedidoCompra.FieldCaption("Buy-from Vendor Name"))
                {
                }
                column(OrderDate_PedidoCompra; "Order Date")
                {
                }
                column(OrderDate_PedidoCompraCaption; PedidoCompra.FieldCaption("Order Date"))
                {
                }
                column(PostingDate_PedidoCompra; "Posting Date")
                {
                }
                column(PostingDate_PedidoCompraCaption; PedidoCompra.FieldCaption("Posting Date"))
                {
                }
                column(Amount_PedidoCompraCaption; PedidoCompra.FieldCaption(Amount))
                {
                }
                column(Amount_PedidoCompra; Amount)
                {
                }


                trigger OnPreDataItem()
                var

                begin
                    if Vendor.GetFilter("Date Filter") <> '' then begin
                        //PedidoCompra.CopyFilter("Posting Date", Vendor."Date Filter");
                        PedidoCompra.SetFilter("Posting Date", FiltroFecha);
                    end;

                end;

                ///pedido compra
                trigger OnAfterGetRecord()

                begin
                    PedidoCompra.CalcFields(PedidoCompra.Amount);
                end;




            }
            //dataitem vendor
            trigger OnPreDataItem()
            begin
                FiltroFecha := Vendor.GetFilter(Vendor."Date Filter");

                CompanyInformacion.get();
                CompanyInformacion.CalcFields(Picture);
            end;
        }


    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Opciones)
                {
                    field("Mostra Detalle"; MostrarDetalle)
                    {
                        ApplicationArea = All;

                    }
                }
            }
        }


    }



    procedure CalculoAlbaran(pAlbaran: Record "Purch. Rcpt. Header")
    begin
        total := 0;
        PurchShippLine.SetRange("Document No.", pAlbaran."No.");
        if PurchShippLine.FindFirst() then begin
            repeat
                total := total + (PurchShippLine.Quantity * PurchShippLine."Unit Cost (LCY)");

            until PurchShippLine.Next() = 0;
        end;
    end;

    var
        myInt: Integer;
        PurchShippLine: Record "Purch. Rcpt. Line";
        PurchShippHeader: Record "Purch. Rcpt. Header";
        total: Decimal;
        PedidoPorProveedorLbl: Label 'Pedidos por Proveedor';
        CompanyInformacion: Record "Company Information";

        FiltroFecha: Text;
        LblPedidosPorAlbaranes: Label 'Pedidos por Albaranes';
        LblPedidos: Label 'Pedidos';
        LblTotalPedidosporAlbaranes: Label 'Total Pedidos en Albaranes';
        LblTotalPedidos: Label 'Total Pedidos';
        LblNoDocumento: Label 'No.Documentos';
        LblProveedor: Label 'Proveedor';
        LblFechaPedido: Label 'Fecha Pedido';
        LblFechaRegistro: Label 'Fecha Registro';
        LblImporte: Label 'Importe';
        LblTotalesProveedore: Label 'Totales';

        MostrarDetalle: Boolean;
}