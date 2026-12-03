using System.Automation;

table 50055 "E3 Budget Header"
{
    Caption = 'Budget Header';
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
        }
        field(3; "Financial Year"; Code[7])
        {
            Caption = 'Financial Year';
            DataClassification = CustomerContent;
        }
        field(4; "Week No."; Integer)
        {
            Caption = 'Week No.';
            DataClassification = CustomerContent;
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
        field(8; Status; Enum "Approval Status")
        {
            Caption = 'Status';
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
    begin
        TestField("Document No.");
    end;

    trigger OnModify()
    begin
        TestField("Document No.");
        if "Document No." <> xRec."Document No." then
            CheckNoLines(xRec."Document No.");
    end;

    trigger OnDelete()
    begin
        CheckNoLines("Document No.");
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
