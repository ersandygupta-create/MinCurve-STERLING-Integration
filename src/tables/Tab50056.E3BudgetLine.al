table 50056 "E3 Budget Line"
{
    Caption = 'Budget Line';
    DataClassification = CustomerContent;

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
            TableRelation = "E3 Budget Header"."Document No.";
        }
        field(3; "Week No."; Integer)
        {
            Caption = 'Week No.';
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = lookup("E3 Budget Header"."Week No." where("Document No." = field("Document No.")));
        }
        field(4; "Unit Code"; Code[20])
        {
            Caption = 'Unit Code';
            DataClassification = CustomerContent;
            TableRelation = "Dimension Value".Code where("Global Dimension No." = const(1));
        }
        field(5; "Line Ref. No."; Code[41])
        {
            Caption = 'Line Ref. No.';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(6; "Original Budget Amount"; Decimal)
        {
            Caption = 'Original Budget Amount';
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin
                UpdateBudgetAmounts();
            end;
        }
        field(7; Revision; Decimal)
        {
            Caption = 'Revision Amount';
            DataClassification = CustomerContent;
            BlankZero = true;

            trigger OnValidate()
            begin
                UpdateBudgetAmounts();
            end;
        }
        field(8; "Budget Amount"; Decimal)
        {
            Caption = 'Budget Amount';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(9; "Processed Amount"; Decimal)
        {
            Caption = 'Processed Amount';
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin
                UpdateBudgetAmounts();
            end;
        }
        field(10; "Remaining Budget"; Decimal)
        {
            Caption = 'Remaining Budget';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(11; "Utilization %"; Decimal)
        {
            Caption = 'Utilization %';
            DataClassification = CustomerContent;
            DecimalPlaces = 1 : 2;
            Editable = false;
        }
        field(12; Check; Text[30])
        {
            Caption = 'Check';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(13; "Documents Processed"; Integer)
        {
            Caption = 'Documents Processed';
            DataClassification = CustomerContent;
            MinValue = 0;
        }
        field(14; "Revised Budget"; Decimal)
        {
            Caption = 'Revised Budget';
            DataClassification = CustomerContent;
        }
        field(15; "Week Start"; Date)
        {
            Caption = 'Week Start';
            FieldClass = FlowField;
            CalcFormula = lookup("E3 Budget Header"."Week Start" where("Document No." = field("Document No.")));

        }
        field(16; "Week End"; Date)
        {
            Caption = 'Week End';
            FieldClass = FlowField;
            CalcFormula = lookup("E3 Budget Header"."Week End" where("Document No." = field("Document No.")));
        }
        field(17; Status; enum "E3 Approval Status")
        {
            Caption = 'Status';
            FieldClass = FlowField;
            CalcFormula = lookup("E3 Budget Header".Status where("Document No." = field("Document No.")));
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
            SumIndexFields = "Budget Amount", "Processed Amount", "Remaining Budget";
        }
    }

    trigger OnInsert()
    begin
        UpdateLine();
    end;

    trigger OnModify()
    begin
        if "Document No." <> xRec."Document No." then
            CheckBudgetDraft(xRec."Document No.");
        UpdateLine();
    end;

    trigger OnDelete()
    begin
        CheckBudgetDraft("Document No.");
    end;

    local procedure CheckBudgetDraft(DocumentNo: Code[20])
    var
        BudgetHeader: Record "E3 Budget Header";
    begin
        BudgetHeader.LockTable();
        BudgetHeader.SetRange("Document No.", DocumentNo);
        if BudgetHeader.FindFirst() then
            BudgetHeader.CheckDraft();
    end;

    local procedure UpdateLine()
    var
        BudgetLine: Record "E3 Budget Line";
        DuplicateUnitErr: Label 'Budget %1 already has a line for unit %2.', Comment = '%1 = budget document number, %2 = unit code';
    begin
        TestField("Document No.");
        TestField("Unit Code");
        Validate("Document No.");
        CheckBudgetDraft("Document No.");
        BudgetLine.LockTable();
        BudgetLine.SetRange("Document No.", "Document No.");
        BudgetLine.SetRange("Unit Code", "Unit Code");
        BudgetLine.SetFilter("Entry No.", '<>%1', "Entry No.");
        if not BudgetLine.IsEmpty() then
            Error(DuplicateUnitErr, "Document No.", "Unit Code");

        "Line Ref. No." := "Document No." + '-' + "Unit Code";
        UpdateBudgetAmounts();
    end;

    local procedure UpdateBudgetAmounts()
    var
        OkayLbl: Label 'OK';
        OverBudgetLbl: Label 'OVER-UTILIZED';
    begin
        "Budget Amount" := "Original Budget Amount" + Revision;
        "Remaining Budget" := "Budget Amount" - "Processed Amount";
        "Utilization %" := 0;
        if "Original Budget Amount" <> 0 then
            "Utilization %" := "Processed Amount" / "Budget Amount" * 100;

        if "Remaining Budget" < 0 then
            "Check" := OverBudgetLbl
        else
            "Check" := OkayLbl;
    end;

    procedure HasRevision(DocumentNo: Code[20]): Boolean
    var
        BudgetRevision: Record "E3 Budget Revision";
    begin
        if DocumentNo = '' then
            exit(false);

        BudgetRevision.SetRange("Document No.", DocumentNo);
        exit(not BudgetRevision.IsEmpty());
    end;

    procedure CanEditBudget(DocumentNo: Code[20]): Boolean
    var
        BudgetHeader: Record "E3 Budget Header";
    begin
        BudgetHeader.Reset();
        BudgetHeader.SetRange("Document No.", DocumentNo);
        if BudgetHeader.find('-') then begin
            if BudgetHeader.Status in [BudgetHeader.Status::Approved, BudgetHeader.Status::"Pending Approval"] then
                exit(false);

            if BudgetHeader.Status = BudgetHeader.Status::Open then
                exit(not HasRevision(DocumentNo));
        end;

        exit(true);
    end;

    procedure CanReviseBudget(DocumentNo: Code[20]): Boolean
    var
        BudgetHeader: Record "E3 Budget Header";
    begin
        BudgetHeader.SetRange("Document No.", DocumentNo);
        if BudgetHeader.Find('-') then

            // Disable revision once finalized/posted (adjust if your enum uses Posted vs Approved).
            exit(BudgetHeader.Status <> BudgetHeader.Status::Approved)
        else
            exit(true);
    end;

}


