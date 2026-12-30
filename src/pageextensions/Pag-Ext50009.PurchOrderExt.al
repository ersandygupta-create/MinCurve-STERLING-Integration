pageextension 50009 "E3 HIS Purchase Order" extends "Purchase Order"
{
    layout

    {
        modify("Buy-from Vendor No.")
        {
            Editable = CanEditPurchaseVendor or (Rec."Buy-from Vendor No." = '');
        }
        modify("Buy-from Vendor Name")
        {
            Editable = CanEditPurchaseVendor or (Rec."Buy-from Vendor Name" = '');
        }
        modify("No.")
        {
            Editable = CanEditPurchaseVendor or (Rec."No." = '');
        }

        addlast(General)
        {

            field("E3 Item Type"; Rec."E3 Item Type")
            {
                ApplicationArea = All;
                Style = StrongAccent;
                StyleExpr = true;
                Visible = false;
                ToolTip = 'Specifies the value of the Item Type field.';
            }
            field("E3 Delivery Terms"; Rec."E3 Delivery Terms")
            {
                ApplicationArea = All;
                Style = StrongAccent;
                StyleExpr = true;
                Visible = false;
                ToolTip = 'Specifies the value of the Delivery Terms field.';
            }
            field("Store Name"; Rec."Store Name")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Store Name field';
            }
            field("Advance PO"; Rec."Advance PO")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Advance PO field';
            }
            field("Advance PO Count"; Rec."Advance PO Count")
            {
                ApplicationArea = All;
                ToolTip = 'Count of Advance Document created against this PO.';
            }

        }
        addafter("Shipping and Payment")
        {
            group(SterlingAttributes)
            {
                field("Terms & Conditions"; Rec."Terms & Conditions")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Terms & Conditions field.';
                }
            }
        }
        addbefore("No.")
        {
            field("Voucher Type"; Rec."Voucher Type")
            {
                ApplicationArea = All;
                Caption = 'Voucher Type';
                Editable = Rec."Voucher Type" = '';
                ToolTip = 'Voucher Type';

                trigger OnValidate()
                begin
                    CurrPage.Update(false);
                end;
            }
        }

    }


    actions
    {
        addafter(Print)
        {
            action("Work Order Print")
            {
                ApplicationArea = All;
                Caption = 'PO & Work Order Print';
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Image = Report;
                trigger OnAction()
                var
                    PurchaseOrderReportId: Integer;
                    WorkOrderReportId: Integer;
                begin
                    recPurchHdr.Reset();
                    recPurchHdr.SetRange("No.", Rec."No.");

                    if Rec."E3 Capex Type" = Rec."E3 Capex Type"::CAPEX then begin
                        REPORT.RUNMODAL(Report::"Purchase Order Print", TRUE, TRUE, recPurchHdr);
                    end else if Rec."E3 Capex Type" = Rec."E3 Capex Type"::OPEX then begin
                        REPORT.RUNMODAL(Report::"Work Order Print", TRUE, TRUE, recPurchHdr);
                    end else
                        Error('Procurement Type is not configured for printing.');
                end;

            }
        }
    }
    trigger OnOpenPage()
    var
        UserSetup: Record "User Setup";
    begin
        UserSetup.Get(UserId());
        if not UserSetup."Purchase Order" then
            Error('You do not have permission to open Purchase Order.');
        CanEditPurchaseVendor := UserSetup."Purchase VendorCode Name Edit";

    end;

    var
        recPurchHdr: Record "Purchase Header";
        CanEditPurchaseVendor: Boolean;

}
