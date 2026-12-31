table 50020 "E3 HIS Doctor Payout"
{
    Caption = 'HIS Doctor Payout';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            AutoIncrement = true;
            DataClassification = SystemMetadata;
        }
        field(2; "Doctors Code"; Code[20])
        {
            Caption = 'Doctors Code';
            DataClassification = CustomerContent;
        }
        field(3; "Doctor Name"; Text[100])
        {
            Caption = 'Doctor Name';
            DataClassification = CustomerContent;
        }
        field(4; "Payout Category"; Code[20])
        {
            Caption = 'Payout Category';
            DataClassification = CustomerContent;
        }
        field(5; "Document Date"; Date)
        {
            Caption = 'Document Date';
            DataClassification = CustomerContent;
        }
        field(6; "Reference No"; Code[35])
        {
            Caption = 'Reference No';
            DataClassification = CustomerContent;
        }
        field(7; "Reference Date"; Date)
        {
            Caption = 'Reference Date';
            DataClassification = CustomerContent;
        }
        field(8; "TDS Base Amount"; Decimal)
        {
            Caption = 'TDS Base Amount';
            DecimalPlaces = 2 : 2;
            DataClassification = CustomerContent;
        }
        field(9; "TDS Section"; Code[20])
        {
            Caption = 'TDS Section';
            DataClassification = CustomerContent;
        }
        field(10; "TDS Amount"; Decimal)
        {
            Caption = 'TDS Amount';
            DecimalPlaces = 2 : 2;
            DataClassification = CustomerContent;
        }
        field(11; "Net Amount"; Decimal)
        {
            Caption = 'Net Amount';
            DecimalPlaces = 2 : 2;
            DataClassification = CustomerContent;
        }
        field(12; "Global Dimension 1 Code"; Code[20])
        {
            Caption = 'Global Dimension 1 Code';
            TableRelation = "Dimension Value".Code
                where("Global Dimension No." = const(1));
            DataClassification = CustomerContent;
        }
        field(13; "Global Dimension 1 Name"; Text[100])
        {
            Caption = 'Global Dimension 1 Name';
            FieldClass = FlowField;
            CalcFormula = lookup("Dimension Value".Name
                where(
                    "Global Dimension No." = const(1),
                    Code = field("Global Dimension 1 Code")));
            Editable = false;
        }
        field(14; "Shortcut Dimension 3 Code"; Code[20])
        {
            Caption = 'Shortcut Dimension 3 Code';
            TableRelation = "Dimension Value".Code
                where("Global Dimension No." = const(3));
            DataClassification = CustomerContent;
        }
        field(15; "Shortcut Dimension 3 Name"; Text[100])
        {
            Caption = 'Shortcut Dimension 3 Name';
            FieldClass = FlowField;
            CalcFormula = lookup("Dimension Value".Name
                where(
                    "Global Dimension No." = const(3),
                    Code = field("Shortcut Dimension 3 Code")));
            Editable = false;
        }
        field(16; "Global Dimension 2 Code"; Code[20])
        {
            Caption = 'Global Dimension 2 Code';
            TableRelation = "Dimension Value".Code
                where("Global Dimension No." = const(2));
            DataClassification = CustomerContent;
        }
        field(17; "Global Dimension 2 Name"; Text[100])
        {
            Caption = 'Global Dimension 2 Name';
            FieldClass = FlowField;
            CalcFormula = lookup("Dimension Value".Name
                where(
                    "Global Dimension No." = const(2),
                    Code = field("Global Dimension 2 Code")));
            Editable = false;
        }

        field(18; "Line Narration"; Text[250])
        {
            Caption = 'Line Narration';
            DataClassification = CustomerContent;
        }
        field(19; "Month Year"; Code[20])
        {
            Caption = 'Month Year';
            DataClassification = CustomerContent;
        }
        field(20; IsCreated; Boolean)
        {
            Caption = 'IsCreated';
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
    }
}