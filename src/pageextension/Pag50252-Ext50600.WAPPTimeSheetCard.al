/// <summary>
/// PageExtension CardTimeSheet (ID 90100) extends Record WAPP TimeSheet Card.
/// </summary>
pageextension 50600 "WAPP_TimeSheet_Card" extends "WAPP TimeSheet Card" //50252 WAPP TimeSheet Card 50252 RADIAL
{
    layout
    {
        addlast(General)
        {

            field("Fines De Semana"; Rec."Fines De Semana")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Fines De Semana field.';
            }
            field(Festivos; Rec.Festivos)
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Festivos field.';
                Visible = false;
            }
        }
    }


    actions
    {
        // modify("Refresh Job planning")
        // {
        //     Visible = false;
        // }

        addlast(Processing)

        {


            action("Refresh Job planning 2.")
            {
                Caption = 'Actualizar planificación de proyectos';
                ApplicationArea = All;
                Image = Refresh;

                trigger OnAction()
                var
                    recTSLine: Record "WAPP TimeSheets Lines";
                    recResourceJobs: Record "WAPP Resource Jobs";
                    jobNo: Code[20];
                    jobTaskNo: Code[20];
                    jobHour: Decimal;
                    jobType: Code[20];
                    jobStartTime: Time;
                    jobEndTime: Time;
                    recResCapacity: Record "Res. Capacity Entry";
                    fromDate: Date;
                    untilDate: Date;
                    iterDate: Date;
                    iMonth: Integer;
                    iYear: Integer;
                    iWeekDay: Integer;
                    isHoliday: Boolean;
                    dHours: Decimal;
                    WorkTypeCod: Code[20];
                    controlProcesos: Codeunit EventosRadial;
                begin

                    //genera las líneas
                    Evaluate(iMonth, Format(Rec.Month).Split('-').Get(2));
                    Evaluate(iYear, Format(Rec.Month).Split('-').Get(1));
                    fromDate := DMY2Date(1, iMonth, iYear);
                    untilDate := CALCDATE('<CM>', fromDate);
                    iterDate := fromDate;
                    repeat

                        //obtiene el proyecto asignado en el día
                        jobNo := '';
                        jobTaskNo := '';
                        jobStartTime := 0T;
                        jobEndTime := 0T;
                        isHoliday := false;
                        recResourceJobs.Reset();
                        recResourceJobs.SetRange("Resource No.", Rec."Resource No.");
                        recResourceJobs.SetFilter("From Date", '..%1', iterDate);
                        recResourceJobs.SetFilter("Until Date", '%1..', iterDate);
                        if recResourceJobs.FindFirst() then begin
                            jobNo := recResourceJobs."Job No.";
                            jobTaskNo := recResourceJobs."Job Task No.";
                            jobHour := recResourceJobs.Hours;
                            jobType := recResourceJobs."Activity Code";
                            WorkTypeCod := recResourceJobs."Work Type Code";
                            jobStartTime := recResourceJobs."Start Time";
                            jobEndTime := recResourceJobs."End Time";
                        end;


                        // if rec.Festivos = false then
                        //     controlProcesos.DiasFestivos(iterDate, rec.Festivos);


                        //obtiene la capacidad del recurso para el día
                        dHours := 0;
                        recResCapacity.Reset();
                        recResCapacity.SetRange("Resource No.", Rec."Resource No.");
                        recResCapacity.SetRange("Date", iterDate);
                        if recResCapacity.Find('-') then
                            repeat
                                dHours += recResCapacity.Capacity;
                            until recResCapacity.Next = 0;

                        //comprueba si el día es festivo o sin carga
                        //iWeekDay := Date2DWY(iterDate, 1);
                        // if (iWeekDay = 6) or (iWeekDay = 7) then
                        //     isHoliday := true
                        // else
                        //     isHoliday := false;

                        isHoliday := controlProcesos.FestivoNACIONAL(iterDate);

                        recTSLine.Reset();
                        recTSLine.SetRange("TimeSheet No.", Rec."TimeSheet No.");
                        recTSLine.SetRange("Date", iterDate);
                        if recTSLine.FindFirst() then begin
                            recTSLine.Validate("Job No.", jobNo);
                            recTSLine.Validate("Job Task No.", jobTaskNo);
                            recTSLine.Validate("Work Type Code", WorkTypeCod);
                            recTSLine.Validate("Activity Code", jobType);

                            if (rec."Fines De Semana" = false) and (isHoliday = true) then begin
                                recTSLine.Validate("Hours", 0);
                                recTSLine.Validate("Start Time", 0T);
                                recTSLine.Validate("End Time", 0T);
                            end else begin
                                if jobHour = 0 then begin
                                    recTSLine.Validate("Hours", dHours);
                                end else
                                    recTSLine.Validate("Hours", jobHour);
                                recTSLine.Validate("Start Time", jobStartTime);
                                recTSLine.Validate("End Time", jobEndTime);
                            end;
                            recTSLine.Modify(true);
                        end
                        else begin
                            recTSLine.Init();
                            recTSLine.Validate("TimeSheet No.", Rec."TimeSheet No.");
                            recTSLine.Validate("Date", iterDate);
                            if (rec."Fines De Semana" = false) and (isHoliday = true) then begin
                                recTSLine.Validate("Hours", 0);
                                recTSLine.Validate("Start Time", 0T);
                                recTSLine.Validate("End Time", 0T);
                            end else begin
                                if jobHour = 0 then begin
                                    recTSLine.Validate("Hours", dHours);
                                end else
                                    recTSLine.Validate("Hours", jobHour);
                                recTSLine.Validate("Start Time", jobStartTime);
                                recTSLine.Validate("End Time", jobEndTime);
                            end;

                            recTSLine.Validate("Job No.", jobNo);
                            recTSLine.Validate("Job Task No.", jobTaskNo);
                            recTSLine.Validate(Holiday, isHoliday);
                            recTSLine.Validate("Resource No.", Rec."Resource No.");
                            recTSLine.Validate("Activity Code", jobType);
                            recTSLine.Validate("Work Type Code", WorkTypeCod);
                            recTSLine.Insert(true);
                        end;

                        iterDate := CALCDATE('1D', iterDate);
                    until iterDate > untilDate;
                end;
            }
            action("Crear Parte Mensual de Recursos")
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    EventosRadial: Codeunit EventosRadial;
                begin
                    EventosRadial.CrearPartesMensual();
                end;
            }

            action("Create Invoice by TimeSheet.")
            {
                ApplicationArea = All;
                //  Caption = 'Create Invoice by Resource';
                Caption = 'Crear factura para Recurso';
                Image = NewInvoice;
                Enabled = FacturacionBoolean;
                Visible = CosteBoolean;
                trigger OnAction()
                var
                    Lines: Record "WAPP TimeSheets Lines";
                    Text001: Label 'Nothing to invoice';
                //   ControldeProcesos: Codeunit ControlDeProcesos;
                begin

                    Lines.SetRange("TimeSheet No.", Rec."TimeSheet No.");
                    Lines.SetRange(Marked, true);
                    if Not Lines.FindFirst() Then Error(Text001);
                    // ControldeProcesos.Facturar(Lines);
                end;
            }

            action("Undo Invoice by TimeSheet.")
            {
                ApplicationArea = All;
                //   Caption = 'Undo Invoice by Resource';
                Caption = 'Deshacer factura de Recurso';
                Image = Undo;
                trigger OnAction()
                var
                    Lines: Record "WAPP TimeSheets Lines";
                    Text001: Label 'Nothing to invoice';
                //       ControldeProcesos: Codeunit ControlDeProcesos;
                begin

                    Lines.SetRange("TimeSheet No.", Rec."TimeSheet No.");
                    if Not Lines.FindFirst() Then Error(Text001);
                    //     ControldeProcesos.UndoFacturar(Lines);
                end;
            }
            action("Crear Diario proyectos")
            {
                ApplicationArea = all;
                Caption = 'Crear Diario de proyectos';
                Enabled = CosteBoolean;
                Visible = false;
                trigger OnAction()
                var
                    myInt: Integer;
                    ControldeProcesos: Codeunit EventosRadial;
                    Lines: Record "WAPP TimeSheets Lines";
                    Text001: Label 'Nothing to invoice';
                begin
                    Lines.SetRange("TimeSheet No.", Rec."TimeSheet No.");
                    if Not Lines.FindFirst() Then Error(Text001);
                    ControldeProcesos.CrearDiarioProyectos(Lines);
                end;
            }
            action(VacacionesRadial)
            {
                ApplicationArea = All;
                Image = Holiday;
                trigger OnAction()
                var
                //       Control: Codeunit ControlDeProcesos;
                begin
                    //     Control.vacas('', '');
                end;
            }
        }
        addlast(Category_Process)
        {
            group(Acciones)
            {

                actionref(CrearParteMensualdeRecursos_promoted; "Crear Parte Mensual de Recursos") { }
                actionref(RefreshJobplanning2_promoted; "Refresh Job planning 2.") { }
                actionref(CreateInvoicebyTimeSheet_promoted; "Create Invoice by TimeSheet.") { }
                actionref(UndoInvoicebyTimeSheet_promoted; "Undo Invoice by TimeSheet.") { }
                actionref(CrearDiarioproyectos_promoted; "Crear Diario proyectos") { }
                actionref(VacacionesRadial_promoted; VacacionesRadial) { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        ConfSetup.Get();
        case ConfSetup."Aplicar Tipo" of
            ConfSetup."Aplicar Tipo"::Coste:
                begin
                    CosteBoolean := true;
                    FacturacionBoolean := false;
                end;
            ConfSetup."Aplicar Tipo"::Factura:
                begin
                    CosteBoolean := false;
                    FacturacionBoolean := true;
                end;
        end;
    end;

    var
        ConfSetup: Record "Jobs Setup";
        CosteBoolean: Boolean;
        FacturacionBoolean: Boolean;


}
