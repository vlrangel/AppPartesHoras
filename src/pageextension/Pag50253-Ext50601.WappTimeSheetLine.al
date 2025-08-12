pageextension 50601 WappTimeSheetLine extends "WAPP TimeSheet Lines" //50253
{
    layout
    {
        addlast(GroupName)
        {

            field(Marked; Rec.Marked)
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Marcado field.';
            }
            field(Holiday; Rec.Holiday)
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Festivo field.';
            }
        }

    }

    actions
    {
        addlast(Processing)
        {
            action("Mark Selected")
            {

                // Caption = 'Mark Selected', comment = 'ESP="Marcar Seleccion"';
                Caption = 'Marcar';
                ApplicationArea = All;
                Image = Select;
                trigger OnAction()
                var
                    TimeLines: Record "WAPP TimeSheets Lines";
                begin
                    CurrPage.SetSelectionFilter(TimeLines);
                    TimeLines.ModifyAll(Marked, true);
                end;

            }
            action("Un Mark Selected")
            {

                // Caption = 'Unmark Selected', comment = 'ESP="Desmarcar"';
                Caption = 'Desmarcar';
                ApplicationArea = All;
                Image = Select;
                trigger OnAction()
                var
                    TimeLines: Record "WAPP TimeSheets Lines";
                begin
                    CurrPage.SetSelectionFilter(TimeLines);
                    TimeLines.ModifyAll(Marked, false);
                end;

            }
            action("Blocked Selected")
            {
                ApplicationArea = All;
                Image = Lock;
                // Caption = 'Blocked Selected', comment = 'ESP="Bloquea la seleccion"';
                Caption = 'Bloquea la seleccion';
                trigger OnAction()
                var
                    TimeLines: Record "WAPP TimeSheets Lines";
                begin
                    CurrPage.SetSelectionFilter(TimeLines);
                    TimeLines.ModifyAll(Blocked, true);
                end;
            }
            action("UnBlocked Selected")
            {
                ApplicationArea = All;
                Image = ReOpen;
                //  Caption = 'UnBlocked Selected', comment = 'ESP="Desbloquear la seleccion"';
                Caption = 'Desbloquear la seleccion';
                trigger OnAction()
                var
                    TimeLines: Record "WAPP TimeSheets Lines";
                begin
                    CurrPage.SetSelectionFilter(TimeLines);
                    TimeLines.ModifyAll(Blocked, false);
                end;
            }

        }
    }

    var
        myInt: Integer;
}