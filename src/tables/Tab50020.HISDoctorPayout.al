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
            TableRelation = Vendor."No.";
            DataClassification = CustomerContent;
            trigger OnValidate()
            var
                VendorRec: Record Vendor;
            begin
                if VendorRec.Get(Rec."Doctors Code") then
                    Rec."Doctor Name" := VendorRec.Name
                else
                    Clear(Rec."Doctor Name");
            end;
        }
        field(3; "Doctor Name"; Text[100])
        {
            Caption = 'Doctor Name';
            DataClassification = CustomerContent;
        }
        field(4; "Payout Category"; Code[20])
        {
            Caption = 'Payout Category';
            trigger OnValidate()
            var
                DoctorMapping: Record "E3 HIS GL Accounts Mapping";
                CategoryNotFoundErr: Label 'Payout category %1 is not configured in Doctor Payout Setup.';
            begin
                if "Payout Category" = '' then
                    exit;

                DoctorMapping.SetRange(Type, DoctorMapping.Type::Doctor);
                DoctorMapping.SetRange("Service/Station Head", "Payout Category");
                if DoctorMapping.IsEmpty() then
                    FieldError("Payout Category", StrSubstNo(CategoryNotFoundErr, "Payout Category"));
            end;
        }
        field(5; "Document Date"; Date)
        {
            Caption = 'Document Date';
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin
                if "Document Date" > WorkDate() then
                    FieldError("Document Date", DateAfterWorkDateErr);
                CheckReferenceDate();
            end;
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

            trigger OnValidate()
            begin
                CheckReferenceDate();
            end;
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
            TableRelation = "TDS Section";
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
            trigger OnValidate()
            var
                DimensionValue: Record "Dimension Value";
            begin
                if DimensionValue.Get(Rec."Global Dimension 1 Code") then
                    Rec."Global Dimension 1 Name" := DimensionValue.Name
                else
                    Clear(Rec."Global Dimension 1 Name");
            end;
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
            trigger OnValidate()
            var
                DimensionValue: Record "Dimension Value";
            begin
                if DimensionValue.Get(Rec."Global Dimension 2 Code") then
                    Rec."Global Dimension 2 Name" := DimensionValue.Name
                else
                    Clear(Rec."Global Dimension 2 Name");
            end;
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
        field(21; "Voucher No."; Code[20])
        {
            Caption = 'Voucher No.';
            DataClassification = CustomerContent;
        }
        field(22; "Voucher Date"; Date)
        {
            Caption = 'Voucher Date';
            DataClassification = CustomerContent;
        }
        field(23; "Posted By"; Code[50])
        {
            Caption = 'Posted By';
            DataClassification = CustomerContent;
        }
        field(24; "Posted Date"; Date)
        {
            Caption = 'Posted Date';
            DataClassification = CustomerContent;
        }
        field(25; "Error Description"; Text[250])
        {
            Caption = 'Error Description';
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
    var
        DateAfterWorkDateErr: Label 'cannot be later than the work date';
        ReferenceAfterDocumentDateErr: Label 'cannot be later than the document date';

    local procedure CheckReferenceDate()
    begin
        if "Reference Date" = 0D then
            exit;
        if "Reference Date" > WorkDate() then
            FieldError("Reference Date", DateAfterWorkDateErr);
        TestField("Document Date");
        if "Reference Date" > "Document Date" then
            FieldError("Reference Date", ReferenceAfterDocumentDateErr);
    end;

}