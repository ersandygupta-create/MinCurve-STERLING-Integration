table 50052 "E3 Voucher Type Master"
{
    DataClassification = ToBeClassified;
    Caption = 'Voucher Type';
    LookupPageId = "E3 Voucher Type List";
    DrillDownPageId = "E3 Voucher Type List";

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
        field(3; "Order Nos."; Code[20])
        {
            Caption = 'Order Nos.';
            DataClassification = CustomerContent;
            TableRelation = "No. Series";
        }
        field(4; "Entry Type"; Option)
        {
            OptionMembers = ,Indent,Order,Sale,Purchase;
            DataClassification = CustomerContent;
        }
        field(5; "Responsibility Center"; Code[10])
        {
            Caption = 'Responsibility Center';
            ToolTip = 'Specifies the code of the responsibility center, such as a distribution hub, that is associated with the involved user, company, customer, or vendor.';
            TableRelation = "Responsibility Center";
        }
        field(6; "Purchase Return Order Nos."; Code[20])
        {
            Caption = 'Purchase Return Order Nos.';
            DataClassification = CustomerContent;
            TableRelation = "No. Series";
        }
        field(7; "Purchase Invoice Nos."; Code[20])
        {
            Caption = 'Purchase Invoice Nos.';
            DataClassification = CustomerContent;
            TableRelation = "No. Series";
        }
        field(8; "Purchase Credit Nos."; Code[20])
        {
            Caption = 'Purchase Credit Nos.';
            DataClassification = CustomerContent;
            TableRelation = "No. Series";
        }
        field(9; "Capex Order"; boolean)
        {
            Caption = 'Capex Order';
            DataClassification = CustomerContent;
        }
        field(10; "Advance Document Nos."; Code[20])
        {
            Caption = 'Advance Document Nos.';
            DataClassification = CustomerContent;
            TableRelation = "No. Series";
        }
        field(11; "Finance Doc. No."; Code[20])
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

    trigger OnRename()
    begin

    end;

}