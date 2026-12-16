table 50057 "E3 Asset Group Header"
{
    Caption = 'Asset Group Header';
    DataClassification = CustomerContent;
    LookupPageId = "E3 Asset Group List";
    DrillDownPageId = "E3 Asset Group List";

    fields
    {
        field(1; "Code"; Code[20])
        {
            Caption = 'Code';
            NotBlank = true;
        }
        field(2; "Description"; Text[100])
        {
            Caption = 'Description';
        }
        field(3; "Default Assets Name"; Text[100])
        {
            Caption = 'Default Assets Name';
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
        TestField(Code);
    end;

    trigger OnDelete()
    begin
        CheckNoLines(Code);
    end;

    trigger OnRename()
    begin
        TestField(Code);
        CheckNoLines(xRec.Code);
    end;

    local procedure CheckNoLines(GroupCode: Code[20])
    var
        AssetGroupLine: Record "E3 Asset Group Line";
        AssetGroupHasLinesErr: Label 'Remove the lines for asset group %1 before deleting or renaming it.', Comment = '%1 = asset group code';
    begin
        AssetGroupLine.SetRange(Code, GroupCode);
        if not AssetGroupLine.IsEmpty() then
            Error(AssetGroupHasLinesErr, GroupCode);
    end;
}
