page 50096 "E3 Doctors API"
{
    APIGroup = 'apiHIS';
    APIPublisher = 'mindcurve';
    APIVersion = 'v2.0';
    ApplicationArea = All;
    Caption = 'e3DoctorsAPI';
    DelayedInsert = true;
    EntityName = 'doctor';
    EntitySetName = 'doctorPayouts';
    PageType = API;
    SourceTable = "E3 HIS Doctor Payout";
    ODataKeyFields = SystemId;
    Extensible = false;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field(systemId; Rec.SystemId)
                {
                    Caption = 'SystemId';
                    Editable = false;
                }
                field(entryNo; Rec."Entry No.")
                {
                    Caption = 'Entry No.';
                }
                field(doctorsCode; Rec."Doctors Code")
                {
                    Caption = 'Doctors Code';
                }
                field(doctorName; Rec."Doctor Name")
                {
                    Caption = 'Doctor Name';
                }
                field(payoutCategory; Rec."Payout Category")
                {
                    Caption = 'Payout Category';
                }
                field(documentDate; Rec."Document Date")
                {
                    Caption = 'Document Date';
                }
                field(referenceNo; Rec."Reference No")
                {
                    Caption = 'Reference No.';
                    trigger OnValidate()
                    begin
                        DuplicateCheck();
                    end;
                }
                field(Reference; Rec."Reference Date")
                {
                    Caption = 'Reference Date';
                }
                field(tdsBaseAmount; Rec."TDS Base Amount")
                {
                    Caption = 'TDS Base Amount';
                }
                field(tdsSection; Rec."TDS Section")
                {
                    Caption = 'TDS Section';
                }
                field(tdsAmount; Rec."TDS Amount")
                {
                    Caption = 'TDS Amount';
                }
                field(netAmount; Rec."Net Amount")
                {
                    Caption = 'Net Amount';
                }

                // Global Dimension 1
                field(globalDimension1Code; Rec."Global Dimension 1 Code")
                {
                    Caption = 'Global Dimension 1 Code';
                }
                field(globalDimension1Name; Rec."Global Dimension 1 Name")
                {
                    Caption = 'Global Dimension 1 Name';
                }

                // Shortcut Dimension 3
                field(shortcutDimension3Code; Rec."Shortcut Dimension 3 Code")
                {
                    Caption = 'Shortcut Dimension 3 Code';
                }
                field(shortcutDimension3Name; Rec."Shortcut Dimension 3 Name")
                {
                    Caption = 'Shortcut Dimension 3 Name';
                }

                // Global Dimension 2
                field(globalDimension2Code; Rec."Global Dimension 2 Code")
                {
                    Caption = 'Global Dimension 2 Code';
                }
                field(globalDimension2Name; Rec."Global Dimension 2 Name")
                {
                    Caption = 'Global Dimension 2 Name';
                }

                field(lineNarration; Rec."Line Narration")
                {
                    Caption = 'Line Narration';
                }
                field(monthYear; Rec."Month Year")
                {
                    Caption = 'Month Year';
                }

            }
        }
    }


    local procedure DuplicateCheck()
    var
        DoctorPayout: Record "E3 HIS Doctor Payout";
    begin
        //DoctorPayout.SetFilter("Entry No.", '<>%1', Rec."Entry No.");
        DoctorPayout.SetRange("Reference No", Rec."Reference No");
        if not DoctorPayout.IsEmpty then
            error('Duplicate Entry');
    end;
}
