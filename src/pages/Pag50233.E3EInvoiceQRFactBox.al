page 50233 "E3 E-Invoice QR FactBox"
{
    Caption = 'e-Invoice QR Code';
    PageType = CardPart;
    SourceTable = "E3 e-Invoice Log";
    SourceTableView = sorting("Document Type", "Document No.", "Sync Date Time") order(descending) where("IRN Status" = const(Generated));
    Editable = false;

    layout
    {
        area(Content)
        {
            field(QRCodeImage; Rec."QR Code Image")
            {
                ApplicationArea = All;
                Caption = 'QR Code';
                ShowCaption = false;
                ToolTip = 'Shows the QR image generated from the signed e-invoice QR code.';
            }
            field(IRN; Rec.IRN)
            {
                ApplicationArea = All;
                ToolTip = 'Shows the invoice reference number returned by the provider.';
            }
            field("Acknowledgment Number"; Rec."Acknowledgment Number")
            {
                ApplicationArea = All;
                ToolTip = 'Shows the acknowledgment number returned by the provider.';
            }
            field("Acknowledgment Date"; Rec."Acknowledgment Date")
            {
                ApplicationArea = All;
                ToolTip = 'Shows the acknowledgment date returned by the provider.';
            }
        }
    }
}
