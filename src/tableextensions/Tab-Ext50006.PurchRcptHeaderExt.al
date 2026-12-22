tableextension 50006 "E3 HIS Purch. Rcpt. Header" extends "Purch. Rcpt. Header"
{
    fields
    {
        field(50000; "E3 Capex Type"; Enum "E3 Capex Type")
        {
            Caption = 'Capex Type';
            DataClassification = CustomerContent;
        }
        field(50001; "E3 Work Order Type"; Enum "E3 Work Order Type")
        {
            Caption = 'Work Order Type';
            DataClassification = CustomerContent;
        }
        field(50002; "E3 Item Type"; Enum "E3 HIS Item Type")
        {
            Caption = 'Item Type';
            DataClassification = CustomerContent;
        }
        field(50004; "E3 Delivery Terms"; Text[150])
        {
            Caption = 'Delivery Terms';
            DataClassification = CustomerContent;
        }
        field(50005; "Store Name"; Text[50])
        {
            DataClassification = CustomerContent;
            Caption = 'Store Name';
        }
        field(50011; "Voucher Type"; Code[20])
        {
            Caption = 'Voucher Type';
            DataClassification = CustomerContent;
        }
        field(50012; "Voucher Type Name"; Text[80])
        {
            Caption = 'Voucher Type Name';
            DataClassification = CustomerContent;
        }
        field(50013; "Terms & Conditions"; Text[1000])
        {
            Caption = 'Terms & Conditions';
            DataClassification = CustomerContent;
        }
        field(50014; "Capex Order"; boolean)
        {
            Caption = 'Capex Order';
            DataClassification = CustomerContent;
        }
        field(70000; "Vendor Invoice No."; Text[35])
        {
            Caption = 'Vendor Invoice No';
            DataClassification = ToBeClassified;
        }
        field(70001; "Capitalization Lines Created"; Boolean)
        {
            Caption = 'Capitalization Lines Created';
            DataClassification = CustomerContent;
            Editable = false;
        }
    }
}
