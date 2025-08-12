tableextension 50600 WAPPTimeSheetsLines extends "WAPP TimeSheets Lines" //50252
{
    fields
    {
        field(50000; "Coste Aplicado"; Boolean)
        {
            DataClassification = ToBeClassified;
            Caption = 'Coste aplicado';
        }
        field(50001; Marked; Boolean)
        {
            DataClassification = ToBeClassified;
            Caption = 'Marcado';
        }

        // modify(Blocked)
        // {
        //     Description = 'd';
        //     BlankZero = false;

        //     trigger OnAfterValidate()
        //     begin


        //     end;

        // }
    }

    trigger OnModify()
    var
        lError: Label 'El parte %1 de la linea %2 esta bloqueado';
    begin
        IF Rec.Blocked = true then begin
            if rec.Blocked = xRec.Blocked then begin
                if (Rec.Blocked = rec.Blocked = true) then begin
                    Error(lError, rec."TimeSheet No.", Rec."Line No.");
                end;
            end;
        END;

    end;

    trigger OnDelete()
    var
        lError: Label 'El parte %1 de la linea %2 esta bloqueado no se puede borrar';
        //"WAPP TimeSheets Lines"
        WappTiemSheetsLines: Record "WAPP TimeSheets Lines";
    begin
        WappTiemSheetsLines.SetRange(WappTiemSheetsLines."Resource No.", rec."Resource No.");
        WappTiemSheetsLines.SetRange("Line No.", Rec."Line No.");
        WappTiemSheetsLines.SetRange("Job No.", Rec."Job No.");
        WappTiemSheetsLines.SetRange("Line No.", Rec."Line No.");
        if WappTiemSheetsLines.FindFirst() then begin
            if WappTiemSheetsLines.Blocked then begin
                Error(lError, WappTiemSheetsLines."TimeSheet No.", WappTiemSheetsLines."Line No.");
            end;
        end;

    end;

    trigger OnInsert()
    var
        recTSLine: Record "WAPP TimeSheets Lines";
        RecTsCab: Record "WAPP TimeSheets";
    begin

        RecTsCab.SetRange("TimeSheet No.", rec."TimeSheet No.");
        if RecTsCab.FindFirst() then
            rec."Resource No." := RecTsCab."Resource No.";
    end;



    var
        myInt: Integer;
}