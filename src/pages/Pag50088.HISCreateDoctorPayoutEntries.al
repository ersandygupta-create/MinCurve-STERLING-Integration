page 50088 "E3 HIS Doctor Payout Entries"
{

    ApplicationArea = All;
    Caption = 'HIS Doctor Payout Entries';
    PageType = List;
    Editable = true;

    SourceTableView = Sorting("Entry No.") where(IsCreated = filter(false));
    SourceTable = "E3 HIS Doctor Payout";
    UsageCategory = Lists;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the unique entry number.';
                }
                field("Doctors Code"; Rec."Doctors Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the doctor code.';
                }
                field("Doctor Name"; Rec."Doctor Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the doctor name.';
                }
                field("Payout Category"; Rec."Payout Category")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the payout category.';
                    trigger OnLookup(var Text: Text): Boolean
                    var
                        DoctorMapping: Record "E3 HIS GL Accounts Mapping";
                        DoctorPayoutSetup: Page "E3 HIS Doctor Payout Setup";
                        CategoryTooLongErr: Label 'Payout category %1 exceeds the maximum length of %2 characters.';
                    begin
                        DoctorPayoutSetup.LookupMode(true);
                        if DoctorPayoutSetup.RunModal() <> Action::LookupOK then
                            exit(false);

                        DoctorPayoutSetup.GetRecord(DoctorMapping);
                        if StrLen(DoctorMapping."Service/Station Head") > MaxStrLen(Rec."Payout Category") then
                            Error(CategoryTooLongErr, DoctorMapping."Service/Station Head", MaxStrLen(Rec."Payout Category"));

                        Text := DoctorMapping."Service/Station Head";
                        exit(true);
                    end;

                }
                field("Document Date"; Rec."Document Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the payout document date.';
                }
                field("Reference No"; Rec."Reference No")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the reference number.';
                }
                field("Reference Date"; Rec."Reference Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the reference date.';
                }
                field("TDS Base Amount"; Rec."TDS Base Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the base amount on which TDS is calculated.';
                }
                field("TDS Section"; Rec."TDS Section")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the applicable TDS section.';
                }
                field("TDS Amount"; Rec."TDS Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the deducted TDS amount.';
                }
                field("Net Amount"; Rec."Net Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the net payout amount after TDS deduction.';
                }

                // Global Dimension 1
                field("Global Dimension 1 Code"; Rec."Global Dimension 1 Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the Global Dimension 1 code (GD1).';
                }
                field("Global Dimension 1 Name"; Rec."Global Dimension 1 Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the Global Dimension 1 name.';
                    Editable = false;
                }

                // Shortcut Dimension 3
                field("Shortcut Dimension 3 Code"; Rec."Shortcut Dimension 3 Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the Shortcut Dimension 3 code.';
                }
                field("Shortcut Dimension 3 Name"; Rec."Shortcut Dimension 3 Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the Shortcut Dimension 3 name.';
                    Editable = false;
                }

                // Global Dimension 2
                field("Global Dimension 2 Code"; Rec."Global Dimension 2 Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the Global Dimension 2 code (GD2).';
                }
                field("Global Dimension 2 Name"; Rec."Global Dimension 2 Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the Global Dimension 2 name.';
                    Editable = false;
                }
                field("Line Narration"; Rec."Line Narration")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the narration for the doctor payout entry.';
                }
                field("Month Year"; Rec."Month Year")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the payout month and year.';
                }
                field("Voucher No."; Rec."Voucher No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the voucher number.';
                }
                field("Voucher Date"; Rec."Voucher Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the voucher date.';
                }
                field("Posted By"; Rec."Posted By")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the user who posted the voucher.';
                }
                field("Posted Date"; Rec."Posted Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the date when the voucher was posted.';
                }
                field("Error Description"; Rec."Error Description")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the error description if voucher posting fails.';
                }
                field(IsCreated; Rec.IsCreated)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the voucher has been successfully created or posted.';
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action("Create Doctor Payout Entries")
            {
                ApplicationArea = All;
                Image = CreateLedgerBudget;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                ToolTip = 'Executes the Create Doctor Payout Entries action.';
                trigger OnAction();
                var
                    HISIntegration: Codeunit "E3 HIS Integration Mgmt.";
                begin
                    //HISIntegration.InitGenJnlLineDoctorPayoutEntries();

                end;
            }
            action("Post Doctor Payout Entries")
            {
                ApplicationArea = All;
                Image = PostBatch;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                ToolTip = 'Executes the Post Doctor Payout Entries action.';
                trigger OnAction();
                var
                    HISIntegration: Codeunit "E3 HIS Integration Mgmt.";
                begin

                    HISIntegration.PostGenJnlLineEntries();
                end;
            }
        }
    }

}
