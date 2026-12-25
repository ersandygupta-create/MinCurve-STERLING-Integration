table 50098 "E3 Fixed Asset Transfer"
{
    Caption = 'Fixed Asset Transfer';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            DataClassification = CustomerContent;
            AutoIncrement = true;
            Editable = false;
        }
        field(2; "Transfer Date"; Date)
        {
            Caption = 'Transfer Date';
            DataClassification = CustomerContent;
        }
        field(3; "Fixed Assets No"; Code[20])
        {
            Caption = 'Fixed Assets No';
            DataClassification = CustomerContent;
            TableRelation = "Fixed Asset"."No.";
            trigger OnValidate()
            var
                FixedAsset: Record "Fixed Asset";
            begin
                "Shortcut Dimension 1 Code" := '';
                "From Department" := '';
                "From FA Location Code" := '';
                "From FA Location Name" := '';

                if "Fixed Assets No" <> '' then
                    if FixedAsset.Get("Fixed Assets No") then begin
                        "Shortcut Dimension 1 Code" := FixedAsset."Global Dimension 1 Code";
                        "From Department" := FixedAsset."Global Dimension 2 Code";
                        "From FA Location Code" := FixedAsset."FA Location Code";
                        "Assets Name" := FixedAsset.Description;
                        "Model No." := FixedAsset."Model No.";
                        "Serial No." := FixedAsset."Serial No.";

                        Validate("From FA Location Code");
                        Validate("Shortcut Dimension 1 Code");
                        Validate("From Department");
                        Validate("To Department");
                        Validate("To Unit Code");
                    end;
                UpdateAssetStickerName();
            end;
        }
        field(4; "Shortcut Dimension 1 Code"; Code[20])
        {
            Caption = 'From Unit Code';
            TableRelation = "Dimension Value".Code WHERE("Global Dimension No." = CONST(1));
            ValidateTableRelation = false;
            DataClassification = CustomerContent;
            trigger OnValidate()
            var
                DimValue: Record "Dimension Value";
            begin
                DimValue.Reset();
                DimValue.SetRange(Code, "Shortcut Dimension 1 Code");
                DimValue.SetRange("Dimension Code", 'UNIT');
                if DimValue.find('-') then
                    "Unit Name" := DimValue.Name;
            end;
        }
        field(21; "Unit Name"; Text[60])
        {
            Caption = 'From Unit Code Name';
            DataClassification = CustomerContent;
        }
        field(5; "From FA Location Code"; Code[20])
        {
            Caption = 'From FA Location Code';
            DataClassification = CustomerContent;
            TableRelation = "FA Location".Code;

            trigger OnValidate()
            var
                FALocation: Record "FA Location";
            begin
                "From FA Location Name" := '';

                if "From FA Location Code" <> '' then
                    if FALocation.Get("From FA Location Code") then
                        "From FA Location Name" := FALocation.Name;
            end;
        }
        field(6; "From FA Location Name"; Text[100])
        {
            Caption = 'From FA Location Name';
            DataClassification = CustomerContent;
            Editable = false;
        }




        field(15; "To FA Location Code"; Code[20])
        {
            Caption = 'To FA Location Code';
            DataClassification = CustomerContent;
            TableRelation = "FA Location".Code;

            trigger OnValidate()
            var
                FALocation: Record "FA Location";
            begin
                "To FA Location Name" := '';

                if "To FA Location Code" <> '' then
                    if FALocation.Get("To FA Location Code") then
                        "To FA Location Name" := FALocation.Name;
            end;
        }
        field(16; "To FA Location Name"; Text[100])
        {
            Caption = 'To FA Location Name';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(17; "From Department"; Code[20])
        {
            Caption = 'From Department';
            TableRelation = "Dimension Value".Code WHERE("Global Dimension No." = CONST(2));
            ValidateTableRelation = false;

            DataClassification = CustomerContent;

            trigger OnValidate()
            var
                DimValue: Record "Dimension Value";
            begin
                DimValue.Reset();
                DimValue.SetRange(Code, "From Department");
                DimValue.SetRange("Dimension Code", 'DEPT');
                if DimValue.find('-') then
                    "From Department Name" := DimValue.Name;
            end;
        }
        field(22; "From Department Name"; Text[100])
        {
            Caption = 'From Department Name';
            DataClassification = CustomerContent;
        }
        field(18; "To Department"; Code[20])
        {
            Caption = 'To Department';
            DataClassification = CustomerContent;
            TableRelation = "Dimension Value".Code WHERE("Global Dimension No." = CONST(2));
            ValidateTableRelation = false;
            trigger OnValidate()
            var
                DimValue: Record "Dimension Value";
            begin
                DimValue.Reset();
                DimValue.SetRange(Code, "To Department");
                DimValue.SetRange("Dimension Code", 'DEPT');
                if DimValue.find('-') then
                    "To Department Name" := DimValue.Name;
            end;

        }
        field(24; "To Department Name"; Text[100])
        {
            Caption = 'To Department Name';
            DataClassification = CustomerContent;
        }
        field(25; IsPosted; Boolean)
        {
            Caption = 'IsPosted';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(26; "Indent Booklet No."; Text[60])
        {
            Caption = 'Indent Booklet No.';
            DataClassification = CustomerContent;
        }
        field(27; "Assets Name"; Text[200])
        {
            Caption = 'Assets Name';
            DataClassification = CustomerContent;
            trigger OnValidate()
            begin
                UpdateAssetStickerName();
            end;

        }
        field(28; "Model No."; Text[50])
        {
            Caption = 'Model No.';
            DataClassification = CustomerContent;
        }
        field(29; "Serial No."; Text[50])
        {
            Caption = 'Serial No.';
            ToolTip = 'Specifies the fixed asset''s serial number.';
            OptimizeForTextSearch = true;
        }
        field(30; "Asset Sticker Name"; Text[512])
        {
            Caption = 'Asset Sticker Name';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(31; "To Unit Code"; Code[20])
        {
            Caption = 'To Unit code';
            TableRelation = "Dimension Value".Code WHERE("Global Dimension No." = CONST(1));
            ValidateTableRelation = false;
            DataClassification = CustomerContent;
            trigger OnValidate()
            var
                DimValue: Record "Dimension Value";
            begin
                DimValue.Reset();
                DimValue.SetRange(Code, "To Unit Code");
                DimValue.SetRange("Dimension Code", 'UNIT');
                if DimValue.find('-') then
                    "To Unit Code Name" := DimValue.Name;
            end;
        }
        field(32; "To Unit Code Name"; Text[60])
        {
            Caption = 'Unit Name';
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
    trigger OnInsert()
    begin
        if "Transfer Date" = 0D then
            "Transfer Date" := WorkDate();
    end;

    // trigger OnModify()
    // begin
    //     if xRec.IsPosted then
    //         Error('Posted Fixed Asset Transfer cannot be modified.');
    // end;

    trigger OnDelete()
    begin
        if IsPosted then
            Error('Posted Fixed Asset Transfer cannot be deleted.');
    end;

    local procedure UpdateAssetStickerName()
    var
        DepartmentLocation: Record Location;
        FixedAsset: Record "Fixed Asset";
        DepartmentName: Text[100];
        FromDepartmentName: Text[100];
    begin
        "Asset Sticker Name" := '';
        if "Fixed Assets No" = '' then
            exit;

        if "To Department" <> '' then
            DepartmentName := "To Department Name";

        if "Serial No." = '' then
            if FixedAsset.Get("Fixed Assets No") then
                "Serial No." := FixedAsset."Serial No.";

        "Asset Sticker Name" := StrSubstNo('%1/%2/%3/%4/%5',
            CopyStr(CompanyName(), 1, 2), DepartmentName, "Assets Name", "Fixed Assets No",
            Date2DMY(WorkDate(), 3), UpperCase("Serial No."));
    end;

}