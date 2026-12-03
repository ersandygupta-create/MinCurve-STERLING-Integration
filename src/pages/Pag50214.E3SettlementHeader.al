page 50214 "E3 Settlement Card"
{
    PageType = Card;
    SourceTable = "E3 Settlement Header";
    Caption = 'Settlement Card';
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                    Editable = false;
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
                    visible = false;
                    ToolTip = 'Specifies the HIS validation key.';
                }

                field("Shortcut Dimension 1 Code"; Rec."Shortcut Dimension 1 Code")
                {
                    ApplicationArea = All;
                    Caption = 'Shortcut Dimension 1 Code';
                    ToolTip = 'Specifies the shortcut dimension 1 code.';
                }
                field("No. of Lines"; Rec."No. of Lines")
                {
                    ApplicationArea = All;
                    Editable = true;
                    ToolTip = 'Specifies the number of settlement lines.';
                }
            }

            part(SettlementLines; "E3 Settlement Subpage")
            {
                ApplicationArea = All;
                Caption = 'Lines';
                SubPageLink = "Document No." = field("Document No.");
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

            action(PostSettlement)
            {
                ApplicationArea = All;
                Caption = 'Post Settlement';
                Image = Post;
                Enabled = not Rec.IsCreated;
                ToolTip = 'Creates and posts the general journal for this settlement.';

                trigger OnAction()
                var
                    SettlementPosting: Codeunit "E3 Settlement Posting";
                begin
                    CurrPage.SaveRecord();
                    SettlementPosting.PostSettlement(Rec);
                    CurrPage.Update(false);
                end;
            }
        }

        area(Promoted)
        {
            actionref(CreateSettlementJournal_Promoted; CreateSettlementJournal)
            {
            }
            actionref(PostSettlement_Promoted; PostSettlement)
            {
            }

        }
    }
}