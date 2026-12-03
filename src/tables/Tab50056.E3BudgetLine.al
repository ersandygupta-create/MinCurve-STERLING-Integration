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
        }
        field(7; Revision; Integer)
        {
            Caption = 'Revision';
            DataClassification = CustomerContent;
            BlankZero = true;
            MinValue = 0;
        }
        field(8; "Budget Amount"; Decimal)
        {
            Caption = 'Budget Amount';
            DataClassification = CustomerContent;
            trigger OnValidate()
            begin
                UpdateBudgetAmounts();
            end;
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
        UpdateLine();
    end;

    local procedure UpdateLine()
    begin
        TestField("Document No.");
        TestField("Unit Code");
        Validate("Document No.");
        "Line Ref. No." := "Document No." + '-' + "Unit Code";
        UpdateBudgetAmounts();
    end;

    local procedure UpdateBudgetAmounts()
    var
        OkayLbl: Label 'OK';
        OverBudgetLbl: Label 'Over Budget';
    begin
        "Remaining Budget" := "Budget Amount" - "Processed Amount";
        "Utilization %" := 0;
        if "Budget Amount" <> 0 then
            "Utilization %" := "Processed Amount" / "Budget Amount" * 100;

        if "Remaining Budget" < 0 then
            "Check" := OverBudgetLbl
        else
            "Check" := OkayLbl;
    end;
}
