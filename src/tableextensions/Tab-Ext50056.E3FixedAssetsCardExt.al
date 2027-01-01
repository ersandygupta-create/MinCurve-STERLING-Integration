tableextension 50056 "E3 HIS Fixed Asset" extends "Fixed Asset"
{
    fields
    {
        field(50000; "Model No."; Text[50])
        {
            Caption = 'Model No.';
            DataClassification = CustomerContent;
        }
        field(50001; "QR Code"; Media)
        {
            Caption = 'QR Code';
        }
        field(50002; "Old Asset Code"; Text[60])
        {
            Caption = 'Old Asset Code';
        }
        field(50003; "Sub Asset Group Name"; code[50])
        {
            TableRelation = E3SubAssetGroupName.Code;
            Caption = 'Sub Asset Group Name';
        }
        field(50004; "Nature Of Asset"; Enum E3NatureOfAsset)
        {
            Caption = 'Nature of Asset';
        }
        field(50005; Qty; Decimal)
        {
            Caption = 'Quantity';
        }
        field(50006; Remark; Text[200])
        {
            Caption = 'Remark';
        }
        field(50007; "Remarks 1"; Text[100])
        {
            Caption = 'Remarks 1';
            DataClassification = CustomerContent;
        }
        field(50008; "Remarks 2"; Text[100])
        {
            Caption = 'Remarks 2';
            DataClassification = CustomerContent;
        }
        field(50009; "Insurance Value"; Decimal)
        {
            Caption = 'Insurance Value';
            DataClassification = CustomerContent;
            DecimalPlaces = 0 : 2;
        }
        field(50010; IsSent; Boolean)
        {
            Caption = 'IsSent';
            DataClassification = CustomerContent;
        }
        field(50011; Response; Text[100])
        {
            Caption = 'Response';
            DataClassification = CustomerContent;
        }
        field(50012; "Manufacturer Code"; Code[20])
        {
            Caption = 'Manufacturer Code';
            DataClassification = CustomerContent;
            tableRelation = "E3 Manufacturer Type".Code;
        }
        field(50013; "Criticality Type"; Enum "E3 Criticality Type")
        {
            Caption = 'Criticality Type';
            DataClassification = CustomerContent;
        }
        field(50014; "Category Type"; Code[20])
        {
            Caption = 'Category Type';
            DataClassification = CustomerContent;
            TableRelation = "E3 Category Type".Code;
        }
        field(50015; "Subcategory Type Level1"; Code[20])
        {
            Caption = 'Subcategory Type Level1';
            DataClassification = CustomerContent;
            TableRelation = "E3 Subcategory Type L1".Code;
        }
        field(50016; "Subcategory Type Level2"; Code[20])
        {
            Caption = 'Subcategory Type Level2';
            DataClassification = CustomerContent;
        }
    }
    trigger OnBeforeRename()
    begin
        if (Rec."No." <> xRec."No.") and (xRec."No." <> '') then
            Error('You cannot modify the FA No.');
    end;

    procedure GetQRCodeCaption(): Text
    begin
        if Rec.Description = '' then
            exit(Rec."No.");

        exit(StrSubstNo('%1 · %2', Rec."No.", Rec.Description));
    end;

}
