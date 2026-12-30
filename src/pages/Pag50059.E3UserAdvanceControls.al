page 50059 "E3 Advanced User Control Setup"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "User Setup";
    Caption = 'Advanced Permission Control';

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'Advanced Permission Control';
                field("GL View"; Rec."GL View")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the user is allowed to view G/L Accounts.';
                }
                field("GL Insert"; Rec."GL Insert")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the user is allowed to create new G/L Accounts.';
                }
                field("GL Modify"; Rec."GL Modify")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the user is allowed to modify existing G/L Accounts.';
                }
                field("GL Delete"; Rec."GL Delete")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the user is allowed to delete G/L Accounts.';
                }
                field("Vendor View"; Rec."Vendor View")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the user is allowed to view vendor records.';
                }
                field("Vendor Insert"; Rec."Vendor Insert")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the user is allowed to create new vendor records.';
                }
                field("Vendor Modify"; Rec."Vendor Modify")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the user is allowed to modify existing vendor records.';
                }
                field("Vendor Delete"; Rec."Vendor Delete")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the user is allowed to delete vendor records.';
                }
                field("Vendor Bank Insert"; Rec."Vendor Bank Insert")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the user can insert Vendor Bank records.';
                }
                field("Vendor Bank Modify"; Rec."Vendor Bank Modify")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the user can modify Vendor Bank records.';
                }
                field("Vendor Bank Delete"; Rec."Vendor Bank Delete")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the user can delete Vendor Bank records.';
                }
                field("Order Address Insert"; Rec."Order Address Insert")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the user can insert Order Address records.';
                }
                field("Order Address Modify"; Rec."Order Address Modify")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the user can modify Order Address records.';
                }
                field("Order Address Delete"; Rec."Order Address Delete")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the user can delete Order Address records.';
                }
                field("Customer View"; Rec."Customer View")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the user is allowed to view customer records.';
                }
                field("Customer Insert"; Rec."Customer Insert")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the user is allowed to create new customer records.';
                }
                field("Customer Modify"; Rec."Customer Modify")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the user is allowed to modify existing customer records.';
                }
                field("Customer Delete"; Rec."Customer Delete")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the user is allowed to delete customer records.';
                }
                field("Bank Account View"; Rec."Bank Account View")
                {
                    ApplicationArea = All;
                    Caption = 'Bank Account View';
                    ToolTip = 'Specifies whether the user is allowed to view bank account records.';
                }
                field("Bank Account Insert"; Rec."Bank Account Insert")
                {
                    ApplicationArea = All;
                    Caption = 'Bank Account Insert';
                    ToolTip = 'Specifies whether the user is allowed to create new bank account records.';
                }
                field("Bank Account Modify"; Rec."Bank Account Modify")
                {
                    ApplicationArea = All;
                    Caption = 'Bank Account Modify';
                    ToolTip = 'Specifies whether the user is allowed to modify existing bank account records.';
                }
                field("Bank Account Delete"; Rec."Bank Account Delete")
                {
                    ApplicationArea = All;
                    Caption = 'Bank Account Delete';
                    ToolTip = 'Specifies whether the user is allowed to delete bank account records.';
                }
                field("Item Insert"; Rec."Item Insert")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the user is allowed to create new item records.';
                }
                field("Item Modify"; Rec."Item Modify")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the user is allowed to modify existing item records.';
                }
                field("Item Delete"; Rec."Item Delete")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the user is allowed to delete item records.';
                }
            }
            group(LedgerView)
            {
                Caption = 'Ledger View';
                field("Vendor Ledger View"; Rec."Vendor Ledger View")
                {
                    ApplicationArea = All;
                    Visible = true;
                    ToolTip = 'Specifies the value of the Vendor Ledger View field.';
                }
                field("Customer Ledger View"; Rec."Customer Ledger View")
                {
                    ApplicationArea = All;
                    Caption = 'Customer Ledger View';
                    ToolTip = 'Specifies whether the user can view Customer Ledger Entries.';
                }
                field("Item Ledger View"; Rec."Item Ledger View")
                {
                    ApplicationArea = All;
                    Caption = 'Item Ledger View';
                    ToolTip = 'Specifies whether the user can view Item Ledger Entries.';
                }
                field("Bank Ledger View"; Rec."Bank Ledger View")
                {
                    ApplicationArea = All;
                    Caption = 'Bank Account Ledger View';
                    ToolTip = 'Specifies whether the user can view Bank Account Ledger Entries.';
                }
                field("G/L Entry View"; Rec."G/L Entry View")
                {
                    ApplicationArea = All;
                    Caption = 'G/L Entry View';
                    ToolTip = 'Specifies whether the user can view G/L Entries.';
                }
            }
            group(TransactionControls)
            {
                Caption = 'Transaction Controls';
                field("Bank Payment Voucher"; Rec."Bank Payment Voucher")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the user is allowed to open the Bank Payment Voucher page.';
                }

                field("Bank Receipt Voucher"; Rec."Bank Receipt Voucher")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the user is allowed to open the Bank Receipt Voucher page.';
                }
                field("Cash Payment Voucher"; Rec."Cash Payment Voucher")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the user is allowed to open the Cash Payment Voucher page.';
                }
                field("Cash Receipt Voucher"; Rec."Cash Receipt Voucher")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the user is allowed to open the Cash Receipt Voucher page.';
                }
                field("Journal Voucher"; Rec."Journal Voucher")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the user is allowed to open the Journal Voucher page.';
                }
                field("Contra Voucher"; Rec."Contra Voucher")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the user is allowed to open the Contra Voucher page.';
                }
            }
            group(PurchaseControls)
            {
                Caption = 'Purchase Controls';
                group(PurchaseOrder)
                {
                    Caption = 'Purchase Order';

                    field("Purchase Order"; Rec."Purchase Order")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies whether the user is allowed to open the Purchase Order page.';
                    }
                    field("Purchase VendorCode Name Edit"; Rec."Purchase VendorCode Name Edit")
                    {
                        ApplicationArea = All;
                        ToolTip = 'You do not have permission to edit Purchase Vendor Code';
                    }
                }
                group(PurchaseInvoice)
                {
                    Caption = 'Purchase Invoice';

                    field("Purchase Invoice"; Rec."Purchase Invoice")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies whether the user is allowed to open the Purchase Invoice page.';
                    }
                }
            }
            group(SalesControls)
            {
                Caption = 'Sales Controls';

                group(SalesPermissions1)
                {
                    Caption = 'Sales Order';

                    field("Sales Order"; Rec."Sales Order")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies whether the user is allowed to access Sales Order.';
                    }
                }
                group(SalesPermissions2)
                {
                    Caption = 'Sales Invoice';
                    field("Sales Invoice"; Rec."Sales Invoice")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies whether the user is allowed to access Sales Invoice.';
                    }
                }
                group(Series)
                {
                    Caption = 'Series & Agreement';
                    field("No. Series Line Delete"; Rec."No. Series Line Edit")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies whether the No. Series Line Edit option is enabled.';
                    }
                    field("No. Series Delete"; Rec."No. Series Edit")
                    {
                        ApplicationArea = All;
                        ToolTip = 'Specifies whether the No. Series Edit option is enabled.';
                    }
                }
            }
        }
    }
    trigger OnOpenPage()
    var
        UserSetup: Record "User Setup";
    begin
        if not UserSetup.Get(UserId()) then
            Error('User Setup is not configured for user %1.', UserId());

        if not UserSetup."Advance Control Access" then
            Error(
                'You do not have permission to access Advanced Controls. ' +
                'Please contact with Akhilesh/Abhishek.');
    end;
}
