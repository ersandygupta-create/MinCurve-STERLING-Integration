page 50229 "E3 Capitalization Lines"
{
    Caption = 'Capitalization Lines';
    PageType = List;
    SourceTable = "E3 Capitalization Line";
    ApplicationArea = All;
    UsageCategory = Lists;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    Editable = false;
                    ToolTip = 'Shows the system-assigned entry number.';
                }
                field("Line No."; Rec."Line No.")
                {
                    Editable = false;
                    ToolTip = 'Shows the capitalization line number.';
                }
                field("Split Sequence"; Rec."Split Sequence")
                {
                    Editable = false;
                    ToolTip = 'Shows the sequence of each split row for the original receipt line.';
                }
                field("GRN Line No."; Rec."GRN Line No.")
                {
                    Editable = false;
                    ToolTip = 'Shows the posted receipt line number.';
                }
                field("Receipt No."; Rec."Receipt No.")
                {
                    Editable = false;
                    ToolTip = 'Shows the posted purchase receipt number.';
                }
                field("Item No."; Rec."Item No.")
                {
                    Editable = false;
                    ToolTip = 'Shows the item number.';
                }
                field("Description"; Rec."Description")
                {
                    Editable = false;
                    ToolTip = 'Shows the item description.';
                }
                field("Quantity"; Rec."Quantity")
                {
                    Editable = false;
                    ToolTip = 'Shows the receipt quantity.';
                }
                field("Unit of Measure Code"; Rec."Unit of Measure Code")
                {
                    Editable = false;
                    ToolTip = 'Shows the unit of measure for the quantity.';
                }
                field("Capitalisation Type"; Rec."Capitalisation Type")
                {
                    Editable = (Rec."Split Sequence" = 0) and not Rec.Split and (Rec."Reference Asset No." = '');
                    ToolTip = 'Specifies how the receipt line is grouped for capitalization.';
                }
                field("Assets Group Code"; Rec."Assets Group Code")
                {
                    Editable = false;
                    ToolTip = 'Shows the asset group code.';
                }
                field("Assets Group"; Rec."Assets Group")
                {
                    Editable = false;
                    ToolTip = 'Shows the asset group description.';
                }
                field("Unit Code"; Rec."Unit Code")
                {
                    Editable = false;
                    ToolTip = 'Shows the unit dimension code.';
                }
                field("Dept Code"; Rec."Dept Code")
                {
                    Editable = false;
                    ToolTip = 'Shows the department dimension code.';
                }
                field("Location Code"; Rec."Location Code")
                {
                    Editable = false;
                    ToolTip = 'Shows the receipt location code.';
                }
                field("Vendor Code"; Rec."Vendor Code")
                {
                    Editable = false;
                    ToolTip = 'Shows the vendor code.';
                }
                field("Vendor Name"; Rec."Vendor Name")
                {
                    Editable = false;
                    ToolTip = 'Shows the vendor name.';
                }
                field("Receipt Date"; Rec."Receipt Date")
                {
                    Editable = false;
                    ToolTip = 'Shows the receipt date.';
                }
                field("Challan No."; Rec."Challan No.")
                {
                    Editable = false;
                    ToolTip = 'Shows the challan number.';
                }
                field("Challan Date"; Rec."Challan Date")
                {
                    Editable = false;
                    ToolTip = 'Shows the challan date.';
                }
                field("Invoice No."; Rec."Invoice No.")
                {
                    Editable = false;
                    ToolTip = 'Shows the invoice number.';
                }
                field("Invoice Date"; Rec."Invoice Date")
                {
                    Editable = false;
                    ToolTip = 'Shows the invoice date.';
                }
                field("Order No."; Rec."Order No.")
                {
                    Editable = false;
                    ToolTip = 'Shows the purchase order number.';
                }
                field("Split"; Rec."Split")
                {
                    Editable = false;
                    ToolTip = 'Shows whether the line is split.';
                }
                field("Units to Create"; Rec."Units to Create")
                {
                    Editable = false;
                    ToolTip = 'Shows the number of assets to create from the line.';
                }
                field("Cumulative Start"; Rec."Cumulative Start")
                {
                    Editable = false;
                    ToolTip = 'Shows the starting offset for asset creation.';
                }
                field("Group Line Check"; Rec."Group Line Check")
                {
                    Editable = false;
                    ToolTip = 'Shows whether an asset group line exists for the group and unit.';
                }
                field("Line Amount (INR)"; Rec."Line Amount (INR)")
                {
                    Editable = false;
                    ToolTip = 'Shows the line amount in Indian rupees.';
                }
                field("Status"; Rec."Status")
                {
                    Editable = false;
                    ToolTip = 'Shows the capitalization status.';
                }
                field("Reference Asset No."; Rec."Reference Asset No.")
                {
                    ToolTip = 'Shows the fixed asset number created for this capitalization line.';
                }
                field("Asset Name"; Rec."Asset Name")
                {
                    ToolTip = 'Asset Name';
                }
                field("Capitalization Date"; Rec."Capitalization Date")
                {
                    ApplicationArea = All;
                    Caption = 'Capitalization Date (Put to Use Date)';
                    ToolTip = 'Specifies the capitalization date or put to use date of the fixed asset.';
                }
                field("Serial No."; Rec."Serial No.")
                {
                    ApplicationArea = All;
                    Caption = 'Serial No.';
                    ToolTip = 'Specifies the fixed asset''s serial number.';
                }
                field("Model No."; Rec."Model No.")
                {
                    ApplicationArea = All;
                    Caption = 'Model No.';
                    ToolTip = 'Specifies the model number of the fixed asset.';
                }
                field("Nature Of Asset"; Rec."Nature Of Asset")
                {
                    ApplicationArea = All;
                    Caption = 'Nature of Asset';
                    ToolTip = 'Specifies the nature of the fixed asset.';
                }
                field("FA Location Code"; Rec."FA Location Code")
                {
                    ApplicationArea = All;
                    Caption = 'FA Location Code';
                    ToolTip = 'Specifies the location where the fixed asset is located.';
                }
                field("Category Type"; Rec."Category Type")
                {
                    ApplicationArea = All;
                    Caption = 'Category Type';
                    ToolTip = 'Specifies the category type of the fixed asset.';
                }
                field("Subcategory Type Level1"; Rec."Subcategory Type Level1")
                {
                    ApplicationArea = All;
                    Caption = 'Subcategory Type Level 1';
                    ToolTip = 'Specifies the first-level subcategory of the fixed asset.';
                }
                field("Subcategory Type Level2"; Rec."Subcategory Type Level2")
                {
                    ApplicationArea = All;
                    Caption = 'Subcategory Type Level 2';
                    ToolTip = 'Specifies the second-level subcategory of the fixed asset.';
                }
                field("Manufacturer Code"; Rec."Manufacturer Code")
                {
                    ApplicationArea = All;
                    Caption = 'Manufacturer Code';
                    ToolTip = 'Specifies the manufacturer of the fixed asset.';
                }
                field("Criticality Type"; Rec."Criticality Type")
                {
                    ApplicationArea = All;
                    Caption = 'Criticality Type';
                    ToolTip = 'Specifies the criticality type of the fixed asset.';
                }
                field("Purchase Invoice No."; Rec."Purchase Invoice No.")
                {
                    ApplicationArea = all;
                    Caption = 'Purchase Invoice No.';
                    ToolTip = 'Purchase Invoice No.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(MasterCreationUpdate)
            {
                ApplicationArea = All;
                Caption = 'Master Creation/ Update';
                Image = FixedAssets;
                Promoted = true;
                PromotedCategory = Process;
                PromotedOnly = true;
                AccessByPermission = tabledata "Fixed Asset" = I;
                ToolTip = 'Create a fixed asset card for the current line and save the asset number on the line.';

                trigger OnAction()
                var
                    SelectedLine: Record "E3 Capitalization Line";
                    CreateCapitalizationAsset: Codeunit "E3 Create Capital. Asset Mgmt.";
                    CreatedCount: Integer;
                    CreationResultMsg: Label 'Fixed asset cards created: %1.', Comment = '%1 = created count';
                begin
                    CurrPage.SaveRecord();
                    CurrPage.SetSelectionFilter(SelectedLine);
                    if not SelectedLine.FindSet(true) then
                        exit;

                    repeat
                        CreateCapitalizationAsset.CreateAsset(SelectedLine);
                        CreatedCount += 1;
                    until SelectedLine.Next() = 0;

                    Rec.Get(Rec."Entry No.");
                    CurrPage.Update(false);
                    Message(CreationResultMsg, CreatedCount);
                end;
            }
            action(MasterReview)
            {
                ApplicationArea = All;
                Caption = 'Master Review';
                Image = Item;
                Promoted = true;
                PromotedCategory = Process;
                PromotedOnly = true;
                AccessByPermission = tabledata Item = R;
                ToolTip = 'Open the item card linked to the item number on the current line.';

                trigger OnAction()
                var
                    Item: Record Item;
                    ItemNotFoundErr: Label 'Item %1 was not found.', Comment = '%1 = item number';
                begin
                    Rec.TestField("Item No.");
                    if not Item.Get(Rec."Item No.") then
                        Error(ItemNotFoundErr, Rec."Item No.");

                    Page.Run(Page::"Item Card", Item);
                end;
            }
            action(FAMasterReview)
            {
                ApplicationArea = All;
                Caption = 'FA Master Review';
                Image = FixedAssets;
                Promoted = true;
                PromotedCategory = Process;
                PromotedOnly = true;
                AccessByPermission = tabledata "Fixed Asset" = R;
                ToolTip = 'Open the fixed asset card linked to the reference asset number on the current line.';

                trigger OnAction()
                var
                    FixedAsset: Record "Fixed Asset";
                    AssetNotFoundErr: Label 'Fixed asset %1 was not found.', Comment = '%1 = reference asset number';
                begin
                    Rec.TestField("Reference Asset No.");
                    if not FixedAsset.Get(Rec."Reference Asset No.") then
                        Error(AssetNotFoundErr, Rec."Reference Asset No.");

                    Page.Run(Page::"Fixed Asset Card", FixedAsset);
                end;
            }
            action(SplitLines)
            {
                ApplicationArea = All;
                Caption = 'Split Lines';
                Image = Splitlines;
                Promoted = true;
                PromotedCategory = Process;
                PromotedOnly = true;
                ToolTip = 'Split the full quantity into individual unit lines.';
                AccessByPermission = tabledata "E3 Capitalization Line" = IM;

                trigger OnAction()
                var
                    SelectedLines: Record "E3 Capitalization Line";
                begin
                    CurrPage.SaveRecord();
                    CurrPage.SetSelectionFilter(SelectedLines);

                    if SelectedLines.FindSet() then
                        repeat
                            SelectedLines.SplitIntoUnits();
                        until SelectedLines.Next() = 0;

                    CurrPage.Update(false);
                end;
            }

            action(CreateInvoicesForSelected)
            {
                ApplicationArea = All;
                Caption = 'Create Invoices for Selected';
                Image = Create;
                Promoted = true;
                PromotedCategory = Process;
                ToolTip = 'Generates Purchase Invoices for the selected Posted Purchase Receipt records.';

                trigger OnAction()
                var
                    CapatlizationLines: Record "E3 Capitalization Line";
                    PurchRcptHeader2: Record "Purch. Rcpt. Header";
                    GRNInvoiceMgmt: Codeunit "E3 GRN Invoice Management";
                    FirstBUCode: Code[20];
                begin
                    CurrPage.SetSelectionFilter(CapatlizationLines);

                    if not CapatlizationLines.FindSet() then
                        Error('Please select at least one Capitalization Line.');

                    // Create invoices after successful validation
                    GRNInvoiceMgmt.CreateInvoicesFromSelectedReceipts(CapatlizationLines);
                end;
            }
        }
    }
}
