page 50213 "E3 Settlement List"
{
    PageType = List;
    SourceTable = "E3 Settlement Header";
    Caption = 'Settlement List';
    ApplicationArea = All;
    UsageCategory = Lists;
    CardPageId = "E3 Settlement Card";
    Editable = false;
    SourceTableView = where(IsCreated = const(false));

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the entry number.';
                }
                field("Document No."; Rec."Document No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the settlement document number.';
                }
                field("HIS Document Type"; Rec."HIS Document Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the HIS document type.';
                }
                field("Document Date"; Rec."Document Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the document date.';
                }
                field("Received Amount"; Rec."Received Amount")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the received amount.';
                }
                field("Account Type"; Rec."Account Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the account type.';
                }
                field("Account No."; Rec."Account No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the account.';
                }
                field("Bal. Account Type"; Rec."Bal. Account Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the balance account type.';
                }
                field("Bal. Account No"; Rec."Bal. Account No")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the balance account.';
                }
                field("Instrument No."; Rec."Instrument No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the instrument number.';
                }
                field("Instrument Date"; Rec."Instrument Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the instrument date.';
                }
                field("HIS Validation Key"; Rec."HIS Validation Key")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the HIS validation key.';
                }
                field("No. of Lines"; Rec."No. of Lines")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the number of settlement lines.';
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(CreateSettlementJournal)
            {
                ApplicationArea = All;
                Caption = 'Create Settlement Journal';
                Image = Create;
                Enabled = not Rec.IsCreated;
                ToolTip = 'Creates the general journal lines for this settlement.';

                trigger OnAction()
                var
                    SettlementPosting: Codeunit "E3 Settlement Posting";
                begin
                    CurrPage.SaveRecord();
                    SettlementPosting.CreateSettlementJournal(Rec);
                    CurrPage.Update(false);
                end;
            }

        }
    }
}