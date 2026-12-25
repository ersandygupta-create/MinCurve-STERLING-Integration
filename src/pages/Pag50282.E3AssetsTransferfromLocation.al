page 50282 "E3 Asset Transfer"
{
    Caption = 'Asset Transfer To Location';
    PageType = List;
    SourceTable = "E3 Fixed Asset Transfer";
    SourceTableView = where(IsPosted = filter(false));
    ApplicationArea = All;
    UsageCategory = Lists;
    InsertAllowed = true;
    ModifyAllowed = true;
    DeleteAllowed = false;
    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                    Editable = false;
                    Visible = false;
                    ToolTip = 'Specifies the transfer entry number.';
                }
                field("Transfer Date"; Rec."Transfer Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the transfer date.';
                }
                field("Fixed Assets No"; Rec."Fixed Assets No")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the fixed asset number.';
                }
                field("Shortcut Dimension 1 Code"; Rec."Shortcut Dimension 1 Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the business unit dimension code.';
                    Editable = false;
                }
                field("Unit Name"; Rec."Unit Name")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Unit Name';
                }
                field("From FA Location Code"; Rec."From FA Location Code")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the source fixed asset location code.';
                }
                field("From FA Location Name"; Rec."From FA Location Name")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the source fixed asset location name.';
                }
                field("From Department"; Rec."From Department")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the source department.';
                }
                field("From Department Name"; Rec."From Department Name")
                {
                    ApplicationArea = all;
                    ToolTip = 'From Department Name';
                    Editable = false;
                }
                field("To unit code"; Rec."To Unit Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the business unit dimension code.';
                }
                field("To Unit Code Name"; Rec."To Unit Code Name")
                {
                    ApplicationArea = All;
                    Editable = true;
                    ToolTip = 'Unit Name';
                }

                field("To FA Location Code"; Rec."To FA Location Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the destination fixed asset location code.';
                }
                field("To FA Location Name"; Rec."To FA Location Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the destination fixed asset location name.';
                }

                field("To Department"; Rec."To Department")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the destination department.';
                }
                field("To Department Name"; Rec."To Department Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'To Department Name';

                }

                field("Assets Name"; Rec."Assets Name")
                {
                    ApplicationArea = All;
                    Caption = 'Asset Name';
                    Visible = true;
                    ToolTip = 'Specifies the asset name.';
                }
                field("Asset Sticker Name"; Rec."Asset Sticker Name")
                {
                    ApplicationArea = All;
                    Caption = 'Asset Sticker Name';
                    Visible = true;
                    ToolTip = 'Specifies the asset name.';
                }
                field("Indent Booklet No."; Rec."Indent Booklet No.")
                {
                    ApplicationArea = All;
                    Caption = 'Indent Booklet No.';
                    ToolTip = 'Specifies the Indent Booklet No.';
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action("Update Fixed Asset")
            {
                ApplicationArea = All;
                Caption = 'Update Fixed Asset';
                Image = UpdateDescription;
                Promoted = true;
                PromotedCategory = Process;
                ToolTip = 'Update the fixed asset with the destination details and open the QR code label report for printing.';

                trigger OnAction()
                var
                    FixedAsset: Record "Fixed Asset";
                    AssetTransfer: Record "E3 Fixed Asset Transfer";
                begin
                    if Rec.IsPosted then
                        Error('This Fixed Asset Transfer is already posted and cannot be modified.');

                    if Rec."Fixed Assets No" = '' then
                        Error('Please select a Fixed Asset No.');

                    Rec.TestField("Assets Name");

                    if not FixedAsset.Get(Rec."Fixed Assets No") then
                        Error('Fixed Asset %1 does not exist.', Rec."Fixed Assets No");

                    // FixedAsset.Validate("Building Code", Rec."To Building Code");
                    // FixedAsset.Validate("Room/Ward No.", Rec."To Room/Ward No. Code");
                    // FixedAsset.Validate("Custodian ID", Rec."To Custodian Code");
                    FixedAsset.Validate("Global Dimension 2 Code", Rec."To Department");
                    FixedAsset.Validate("Global Dimension 1 Code", rec."To Unit Code");

                    FixedAsset.Modify(true);
                    Rec.IsPosted := true;
                    Rec.Modify(true);

                    AssetTransfer.SetRange("Entry No.", Rec."Entry No.");
                    Commit();
                    CurrPage.Update(false);
                    Report.RunModal(Report::"FA Transfer QR Code Print", true, false, AssetTransfer);
                end;
            }
        }
    }
}
