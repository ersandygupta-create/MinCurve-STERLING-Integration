tableextension 50005 "E3 HIS Purchase Header" extends "Purchase Header"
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
        field(50006; "Advance PO"; Code[20])
        {
            DataClassification = CustomerContent;
            Caption = 'Advance PO';

            TableRelation = "Vendor Adv. Pay. Ag. PO" where("Vendor Code" = field("Buy-from Vendor No."));
            trigger OnLookup()
            var
                AdvancedPO: Record "Vendor Adv. Pay. Ag. PO";
                VoucherType: Record "E3 Voucher Type Master";
                NoSeries: Codeunit "No. Series";
            begin
                // Check if Advance PO already exists for this Purchase Order
                AdvancedPO.Reset();
                AdvancedPO.SetRange("Purchase Order No.", Rec."No.");
                AdvancedPO.SetRange("Entry Type", AdvancedPO."Entry Type"::"Purchase Order");

                if not AdvancedPO.FindFirst() then begin
                    // Create new record only if it does not exist
                    AdvancedPO.Init();
                    AdvancedPO."Entry Type" := AdvancedPO."Entry Type"::"Purchase Order";
                    AdvancedPO."Purchase Order No." := Rec."No.";
                    AdvancedPO."Vendor Code" := Rec."Buy-from Vendor No.";
                    AdvancedPO."Vendor Name" := Rec."Buy-from Vendor Name";
                    AdvancedPO."PO Date" := Rec."Order Date";
                    VoucherType.Reset();
                    VoucherType.SetRange(Code, Rec."Voucher Type");
                    if VoucherType.FindFirst() then
                        if AdvancedPO."Document No" = '' then
                            AdvancedPO."Document No" := NoSeries.GetNextNo(VoucherType."Advance Document Nos.", WorkDate(), true);
                    AdvancedPO.Insert(true);
                end;

                // Update Purchase Order Advance PO field
                if AdvancedPO."Purchase Order No." <> '' then begin
                    Rec.Validate("Advance PO", AdvancedPO."Purchase Order No.");
                    Rec.Modify(true);
                end;

                // Open existing/new record
                Page.Run(Page::"Vendor Advance Pay. Against PO", AdvancedPO);
            end;

        }

        field(50007; "Purchase Narration"; Text[160])
        {
            Caption = 'Purchase Narration';
            DataClassification = CustomerContent;
        }
        field(50008; "HIS GRN Amount"; Decimal)
        {
            Caption = 'HIS GRN Amount';
            Editable = false;
        }
        field(50009; "Integration PO"; Boolean)
        {
            Caption = 'Integration PO';
            Editable = false;
        }
        field(50010; "Amount Including GST"; Decimal)
        {
            Caption = 'Amount Including GST';
            DataClassification = CustomerContent;
        }
        field(50011; "Voucher Type"; Code[20])
        {
            Caption = 'Voucher Type';
            DataClassification = CustomerContent;
            TableRelation = "E3 Voucher Type Master".Code where("Entry Type" = const(Order));
            trigger OnValidate()
            var
                VoucherType: Record "E3 Voucher Type Master";
                NoSeries: Codeunit "No. Series";
            begin
                if "Voucher Type" = '' then
                    exit;

                VoucherType.Get("Voucher Type");
                "Voucher Type Name" := VoucherType.Description;
                "Capex Order" := VoucherType."Capex Order";
                Validate("Responsibility Center", VoucherType."Responsibility Center");

                case "Document Type" of
                    "Document Type"::Order:
                        begin
                            VoucherType.TestField("Order Nos.");
                            if "No." = '' then
                                "No." := NoSeries.GetNextNo(VoucherType."Order Nos.", WorkDate(), true);
                        end;

                    "Document Type"::Invoice:
                        begin
                            VoucherType.TestField("Purchase Invoice Nos.");

                            if "No." = '' then
                                "No." := NoSeries.GetNextNo(VoucherType."Purchase Invoice Nos.", WorkDate(), true);
                        end;

                    "Document Type"::"Return Order":
                        begin
                            VoucherType.TestField("Purchase Return Order Nos.");

                            if "No." = '' then
                                "No." := NoSeries.GetNextNo(VoucherType."Purchase Return Order Nos.", WorkDate(), true);
                        end;
                    "Document Type"::"Credit Memo":
                        begin
                            VoucherType.TestField("Purchase Credit Nos.");

                            if "No." = '' then
                                "No." := NoSeries.GetNextNo(VoucherType."Purchase Credit Nos.", WorkDate(), true);
                        end;
                end;

            end;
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
            trigger OnValidate()
            var
                PurchaseLine: Record "Purchase Line";
            begin
                if ("Document Type" <> "Document Type"::Order) or not "Capex Order" then
                    exit;

                PurchaseLine.SetRange("Document Type", "Document Type");
                PurchaseLine.SetRange("Document No.", "No.");
                PurchaseLine.SetFilter(Type, '<>%1', PurchaseLine.Type::Item);
                if PurchaseLine.FindFirst() then
                    PurchaseLine.TestField(Type, PurchaseLine.Type::Item);
            end;
        }
        field(50015; "Advance PO Count"; Integer)
        {
            Caption = 'Advance PO Count';
            FieldClass = FlowField;
            CalcFormula = count("Vendor Adv. Pay. Ag. PO" where("Purchase Order No." = field("No.")));
        }
        field(81101; "Submit to Finance"; Boolean)
        {
            Editable = false;
            Caption = 'Submit to Finance';
            DataClassification = CustomerContent;
        }
        field(81102; "Receive Finance"; Boolean)
        {
            Editable = false;
            Caption = 'Receive';
            DataClassification = CustomerContent;
        }
        field(81103; "Submit Doc No."; code[20])
        {
            Editable = false;
            Caption = 'Submit Doc. No.';
            DataClassification = CustomerContent;
        }
        field(81104; "Cancel Remark"; Text[1024])
        {
            Editable = false;
            Caption = 'Cancel Remark';
            DataClassification = CustomerContent;
        }


    }
    trigger OnInsert()
    begin
        if "Advance PO" = '' then
            "Advance PO" := "No.";
    end;

    procedure CalculateGSTAmount()
    var
        PurchLine: Record "Purchase Line";
        TaxTransactionValue: Record "Tax Transaction Value";
        GSTSetup: Record "GST Setup";
        GSTAmount: Decimal;
        TotalAmt: Decimal;
        HasGSTSetup: Boolean;
    begin
        HasGSTSetup := GSTSetup.Get();

        PurchLine.SetRange("Document Type", Rec."Document Type");
        PurchLine.SetRange("Document No.", Rec."No.");
        if PurchLine.FindSet() then
            repeat
                // Amount includes both line and invoice discounts.
                TotalAmt += PurchLine.Amount;

                if HasGSTSetup and (GSTSetup."GST Tax Type" <> '') then begin
                    TaxTransactionValue.Reset();
                    TaxTransactionValue.SetRange("Tax Record ID", PurchLine.RecordId);
                    TaxTransactionValue.SetRange("Tax Type", GSTSetup."GST Tax Type");
                    TaxTransactionValue.SetRange("Value Type", TaxTransactionValue."Value Type"::COMPONENT);
                    // Match the GST components used by the purchase order report.
                    // Other components can contain the taxable base amount.
                    TaxTransactionValue.SetFilter("Value ID", '%1|%2|%3', 2, 3, 6);
                    TaxTransactionValue.SetFilter(Percent, '<>%1', 0);
                    if TaxTransactionValue.FindSet() then
                        repeat
                            GSTAmount += TaxTransactionValue.Amount;
                        until TaxTransactionValue.Next() = 0;
                end;
            until PurchLine.Next() = 0;

        if "Amount Including GST" <> TotalAmt + GSTAmount then begin
            "Amount Including GST" := TotalAmt + GSTAmount;
            Modify(false);
        end;
    end;

}