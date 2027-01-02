pageextension 50062 "E3 HIS Fixed Assets Card" extends "Fixed Asset Card"
{
    layout

    {
        addafter("Serial No.")
        {
            field("Model No."; Rec."Model No.")
            {
                ApplicationArea = All;
                Caption = 'Model No.';
                Style = StrongAccent;
                StyleExpr = true;
                ToolTip = 'Specifies the value of the Model No. field.';
            }
        }
        addlast(Content)
        {
            group("FA Attributes")
            {
                Caption = 'JIMS Attributes';
                field("Global Dimension 1 Code"; Rec."Global Dimension 1 Code")
                {
                    ApplicationArea = All;
                    ShowMandatory = true;
                    ToolTip = 'Specifies a value BU Code field.';
                }


                field("Global Dimension 2 Code"; Rec."Global Dimension 2 Code")
                {
                    ApplicationArea = All;
                    Caption = 'User Department';
                    ToolTip = 'Specifies a value dept code field.';

                    // trigger OnValidate()
                    // begin
                    //     Rec.UpdateAssetsCardName();
                    //     CurrPage.Update(false);
                    // end;
                }

            }
            part("Fixed Asset Transfer List"; "E3 Fixed Asset Transfer List")
            {
                ApplicationArea = All;
                Caption = 'Fixed Asset Transfer';
                SubPageLink = "Fixed Assets No" = field("No.");

            }
        }
        addlast(factboxes)
        {
            part(QRFactBox; "FA QR Code")
            {
                ApplicationArea = All;
                Caption = 'QR Code';
                SubPageLink = "No." = FIELD("No.");
            }
        }
    }
    actions
    {
        addlast(Processing)
        {
            action(PrintFAQRCode)
            {
                ApplicationArea = All;
                Caption = 'Print FA QR Code';
                Image = Print;
                Promoted = true;
                PromotedCategory = Process;
                Visible = false;
                ToolTip = 'Opens the QR code print report for the current fixed asset.';

                trigger OnAction()
                var
                    FixedAsset: Record "Fixed Asset";
                    SaveAssetBeforePrintingErr: Label 'Save the fixed asset before printing its QR code.';
                begin
                    if (Rec."No." = '') or (not FixedAsset.Get(Rec."No.")) then
                        Error(SaveAssetBeforePrintingErr);

                    FixedAsset.SetRange("No.", Rec."No.");
                    Report.Run(Report::"Fixed Assets QR Code Print", false, false, FixedAsset);
                end;

            }
        }
    }
    trigger OnAfterGetCurrRecord()
    begin
        // if (Rec."No." = '') or (Rec."Assets Name" <> '') or Rec.IsTemporary() then
        //     exit;

        if not Rec.WritePermission() then
            exit;

        // Rec.UpdateAssetsCardName();
        // if Rec."Assets Name" <> '' then
        //     Rec.Modify(true);
    end;

    trigger OnAfterGetRecord()
    var
        SwissQRHelper: Codeunit "Swiss QR Code Helper";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        FileName: Text;
    begin
        if (Rec."No." <> '') then begin
            SwissQRHelper.GenerateQRCodeImage(Rec.GetQRCodeCaption(), TempBlob);
            if TempBlob.HasValue() then begin
                FileName := Rec.Description + '_QRCode.png';
                TempBlob.CreateInStream(InS);
                Clear(Rec."QR Code");
                Rec."QR Code".ImportStream(InS, FileName, 'image/png');

                Rec.Modify(false);
            end;
        end;
    end;



}
