table 50065 "E3 Budget Utilization Log"
{
    Caption = 'Budget Utilization Log';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            DataClassification = SystemMetadata;
        }
        field(2; "Vendor Ledger Entry No."; Integer)
        {
            Caption = 'Vendor Ledger Entry No.';
            DataClassification = CustomerContent;
            TableRelation = "Vendor Ledger Entry"."Entry No.";
        }
        field(3; "Document No."; Code[20])
        {
            Caption = 'Document No.';
            DataClassification = CustomerContent;
        }
        field(4; "Amount Settled"; Decimal)
        {
            Caption = 'Amount Settled';
            DataClassification = CustomerContent;
            AutoFormatType = 1;
            AutoFormatExpression = '';
        }
        field(5; "Budget Document No."; Code[20])
        {
            Caption = 'Budget Document No.';
            DataClassification = CustomerContent;
            TableRelation = "E3 Budget Header"."Document No.";
        }
        field(6; "Unit Code"; Code[20])
        {
            Caption = 'Unit Code';
            DataClassification = CustomerContent;
            TableRelation = "Responsibility Center".Code;
        }
        field(7; "Budget Line Entry No."; Integer)
        {
            Caption = 'Budget Line Entry No.';
            DataClassification = CustomerContent;
            TableRelation = "E3 Budget Line"."Entry No." where("Document No." = field("Budget Document No."));
        }
        field(8; "Payment Documnet No."; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Payment Document No.';
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        key(BudgetLookup; "Budget Document No.", "Unit Code", "Budget Line Entry No.")
        {
            SumIndexFields = "Amount Settled";
        }
        key(VendorLedgerLookup; "Vendor Ledger Entry No.")
        {
        }
    }
}
