page 50058 "E3 Settlement Line API"
{
    PageType = API;
    Caption = 'E3 Settlement Line API';
    APIPublisher = 'mindcurve';
    APIGroup = 'apiHIS';
    APIVersion = 'v2.0';
    EntityName = 'settlementLine';
    EntitySetName = 'settlementLines';
    SourceTable = "E3 Settlement Line";
    ODataKeyFields = "Entry No.";
    DelayedInsert = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(documentNo; Rec."Document No.")
                {
                }
                field(lineNo; Rec."Line No.")
                {
                }
                field(billNo; Rec."Bill No.")
                {
                }
                field(customerCode; Rec."Customer Code")
                {
                }
                field(customerName; Rec."Customer Name")
                {
                }
                field(billDate; Rec."Bill Date")
                {
                }
                field(patientName; Rec."Patient Name")
                {
                }
                field(uhidNo; Rec."UHID No.")
                {
                }
                field(billAmount; Rec."Bill Amount")
                {
                }
                field(paymentReceived; Rec."Payment Received")
                {
                }
                field(disallowedAmount; Rec."Disallowed Amount")
                {
                }
                field(writeOffAmount; Rec."Write off Amount")
                {
                }
                field(tds; Rec.TDS)
                {
                }
                field(chequeNo; Rec."Cheque No.")
                {
                    Caption = 'Cheque No.';
                }
                field(chequeDate; Rec."Cheque Date")
                {
                    Caption = 'Cheque Date';
                }
                field(encounterNo; Rec."Encounter No.")
                {
                    Caption = 'Encounter No.';
                }
                field(shortcutDimension1Code; Rec."Shortcut Dimension 1 Code")
                {
                    Caption = 'Shortcut Dimension 1 Code';
                    ApplicationArea = All;
                }
                field(discountAmount; Rec."Discount Amount")
                {
                    Caption = 'Discount Amount';
                }
                field(paymentMode; Rec."Payment Mode")
                {
                    Caption = 'Payment Mode';
                }
                field(handlingCharges; Rec."Handling Charges")
                {
                    Caption = 'Handling Charges';
                }
                field(receiptNo; Rec."Receipt No.")
                {
                    Caption = 'Receipt No.';
                }
            }
        }
    }
}