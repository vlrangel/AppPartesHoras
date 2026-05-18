codeunit 50504 EventosRadial
{
    trigger OnRun()
    begin

    end;


    [EventSubscriber(ObjectType::Table, Database::"Job Journal Line", 'OnBeforeCheckResource', '', false, false)]
    procedure OnBeforeCheckResource(var JobJournalLine: Record "Job Journal Line"; Resource: Record Resource; var IsHandled: Boolean)
    var
        JobSetup: Record "Jobs Setup";
    begin
        JobSetup.Get();
        if JobSetup."Apply Not Standard" then begin
            Resource.CheckResourcePrivacyBlocked(false);
            Resource.TestField(Blocked, false);
            IsHandled := true;
        end;
    end;


    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Time Sheet Management", 'OnBeforeCheckJobJnlLine', '', false, false)]
    local procedure OnBeforeCheckJobJnlLineMyb(var JobJnlLine: Record "Job Journal Line"; var IsHandled: Boolean)
    var
        MaxAvailableQty: Decimal;
        Text004: Label 'cannot be greater than %1 %2.', Comment = '%1 - Quantity, %2 - Unit of measure. Example: Quantity cannot be greater than 8 HOUR.';
        JobSetup: Record "Jobs Setup";
    begin
        JobSetup.Get();
        if JobSetup."Apply Not Standard" then begin
            with JobJnlLine do begin
                TestField("Qty. per Unit of Measure");
                if not CheckTSLineDetailPostingMyB(
                     "Time Sheet No.",
                     "Time Sheet Line No.",
                     "Time Sheet Date",
                     Quantity,
                     "Qty. per Unit of Measure",
                     MaxAvailableQty)
                then begin
                    FieldError(Quantity, StrSubstNo(Text004, MaxAvailableQty, "Unit of Measure Code"));

                end else
                    IsHandled := true;
            end;
        end;
    end;


    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Time Sheet Management", 'OnBeforeCheckResJnlLine', '', false, false)]
    local procedure OnBeforeCheckResJnlLineMyb(ResJournalLine: Record "Res. Journal Line"; var IsHandled: Boolean)
    var
        MaxAvailableQty: Decimal;
        Text004: Label 'cannot be greater than %1 %2.', Comment = '%1 - Quantity, %2 - Unit of measure. Example: Quantity cannot be greater than 8 HOUR.';
        JobSetup: Record "Jobs Setup";
    begin
        JobSetup.Get();
        if JobSetup."Apply Not Standard" then begin
            with ResJournalLine do begin
                TestField("Qty. per Unit of Measure");
                if not CheckTSLineDetailPostingMyB(
                     "Time Sheet No.",
                     "Time Sheet Line No.",
                     "Time Sheet Date",
                     Quantity,
                     "Qty. per Unit of Measure",
                     MaxAvailableQty)
                then begin
                    FieldError(Quantity, StrSubstNo(Text004, MaxAvailableQty, "Unit of Measure Code"));

                end else
                    IsHandled := true;
            end;
        end;
    end;



    procedure CheckTSLineDetailPostingMyB(TimeSheetNo: Code[20]; TimeSheetLineNo: Integer; TimeSheetDate: Date; QtyToPost: Decimal; QtyPerUnitOfMeasure: Decimal; var MaxAvailableQty: Decimal): Boolean
    var
        TimeSheetDetail: Record "Time Sheet Detail";
        timeSheetLine: Record "Time Sheet Line";
        MaxAvailableQtyBase: Decimal;
    begin

        TimeSheetDetail.Get(TimeSheetNo, TimeSheetLineNo, TimeSheetDate);
        TimeSheetDetail.TestField(Status, TimeSheetDetail.Status::Approved);
        //  TimeSheetDetail.TestField(Posted, false);

        MaxAvailableQtyBase := TimeSheetDetail.GetMaxQtyToPost();
        MaxAvailableQty := MaxAvailableQtyBase * QtyPerUnitOfMeasure;
        exit(QtyToPost <= MaxAvailableQty);

    end;

    procedure CrearDiarioProyectos(var Lines: Record "WAPP TimeSheets Lines")
    var
        DiarioProyecto: Record "Job Journal Line";
        DiarioLineas: Record "Job Journal Line";
        DiarioComprobar: Record "Job Journal Line";
        ConfSetupJob: Record "Jobs Setup";
        nline: Integer;
        Recurso: Record Resource;

    begin
        ConfSetupJob.Get();
        ConfSetupJob.TestField("Journal Batch Name");
        ConfSetupJob.TestField("Journal Template Name");

        Lines.SetRange(Marked, true);
        Lines.SetRange("TimeSheet No.");
        if Lines.FindFirst() then begin
            repeat
                DiarioProyecto.Validate(DiarioProyecto."Journal Template Name", ConfSetupJob."Journal Template Name");
                DiarioProyecto.Validate(DiarioProyecto."Journal Batch Name", ConfSetupJob."Journal Batch Name");

                DiarioComprobar.SetRange("Time Sheet No.1", Lines."TimeSheet No.");
                DiarioComprobar.SetRange("Time Sheet Line No.", Lines."Line No.");
                if not DiarioComprobar.FindFirst() then begin


                    DiarioLineas.SetRange(DiarioLineas."Journal Template Name", ConfSetupJob."Journal Template Name");
                    DiarioLineas.SetRange(DiarioLineas."Journal Batch Name", ConfSetupJob."Journal Batch Name");
                    if DiarioLineas.FindLast() then
                        nline := DiarioLineas."Line No." + 10000
                    else
                        nline := nline + 10000;

                    // DiarioProyecto.SetUpNewLine(DiarioProyecto);
                    DiarioProyecto.SetUpNewLine(DiarioLineas);
                    DiarioProyecto."Line No." := nline;
                    DiarioProyecto."Line Type" := DiarioProyecto."Line Type"::Budget;
                    DiarioProyecto.Validate("Job No.", Lines."Job No.");
                    DiarioProyecto.Validate("Job Task No.", Lines."Job Task No.");
                    DiarioProyecto.Validate(Type, DiarioProyecto.Type::Resource);
                    DiarioProyecto.Validate("No.", Lines."Resource No.");
                    DiarioProyecto.Validate("Work Type Code", Lines."Work Type Code");
                    DiarioProyecto.Validate("Posting Date", Lines.Date);
                    DiarioProyecto.Validate(Quantity, Lines.Hours);



                    //if Recurso.get(Lines."Resource No.") then
                    //    DiarioProyecto.Validate("Unit Cost", Recurso."Unit Cost");
                    //DiarioProyecto."Time Sheet No." := Lines."TimeSheet No.";

                    DiarioProyecto."Time Sheet No.1" := Lines."TimeSheet No.";
                    DiarioProyecto."Time Sheet Line No." := Lines."Line No.";
                    DiarioProyecto."Time Sheet Date" := Lines.Date;
                    DiarioProyecto.Insert(true);

                    if Lines.Description <> '' then begin
                        DiarioProyecto.Description := CopyStr(Lines.Description, 1, 100);
                    end else
                        DiarioProyecto.Description := Lines."Activity Code";
                    DiarioProyecto.Modify(true);

                end;
            until Lines.Next = 0;
        end;
    end;

    procedure DiasFestivos(var pdia: Date; pfinesSemanaFestivo: Boolean): Boolean
    var
        //CalendarioBase: Record "Base Calendar";
        //      CalenCliente: Record "Customized Calendar Change";
        dialaborable: Boolean;
        DateTable: Record Date;
        Day: Option ,Monday,Tuesday,Wednesday,Thursday,Friday,Saturday,Sunday;

    begin

        DateTable.SetRange("Period Type", DateTable."Period Type"::Date);
        DateTable.SetRange("Period Start", pdia);
        if DateTable.FindFirst() then
            Day := DateTable."Period No.";

        case Day of
            day::Friday: //VIERNES
                dialaborable := true;
            Day::Monday: //LUNES
                dialaborable := true;
            Day::Saturday: //SABADO
                dialaborable := true;
            Day::Sunday: //DOMINGO
                begin
                    if pfinesSemanaFestivo = false then begin
                        dialaborable := true
                    end else
                        dialaborable := false;
                end;
            Day::Thursday: //JUEVES
                dialaborable := true;
            Day::Tuesday: //MARTES
                dialaborable := true;
            Day::Wednesday: //MIERCOLES
                dialaborable := true;

        end;
        if pfinesSemanaFestivo = false then begin
            dialaborable := true;
        end else
            dialaborable := false;

        exit(dialaborable);
    end;





    procedure CrearPartesMensual()
    var
        RResurso: Record "Resource";
        RecursoPorProyecto: Record "WAPP Resource Jobs";
        dlgDateTime: Page "Date-Time Dialog";
        CabeceraPArte: Record "WAPP TimeSheets";
        Month: Code[20];
        CabParteExiste: Record "WAPP TimeSheets";
        WebRecurso: Record "WAPP Users";
    begin
        if Confirm('Desea crear partes a los Recurso', true, false) then begin
            dlgDateTime.UseDateOnly();
            if dlgDateTime.RunModal() = Action::OK then begin
                Month := Format(dlgDateTime.GetDate(), 0, '<Year4>-<Month,2>');
                // If (CabeceraPArte."TimeSheet No." = '') and (CabeceraPArte."Resource No." <> '') and (CabeceraPArte.Month <> '') then begin
                //     CabeceraPArte."TimeSheet No." := StrSubstNo('%1_%2', CabeceraPArte."Resource No.", CabeceraPArte.Month);
                // end;
            end;
            RResurso.SetRange(Blocked, false);
            if RResurso.FindFirst() then begin
                //si devuelve un false entonces ok al proceso, si devulve true el recurso esta bloqueado por la web.               
                repeat
                    if not UsuarioWebBloqueado(RResurso."No.") then begin
                        RecursoPorProyecto.SetRange("Resource No.", RResurso."No.");
                        if RecursoPorProyecto.FindFirst() then begin

                            CabeceraPArte.Init();
                            CabeceraPArte."TimeSheet No." := StrSubstNo('%1_%2', RResurso."No.", Month);
                            CabeceraPArte.Validate(CabeceraPArte.Month, Month);
                            CabeceraPArte.Validate("Resource No.", RResurso."No.");

                            CabParteExiste.SetRange("TimeSheet No.", CabeceraPArte."TimeSheet No.");
                            if not CabParteExiste.FindFirst() then begin
                                CabeceraPArte.Insert(true);
                                LineasPartes(Month, CabeceraPArte);
                            end;

                        end;
                    end;
                until RResurso.Next = 0;
            end;
        end;
    end;


    local procedure LineasPartes(pMonth: code[20]; var pCabParte: Record "WAPP TimeSheets")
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
        //CALCULAMOS FECHAS.
        Evaluate(iMonth, Format(pMonth).Split('-').Get(2));
        Evaluate(iYear, Format(pMonth).Split('-').Get(1));
        fromDate := DMY2Date(1, iMonth, iYear);
        untilDate := CALCDATE('<CM>', fromDate);
        iterDate := fromDate;

        repeat
            //obtiene el proyecto asignado en el día
            isHoliday := false;
            jobNo := '';
            jobTaskNo := '';
            jobStartTime := 0T;
            jobEndTime := 0T;
            recResourceJobs.Reset();
            recResourceJobs.SetRange("Resource No.", pCabParte."Resource No.");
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
            recResCapacity.SetRange("Resource No.", pCabParte."Resource No.");
            recResCapacity.SetRange("Date", iterDate);
            if recResCapacity.Find('-') then
                repeat
                    dHours += recResCapacity.Capacity;
                until recResCapacity.Next = 0;

            //comprueba si el día es festivo o sin carga
            // iWeekDay := Date2DWY(iterDate, 1);
            // if (iWeekDay = 6) or (iWeekDay = 7) then
            //     isHoliday := true
            // else
            //     isHoliday := false;

            isHoliday := FestivoNACIONAL(iterDate);

            // PagCalendarioBaseVerFestivo.FindeSemana(fromDate, isHoliday);
            //buscarfestivo

            recTSLine.Reset();
            // recTSLine.SetRange("TimeSheet No.", Rec."TimeSheet No.");
            recTSLine.SetRange("TimeSheet No.", pCabParte."TimeSheet No.");
            recTSLine.SetRange("Date", iterDate);
            if recTSLine.FindFirst() then begin
                recTSLine.Validate("Job No.", jobNo);
                recTSLine.Validate("Job Task No.", jobTaskNo);
                recTSLine.Validate("Work Type Code", WorkTypeCod);
                recTSLine.Validate("Activity Code", jobType);

                if (pCabParte."Fines De Semana" = false) and (isHoliday = true) then begin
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
                recTSLine.Validate("TimeSheet No.", pCabParte."TimeSheet No.");
                recTSLine.Validate("Date", iterDate);
                if (pCabParte."Fines De Semana" = false) and (isHoliday = true) then begin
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
                recTSLine.Validate("Resource No.", pCabParte."Resource No.");
                recTSLine.Validate("Activity Code", jobType);
                recTSLine.Validate("Work Type Code", WorkTypeCod);
                recTSLine.Insert(true);
            end;

            iterDate := CALCDATE('1D', iterDate);
        until iterDate > untilDate;
    end;





    procedure FestivoNACIONAL(fechaFestiva: Date): Boolean
    var
        CalendarioBaseChange: Record 7601;
        BalenCalendario: Record 7600;
        ConfSetupProyecto: Record "Jobs Setup";
    begin
        ConfSetupProyecto.Get();
        ConfSetupProyecto.TestField("Calendario Oficial");

        BalenCalendario.SetRange(Code, ConfSetupProyecto."Calendario Oficial");
        if BalenCalendario.FindFirst() then begin
            CalendarioBaseChange.SetRange(CalendarioBaseChange."Base Calendar Code", BalenCalendario.Code);
            CalendarioBaseChange.SetRange(Date, fechaFestiva);
            if CalendarioBaseChange.FindSet(true) then begin
                exit(CalendarioBaseChange.Nonworking)
            end else
                exit(false);
        end;
    end;


    procedure UsuarioWebBloqueado(pResurso: Code[20]): Boolean
    var
        WebRecurso: Record "WAPP Users";
    begin

        WebRecurso.SetRange("Resource No.", pResurso);
        if WebRecurso.FindFirst() then begin
            exit(WebRecurso.Blocked);
        end else begin
            exit(false);
        end;


    end;

    var
        PagCalendarioBaseVerFestivo: page 7601;
}