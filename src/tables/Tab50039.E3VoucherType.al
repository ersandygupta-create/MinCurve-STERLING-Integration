table 50039 "E3 Voucher Type"
{
    DataClassification = ToBeClassified;
    Caption = 'Voucher Type';
    LookupPageId = "E3 Voucher Types";
    DrillDownPageId = "E3 Voucher Types";

    fields
    {
        field(1; Code; Code[10])
        {
            Caption = 'Code';
            DataClassification = ToBeClassified;
        }
        field(2; Description; Text[80])
        {
            Caption = 'Description';
            DataClassification = ToBeClassified;
        }
        field(3; "Finance Doc. No."; Code[20])
        {
            Caption = 'Finance Doc. No.';
            DataClassification = CustomerContent;
            TableRelation = "No. Series".Code;
        }
    }

    keys
    {
        key(PK; Code)
        {
            Clustered = true;
        }
    }


    trigger OnInsert()
    begin

    end;

    trigger OnModify()
    begin

    end;

    trigger OnDelete()
    begin

    end;

    trigger OnRename()
    begin

    end;

}