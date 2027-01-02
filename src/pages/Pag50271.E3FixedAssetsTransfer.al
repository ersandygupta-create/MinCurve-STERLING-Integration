page 50271 "E3 Fixed Asset Transfer List"
{
    Caption = 'Fixed Asset Transfer';
    PageType = ListPart;
    SourceTable = "E3 Fixed Asset Transfer";
    ApplicationArea = All;
    UsageCategory = Lists;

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
                    Editable = IsLineEditable;
                    ToolTip = 'Specifies the transfer date.';
                }
                field("Fixed Assets No"; Rec."Fixed Assets No")
                {
                    ApplicationArea = All;
                    Editable = IsLineEditable;
                    ToolTip = 'Specifies the fixed asset number.';
                }
                field("Shortcut Dimension 1 Code"; Rec."Shortcut Dimension 1 Code")
                {
                    ApplicationArea = All;
                    Editable = IsLineEditable;
                    ToolTip = 'Specifies the business unit dimension code.';
                }
                field("From FA Location Code"; Rec."From FA Location Code")
                {
                    ApplicationArea = All;
                    Editable = IsLineEditable;
                    Visible = false;
                    ToolTip = 'Specifies the source fixed asset location code.';
                }
                field("From FA Location Name"; Rec."From FA Location Name")
                {
                    ApplicationArea = All;
                    Editable = false;
                    Visible = false;
                    ToolTip = 'Specifies the source fixed asset location name.';
                }

                field("To FA Location Code"; Rec."To FA Location Code")
                {
                    ApplicationArea = All;
                    Editable = IsLineEditable;
                    ToolTip = 'Specifies the destination fixed asset location code.';
                }
                field("To FA Location Name"; Rec."To FA Location Name")
                {
                    ApplicationArea = All;
                    Editable = false;
                    ToolTip = 'Specifies the destination fixed asset location name.';
                }
                field("From Department"; Rec."From Department")
                {
                    ApplicationArea = All;
                    Editable = IsLineEditable;
                    ToolTip = 'Specifies the source department.';
                }
                field("To Department"; Rec."To Department")
                {
                    ApplicationArea = All;
                    Editable = IsLineEditable;
                    ToolTip = 'Specifies the destination department.';
                }


                field("Assets Name"; Rec."Assets Name")
                {
                    ApplicationArea = All;
                    Editable = IsLineEditable;
                    Caption = 'Asset Sticker';
                    Visible = true;
                    ToolTip = 'Specifies the asset name.';
                }
                field("Indent Booklet No."; Rec."Indent Booklet No.")
                {
                    ApplicationArea = All;
                    Editable = IsLineEditable;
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
                ToolTip = 'Update the fixed asset with the destination building, room or ward, and custodian details.';

                trigger OnAction()
                var
                    FixedAsset: Record "Fixed Asset";
                begin
                    if Rec.IsPosted then
                        Error('This Fixed Asset Transfer is already posted and cannot be modified.');

                    if Rec."Fixed Assets No" = '' then
                        Error('Please select a Fixed Asset No.');

                    if not FixedAsset.Get(Rec."Fixed Assets No") then
                        Error('Fixed Asset %1 does not exist.', Rec."Fixed Assets No");

                    FixedAsset.Validate("Global Dimension 2 Code", Rec."To Department");
                    FixedAsset.Validate("Global Dimension 1 Code", rec."To Unit Code");

                    FixedAsset.Modify(true);
                    FixedAsset.Modify(true);
                    Rec.IsPosted := true;
                    Rec.Modify(true);

                    CurrPage.Update(false);

                    Message('Fixed Asset %1 has been updated successfully.', FixedAsset."No.");
                end;
            }
        }
    }
    trigger OnAfterGetRecord()
    begin
        IsLineEditable := not Rec.IsPosted;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        IsLineEditable := true;
    end;

    var
        IsLineEditable: Boolean;

}