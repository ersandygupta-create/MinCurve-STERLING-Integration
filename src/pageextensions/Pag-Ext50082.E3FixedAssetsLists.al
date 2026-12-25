pageextension 50082 "E3 Fixed Assets List" extends "Fixed Asset List"
{
    layout
    {
        addafter(Acquired)
        {
            field(IsSent; Rec.IsSent)
            {
                ApplicationArea = All;
                Caption = 'IsSent';
                ToolTip = 'Specifies whether the record has been sent.';
            }
            field(Response; Rec.Response)
            {
                ApplicationArea = All;
                Caption = 'Response';
                ToolTip = 'Specifies the API response message.';
            }
        }
    }

    actions
    {
        addlast(Processing)
        {
            action(SendFixedAssets)
            {
                ApplicationArea = All;
                Caption = 'Send Fixed Assets';
                ToolTip = 'Send selected fixed assets individually to the HIS API.';
                Image = SendTo;
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    FixedAssets: Record "Fixed Asset";
                    FixedAssetsMgmt: Codeunit "E3 Fixed Assets Mgmt.";
                begin
                    CurrPage.SetSelectionFilter(FixedAssets);

                    if FixedAssets.IsEmpty() then
                        Error('Please select at least one fixed asset.');

                    if FixedAssets.Get(Rec."No.") then begin
                        if not TryValidateMandatoryFields(Rec, ErrorTextLocal) then
                            Error(ErrorTextLocal);
                        FixedAssetsMgmt.SendFixedAssetsDetails(FixedAssets);
                    end;

                end;
            }
        }

    }
    procedure TryValidateMandatoryFields(FixedAsset: Record "Fixed Asset"; var ErrorText: Text): Boolean
    var
        FADeprBook: Record "FA Depreciation Book";
        MissingFields: List of [Text];
    begin
        if FixedAsset.Description = '' then
            MissingFields.Add(FixedAsset.FieldCaption(Description));
        if FixedAsset."Global Dimension 1 Code" = '' then
            MissingFields.Add(FixedAsset.FieldCaption("Global Dimension 1 Code"));
        if FixedAsset."Global Dimension 2 Code" = '' then
            MissingFields.Add(FixedAsset.FieldCaption("Global Dimension 2 Code"));
        if FixedAsset."Category Type" = '' then
            MissingFields.Add(FixedAsset.FieldCaption("Category Type"));
        if FixedAsset."Subcategory Type Level1" = '' then
            MissingFields.Add(FixedAsset.FieldCaption("Subcategory Type Level1"));
        if FixedAsset."Subcategory Type Level2" = '' then
            MissingFields.Add(FixedAsset.FieldCaption("Subcategory Type Level2"));
        if FixedAsset."FA Location Code" = '' then
            MissingFields.Add(FixedAsset.FieldCaption("FA Location Code"));
        if FixedAsset."Model No." = '' then
            MissingFields.Add(FixedAsset.FieldCaption("Model No."));
        if FixedAsset."Serial No." = '' then
            MissingFields.Add(FixedAsset.FieldCaption("Serial No."));
        if FixedAsset."Vendor No." = '' then
            MissingFields.Add(FixedAsset.FieldCaption("Vendor No."));
        if FixedAsset."Manufacturer Code" = '' then
            MissingFields.Add(FixedAsset.FieldCaption("Manufacturer Code"));
        if FixedAsset."Vendor No." = '' then
            MissingFields.Add(FixedAsset.FieldCaption("Vendor No."));
        FADeprBook.Reset();
        FADeprBook.SetRange("FA No.", FixedAsset."No.");

        if FADeprBook.Find('-') then begin
            if FADeprBook."No. of Depreciation Months" = 0 then
                MissingFields.Add(FADeprBook.FieldCaption("No. of Depreciation Months"));

        end;


        if MissingFields.Count() > 0 then begin
            ErrorText := StrSubstNo(
                'Missing mandatory Fixed Asset fields for %1: %2.',
                FixedAsset."No.",
                JoinTextList(MissingFields, ', '));
            exit(false);
        end;

        exit(true);
    end;

    local procedure JoinTextList(Values: List of [Text]; Delimiter: Text): Text
    var
        Result: Text;
        Item: Text;
    begin
        foreach Item in Values do
            if Result = '' then
                Result := Item
            else
                Result += Delimiter + Item;
        exit(Result);
    end;


    var
        ErrorTextLocal: Text;
}