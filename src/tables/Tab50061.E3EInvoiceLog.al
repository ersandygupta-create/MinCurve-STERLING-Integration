table 50061 "E3 e-Invoice Log"
{
    Caption = 'Mindcurve e-Invoice Log';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Document Type"; Option)
        {
            Caption = 'Document Type';
            OptionMembers = Invoice,"Credit Memo","Transfer Shipment";
        }
        field(2; "Document No."; Code[20])
        {
            Caption = 'Document No.';
        }
        field(3; "GSTIN"; Code[20])
        {
            Caption = 'GSTIN';
        }
        field(4; "Sync Date Time"; DateTime)
        {
            Caption = 'Sync Date Time';
        }
        field(5; "Request Json"; Blob)
        {
            Caption = 'Request Json';
        }
        field(6; "Response Json"; Blob)
        {
            Caption = 'Response Json';
        }
        field(7; "Process/Error Message"; Text[250])
        {
            Caption = 'Process/Error Message';
        }
        field(8; "IRN Status"; Option)
        {
            DataClassification = ToBeClassified;
            OptionCaption = 'Pending,Generated,Cancelled';
            OptionMembers = Pending,Generated,Cancelled;
        }

        field(9; IRN; Text[64])
        {
            Caption = 'IRN';
            DataClassification = CustomerContent;
        }
        field(10; "Acknowledgment Number"; Text[30])
        {
            DataClassification = CustomerContent;
        }
        field(11; "Acknowledgment Date"; Text[30])
        {
            DataClassification = CustomerContent;
        }
        field(12; "Signed QR Code"; Blob)
        {
            DataClassification = CustomerContent;
        }
        field(13; "Signed Invoice"; Blob)
        {

        }
        field(14; "QR Code Image"; Blob)
        {
            Caption = 'QR Code Image';
            SubType = Bitmap;
        }

    }
    keys
    {
        key(PK; "Document Type", "Document No.", "Sync Date Time")
        {
            Clustered = true;
        }
    }
}

