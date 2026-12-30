tableextension 50027 "E3 Uset Setup Ext" extends "User Setup"
{
    fields
    {
        field(50000; "E3 Document Delete Approver"; Boolean)
        {
            Caption = 'Document Delete Approver';
            DataClassification = CustomerContent;
        }
        field(50001; "E3 Document Delete Processor"; Boolean)
        {
            Caption = 'Document Delete Processor';
            DataClassification = CustomerContent;
        }
        field(50002; "GL View"; Boolean)
        {
            Caption = 'GL View';
            DataClassification = CustomerContent;
        }
        field(50003; "Payroll"; Boolean)
        {
            Caption = 'Payroll';
            DataClassification = CustomerContent;
        }
        field(50004; "Item Approval1"; Boolean)
        {
            Caption = 'Item Approval1';
            DataClassification = CustomerContent;
        }
        field(50005; "Item Approval2"; Boolean)
        {
            Caption = 'Item Approval2';
            DataClassification = CustomerContent;
        }
        field(50006; "PO Line Modify"; Boolean)
        {
            Caption = 'PO Line Modify';
            DataClassification = CustomerContent;
        }
        field(50007; "Direct PO"; Boolean)
        {
            Caption = 'Direct PO';
            DataClassification = CustomerContent;
        }
        field(50008; "Vendor Ledger View"; Boolean)
        {
            Caption = 'Vendor Ledger View';
            DataClassification = CustomerContent;
        }
        field(50009; "Short Close Indent"; Boolean)
        {
            Caption = 'Short Close Indent';
            DataClassification = CustomerContent;
        }
        field(50010; "Purchase VendorCode Name Edit"; Boolean)
        {
            Caption = 'Purchase VendorCode and Name Editable';
            DataClassification = CustomerContent;
        }
        field(50011; "GL Insert"; Boolean)
        {
            Caption = 'GL Insert';
            DataClassification = CustomerContent;
        }
        field(50012; "GL Modify"; Boolean)
        {
            Caption = 'GL Modify';
            DataClassification = CustomerContent;
        }
        field(50013; "GL Delete"; Boolean)
        {
            Caption = 'GL Delete';
            DataClassification = CustomerContent;
        }
        field(50014; "Vendor View"; Boolean)
        {
            Caption = 'Vendor View';
            ToolTip = 'Specifies whether the user is allowed to view vendor records.';
            DataClassification = CustomerContent;
        }
        field(50015; "Vendor Insert"; Boolean)
        {
            Caption = 'Vendor Insert';
            ToolTip = 'Specifies whether the user is allowed to create new vendor records.';
            DataClassification = CustomerContent;
        }
        field(50016; "Vendor Modify"; Boolean)
        {
            Caption = 'Vendor Modify';
            ToolTip = 'Specifies whether the user is allowed to modify existing vendor records.';
            DataClassification = CustomerContent;
        }
        field(50017; "Vendor Delete"; Boolean)
        {
            Caption = 'Vendor Delete';
            ToolTip = 'Specifies whether the user is allowed to delete vendor records.';
            DataClassification = CustomerContent;
        }
        field(50018; "Customer View"; Boolean)
        {
            Caption = 'Customer View';
            ToolTip = 'Specifies whether the user is allowed to view customer records.';
            DataClassification = CustomerContent;
        }
        field(50019; "Customer Insert"; Boolean)
        {
            Caption = 'Customer Insert';
            ToolTip = 'Specifies whether the user is allowed to create new customer records.';
            DataClassification = CustomerContent;
        }
        field(50020; "Customer Modify"; Boolean)
        {
            Caption = 'Customer Modify';
            ToolTip = 'Specifies whether the user is allowed to modify existing customer records.';
            DataClassification = CustomerContent;
        }
        field(50021; "Customer Delete"; Boolean)
        {
            Caption = 'Customer Delete';
            ToolTip = 'Specifies whether the user is allowed to delete customer records.';
            DataClassification = CustomerContent;
        }
        field(50022; "Item Insert"; Boolean)
        {
            Caption = 'Item Insert';
            ToolTip = 'Specifies whether the user is allowed to create new item records.';
            DataClassification = CustomerContent;
        }
        field(50023; "Item Modify"; Boolean)
        {
            Caption = 'Item Modify';
            ToolTip = 'Specifies whether the user is allowed to modify existing item records.';
            DataClassification = CustomerContent;
        }
        field(50024; "Item Delete"; Boolean)
        {
            Caption = 'Item Delete';
            ToolTip = 'Specifies whether the user is allowed to delete item records.';
            DataClassification = CustomerContent;
        }
        field(50025; "Bank Payment Voucher"; Boolean)
        {
            Caption = 'Bank Payment Voucher';
            DataClassification = CustomerContent;
        }
        field(50026; "Bank Receipt Voucher"; Boolean)
        {
            Caption = 'Bank Receipt Voucher';
            DataClassification = CustomerContent;
        }
        field(50027; "Cash Payment Voucher"; Boolean)
        {
            Caption = 'Cash Payment Voucher';
            DataClassification = CustomerContent;
        }
        field(50028; "Cash Receipt Voucher"; Boolean)
        {
            Caption = 'Cash Receipt Voucher';
            DataClassification = CustomerContent;
        }
        field(50029; "Journal Voucher"; Boolean)
        {
            Caption = 'Journal Voucher';
            DataClassification = CustomerContent;
        }
        field(50030; "Contra Voucher"; Boolean)
        {
            Caption = 'Contra Voucher';
            DataClassification = CustomerContent;
        }
        field(50031; "Purchase Order"; Boolean)
        {
            Caption = 'Purchase Order';
            DataClassification = CustomerContent;
        }
        field(50032; "Purchase Invoice"; Boolean)
        {
            Caption = 'Purchase Invoice';
            DataClassification = CustomerContent;
        }
        field(50033; "Sales Order"; Boolean)
        {
            Caption = 'Sales Order';
            DataClassification = CustomerContent;
        }
        field(50034; "Sales Invoice"; Boolean)
        {
            Caption = 'Sales Invoice';
            DataClassification = CustomerContent;
        }
        field(50035; "Customer Ledger View"; Boolean)
        {
            Caption = 'Customer Ledger View';
            DataClassification = CustomerContent;
        }
        field(50036; "Item Ledger View"; Boolean)
        {
            Caption = 'Item Ledger View';
            DataClassification = CustomerContent;
        }
        field(50037; "Bank Ledger View"; Boolean)
        {
            Caption = 'Bank Account Ledger View';
            DataClassification = CustomerContent;
        }
        field(50038; "G/L Entry View"; Boolean)
        {
            Caption = 'G/L Entry View';
            DataClassification = CustomerContent;
        }
        field(50039; "No. Series Line Edit"; Boolean)
        {
            Caption = 'No. Series Line Edit';
            DataClassification = CustomerContent;
        }
        field(50040; "No. Series Edit"; Boolean)
        {
            Caption = 'No. Series Edit';
            DataClassification = CustomerContent;
        }
        field(50041; "Vendor Bank Modify"; Boolean)
        {
            Caption = 'Vendor Bank Modify';
            DataClassification = CustomerContent;
        }
        field(50042; "Vendor Bank Delete"; Boolean)
        {
            Caption = 'Vendor Bank Delete';
            DataClassification = CustomerContent;
        }
        field(50043; "Order Address Insert"; Boolean)
        {
            Caption = 'Order Address Insert';
            DataClassification = CustomerContent;
        }
        field(50044; "Order Address Modify"; Boolean)
        {
            Caption = 'Order Address Modify';
            DataClassification = CustomerContent;
        }
        field(50045; "Order Address Delete"; Boolean)
        {
            Caption = 'Order Address Delete';
            DataClassification = CustomerContent;
        }
        field(50046; "Vendor Bank Insert"; Boolean)
        {
            Caption = 'Vendor Bank Insert';
            DataClassification = CustomerContent;
        }
        field(50047; "Bank Account View"; Boolean)
        {
            Caption = 'Bank Account View';
            ToolTip = 'Specifies whether the user is allowed to view bank account records.';
            DataClassification = CustomerContent;
        }
        field(50048; "Bank Account Insert"; Boolean)
        {
            Caption = 'Bank Account Insert';
            ToolTip = 'Specifies whether the user is allowed to create new bank account records.';
            DataClassification = CustomerContent;
        }
        field(50049; "Bank Account Modify"; Boolean)
        {
            Caption = 'Bank Account Modify';
            ToolTip = 'Specifies whether the user is allowed to modify existing bank account records.';
            DataClassification = CustomerContent;
        }
        field(50050; "Bank Account Delete"; Boolean)
        {
            Caption = 'Bank Account Delete';
            ToolTip = 'Specifies whether the user is allowed to delete bank account records.';
            DataClassification = CustomerContent;
        }
        field(50051; "Advance Control Access"; Boolean)
        {
            Caption = 'Advance Control Access';
            DataClassification = CustomerContent;
        }
    }
}
