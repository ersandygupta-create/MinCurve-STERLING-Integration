table 50058 "E3 Asset Group Line"
{
    Caption = 'Asset Group Line';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Code"; Code[20])
        {
            Caption = 'Code';
            NotBlank = true;
            TableRelation = "E3 Asset Group Header".Code;
        }
        field(2; "Description"; Text[100])
        {
            Caption = 'Description';
        }
        field(3; "Default Assets Name"; Text[100])
        {
            Caption = 'Default Assets Name';
        }
        field(4; "Unit Code"; Code[20])
        {
            Caption = 'Unit (Global Dimension 1)';
            NotBlank = true;
            TableRelation = "Dimension Value".Code where("Global Dimension No." = const(1));
        }
        field(5; "No. Sequence"; Code[20])
        {
            Caption = 'No. Sequence';
            TableRelation = "No. Series".Code;
        }
        field(6; "FA Sub Class"; Code[10])
        {
            Caption = 'FA Sub Class';
            TableRelation = "FA Subclass".Code;
        }
        field(7; "Depreciation Years"; Decimal)
        {
            Caption = 'Depreciation Years';
            MinValue = 0;
        }
        field(8; "Depreciation Method"; Enum "FA Depreciation Method")
        {
            Caption = 'Depreciation Method';
        }
        field(9; "Depreciation %"; Decimal)
        {
            Caption = 'Depreciation %';
            MinValue = 0;
            MaxValue = 100;
        }
        field(10; "FA Class Code"; Code[10])
        {
            Caption = 'FA Class Code';
            ToolTip = 'Specifies the class that the fixed asset belongs to.';
            TableRelation = "FA Class";
        }
        field(11; "Depreciation Book Code"; Code[10])
        {
            Caption = 'Depreciation Book Code';
            ToolTip = 'Specifies the code for the depreciation book to which the line will be posted if you have selected Fixed Asset in the Type field for this line.';
            NotBlank = true;
            TableRelation = "Depreciation Book";
        }
        field(12; "FA Posting Group"; Code[20])
        {
            Caption = 'FA Posting Group';
            ToolTip = 'Specifies which posting group is used for the depreciation book when posting fixed asset transactions.';
            TableRelation = "FA Posting Group";
        }
        field(13; "Gen. Prod. Posting Group"; Code[10])
        {
            Caption = 'Gen. Prod. Posting Group';
            dataClassification = ToBeClassified;
            TableRelation = "Gen. Product Posting Group";
        }
    }

    keys
    {
        key(PK; Code, "Unit Code")
        {
            Clustered = true;
        }
    }

    trigger OnInsert()
    begin
        CheckKeyFields();
    end;

    trigger OnRename()
    begin
        CheckKeyFields();
    end;

    procedure GetLookupKey(): Text[41]
    begin
        if (Code = '') or ("Unit Code" = '') then
            exit('');

        exit(Code + '|' + "Unit Code");
    end;

    local procedure CheckKeyFields()
    begin
        TestField(Code);
        TestField("Unit Code");
        Validate(Code);
        Validate("Unit Code");
    end;
}
