table 50055 "E3 Budget Header"
{
    Caption = 'Budget Header';
    DataClassification = CustomerContent;

    DrillDownPageId = "E3 Budget List";
    LookupPageId = "E3 Budget List";

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            DataClassification = SystemMetadata;
            AutoIncrement = true;
            Editable = false;
        }
        field(2; "Document No."; Code[20])
        {
            Caption = 'Document No.';
            DataClassification = CustomerContent;
        }
        field(3; "Financial Year"; Code[7])
        {
            Caption = 'Financial Year';
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin
                UpdateWeekDates();
            end;
        }
        field(4; "Week No."; Integer)
        {
            Caption = 'Week No.';
            DataClassification = CustomerContent;
            MinValue = 0;

            trigger OnValidate()
            begin
                UpdateWeekDates();
            end;
        }
        field(5; "Week Start"; Date)
        {
            Caption = 'Week Start';
            DataClassification = CustomerContent;
        }
        field(6; "Week End"; Date)
        {
            Caption = 'Week End';
            DataClassification = CustomerContent;
        }
        field(7; "Release Date"; Date)
        {
            DataClassification = CustomerContent;
            Caption = 'Release Date (Saturday)';
        }
        field(8; Status; Enum "E3 Approval Status")
        {
            Caption = 'Status';
            InitValue = Open;
            Editable = false;
            DataClassification = CustomerContent;
        }
        field(9; "Total Budget"; Decimal)
        {
            Caption = 'Total Budget';
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = sum("E3 Budget Line"."Budget Amount" where("Document No." = field("Document No.")));
        }
        field(10; "Total Processed"; Decimal)
        {
            Caption = 'Total Processed';
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = sum("E3 Budget Line"."Processed Amount" where("Document No." = field("Document No.")));
        }
        field(11; "Total Remaining"; Decimal)
        {
            Caption = 'Total Remaining';
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = sum("E3 Budget Line"."Remaining Budget" where("Document No." = field("Document No.")));
        }
        field(12; "No. Series"; Code[20])
        {
            Caption = 'No. Series';
            DataClassification = CustomerContent;
            Editable = false;
            TableRelation = "No. Series";
        }
        field(13; "Posted At"; DateTime)
        {
            Caption = 'Posted At';
            DataClassification = SystemMetadata;
            Editable = false;
        }
        field(14; "Posted By"; Code[50])
        {
            Caption = 'Posted By';
            DataClassification = EndUserIdentifiableInformation;
            Editable = false;
        }

    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        key(DocumentNo; "Document No.")
        {
            Unique = true;
        }
    }

    trigger OnInsert()
    var
        PurchSetup: Record "Purchases & Payables Setup";
        NoSeries: Codeunit "No. Series";
    begin
        if "Document No." = '' then begin
            PurchSetup.Get();
            PurchSetup.TestField("Budget Nos.");
            "No. Series" := PurchSetup."Budget Nos.";
            "Document No." := NoSeries.GetNextNo("No. Series", WorkDate());
        end;
        TestField("Document No.");
    end;

    trigger OnModify()
    begin
        if Status = xRec.Status then
            CheckDraft();
        TestField("Document No.");
        if "Document No." <> xRec."Document No." then
            CheckNoLines(xRec."Document No.");
    end;

    trigger OnDelete()
    begin
        CheckDraft();
        CheckNoLines("Document No.");
    end;

    procedure CheckDraft()
    var
        BudgetApproval: Codeunit "E3 Budget Approval Mgmt.";
        BudgetLockedErr: Label 'Budget %1 cannot be edited while its status is %2.', Comment = '%1 = budget document number, %2 = status';
    begin
        if not BudgetApproval.IsDraft(Rec) then
            Error(BudgetLockedErr, "Document No.", Status);
    end;

    procedure AssistEdit(OldBudgetHeader: Record "E3 Budget Header"): Boolean
    var
        PurchSetup: Record "Purchases & Payables Setup";
        BudgetHeader: Record "E3 Budget Header";
        NoSeries: Codeunit "No. Series";
        ExistingBudgetErr: Label 'You can select a number series only for a new budget.';
    begin
        if "Entry No." <> 0 then
            Error(ExistingBudgetErr);

        BudgetHeader := Rec;
        PurchSetup.Get();
        PurchSetup.TestField("Budget Nos.");

        if NoSeries.LookupRelatedNoSeries(
            PurchSetup."Budget Nos.",
            OldBudgetHeader."No. Series",
            BudgetHeader."No. Series")
        then begin
            BudgetHeader."Document No." := NoSeries.GetNextNo(BudgetHeader."No. Series", WorkDate());
            Rec := BudgetHeader;
            exit(true);
        end;

        exit(false);
    end;

    procedure ReopenBudget()
    begin
        LockTable();
        Get("Entry No.");
        TestField(Status, Status::Posted);
        Validate(Status, Status::Open);
        Clear("Posted At");
        Clear("Posted By");
        Modify(true);
    end;

    local procedure UpdateWeekDates()
    var
        StartYear: Integer;
        EndYear: Integer;
        FinancialYearStart: Date;
        FinancialYearEnd: Date;
        CalendarWeekStart: Date;
        InvalidFinancialYearErr: Label 'Enter the financial year in YYYY-YY format, for example 2026-27.';
        InvalidWeekNoErr: Label 'Calendar week %1 does not fall within financial year %2.', Comment = '%1 = calendar week number, %2 = financial year';
    begin
        if ("Financial Year" = '') or ("Week No." = 0) then begin
            Clear("Week Start");
            Clear("Week End");
            Clear("Release Date");
            exit;
        end;

        if (StrLen("Financial Year") <> 7) or
           (CopyStr("Financial Year", 5, 1) <> '-') or
           (DelChr("Financial Year", '=', '0123456789') <> '-')
        then
            Error(InvalidFinancialYearErr);

        if not Evaluate(StartYear, CopyStr("Financial Year", 1, 4)) then
            Error(InvalidFinancialYearErr);
        if not Evaluate(EndYear, CopyStr("Financial Year", 6, 2)) then
            Error(InvalidFinancialYearErr);
        if (StartYear < 1753) or (StartYear > 9998) or (EndYear <> ((StartYear + 1) mod 100)) then
            Error(InvalidFinancialYearErr);

        FinancialYearStart := DMY2Date(1, 4, StartYear);
        FinancialYearEnd := DMY2Date(31, 3, StartYear + 1);
        if ("Week No." < 1) or ("Week No." > 53) then
            Error(InvalidWeekNoErr, "Week No.", "Financial Year");

        CalendarWeekStart := GetCalendarWeekStart(StartYear, "Week No.");
        if (CalendarWeekStart + 6 < FinancialYearStart) or
           (CalendarWeekStart > FinancialYearEnd) or
           (Date2DWY(CalendarWeekStart, 3) <> StartYear)
        then begin
            CalendarWeekStart := GetCalendarWeekStart(StartYear + 1, "Week No.");
            if (CalendarWeekStart > FinancialYearEnd) or
               (Date2DWY(CalendarWeekStart, 3) <> StartYear + 1)
            then
                Error(InvalidWeekNoErr, "Week No.", "Financial Year");
        end;

        "Week Start" := CalendarWeekStart;
        "Week End" := CalendarWeekStart + 6;
        "Release Date" := CalendarWeekStart - 2;
    end;

    local procedure GetCalendarWeekStart(CalendarYear: Integer; WeekNo: Integer): Date
    var
        JanuaryFourth: Date;
    begin
        // January 4 always falls in ISO week 1.
        JanuaryFourth := DMY2Date(4, 1, CalendarYear);
        exit(JanuaryFourth - (Date2DWY(JanuaryFourth, 1) - 1) + ((WeekNo - 1) * 7));
    end;

    local procedure CheckNoLines(DocumentNo: Code[20])
    var
        BudgetLine: Record "E3 Budget Line";
        BudgetLinesExistErr: Label 'Budget %1 has budget lines.', Comment = '%1 = budget document number';
    begin
        BudgetLine.SetRange("Document No.", DocumentNo);
        if not BudgetLine.IsEmpty() then
            Error(BudgetLinesExistErr, DocumentNo);
    end;
}


