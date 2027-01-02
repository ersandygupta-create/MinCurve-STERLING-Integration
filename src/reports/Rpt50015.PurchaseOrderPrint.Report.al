report 50015 "Purchase Order Print"
{
    ApplicationArea = All;
    Caption = 'Purchase Order Print';
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = RDLC;
    RDLCLayout = './src/reports/Rpt50015.PurchaseOrderPrint.rdl';
    PreviewMode = PrintLayout;

    dataset
    {
        dataitem(PurchaseHeader; "Purchase Header")
        {
            DataItemTableView = SORTING("Document Type", "No.");
            RequestFilterFields = "No.", "Buy-from Vendor No.";
            RequestFilterHeading = 'Purchase Order Print';

            column(CompanyName; compinfo.Name)
            {
            }
            column(CompanyName2;
            CompInfo."Name 2")
            {
            }
            column(CompanyAddress; CompAdd)
            {
            }
            column(ComPANNo; compinfo."P.A.N. No.")
            {
            }
            column(ComWebSite; compinfo."Home Page")
            {
            }
            column(Email; Email)
            {
            }
            column(PhoneNo; PhoneNo)
            {
            }
            column(GSTIN; GSTIN)
            {
            }
            column(txtcomment; txtcomment)
            {

            }
            column(txtcommentNote; txtcommentNote)
            {

            }
            column(txtVendorComment; txtVendorComment)
            {
            }
            column(PayTerms; PayTerms)
            {
            }
            column(DrugLigNo; DrugLigNo)
            {
            }
            column(LocationAdd; LocationAdd)
            {
            }
            column(LocationEmail; LocationEmail)
            {
            }
            column(LocationPhoneNo; LocationPhoneNo)
            {
            }
            column(LocationGSTIN; LocationGSTIN)
            {
            }
            column(LocationWebsite; LocationWebsite)
            {

            }
            column(Document_Type; "Document Type")
            {
            }
            column(PurchInvNo; "No.")
            {
            }
            column(PurchInvPostingDate; Format("Posting Date", 0, '<Day,2>/<Month,2>/<Year4>'))
            {
            }
            column(Order_Date; Format("Order Date", 0, '<Day,2>-<Month Text,3>-<Year4>'))
            {
            }
            column(Status; Status)
            {
            }
            column(SystemCreatedBy; userc."User Name")
            {
            }
            column(SystemModifiedBy; userm."User Name")
            {
            }
            column(ApprovedBy; userId)
            {
            }
            column(CreatedBy; PurchaseHeader.SystemCreatedByFullName)
            {
            }
            column(SelltoCustomerNo; "Sell-to Customer No.")
            {
            }
            column(SupplierAdd; PurchaseHeader."Buy-from Address" + ', ' + PurchaseHeader."Buy-from Address 2" + ', ' + PurchaseHeader."Buy-from City" + ', ' + PurchaseHeader."Buy-from Post Code")
            {
            }
            column(SupplierPhoneNo; SupplierPhoneNo)
            {
            }
            column(SupplierName; SupplierName)
            {
            }
            column(IGSTRsAmount_Var; IGSTRsAmount_Var)
            {
            }
            column(CGSTRsAmount_Var; CGSTRsAmount_Var)
            {
            }
            column(SGSTRsAmount_Var; SGSTRsAmount_Var)
            {
            }
            column(SupplierEmail; SupplierEmail)
            {
            }
            column(SupplierGSTIN; PurchaseHeader."Vendor GST Reg. No.")
            {
            }
            column(OrderaddGSTIN; PurchaseHeader."Order Address GST Reg. No.")
            {
            }
            column(DelTerms; PurchaseHeader."E3 Delivery Terms")
            {
            }
            column(TermsAndConditionHdr; PurchaseHeader."Terms & Conditions")
            {
            }
            column(SupplierPANNo; SupplierPANNo)
            {
            }
            column(LocationName; LocationName)
            {
            }
            column(LocName2; LocName2)
            {
            }
            column(LocName3; LocName3)
            {
            }
            column(AmtWords; AmtWords[1])
            {
            }
            column(TotalAmttoVendor; TotalAmttoVendor)
            {
            }
            column(RoundoffAmt; RoundoffAmt)
            { }
            column(txtPurchaseHeader; txtPurchaseHeader)
            {

            }
            column(TotalTDS; TotalTDS)
            {
            }
            column(TotalGSTAmount; TotalInclTaxAmount)
            {

            }
            column(Currency_Code; CdCurrencyCode)
            {

            }
            column(CompInfoPicture; CompInfo.Picture)
            {
            }
            column(DraftPicture; CompInfo.DraftImage)
            {
            }
            column(TermName; txtTermName)
            {
            }
            column(CommentNote; txtcommentNote)
            {
            }
            column(TermsAndCondition; txtTermsAndCondition)
            {
            }
            trigger OnAfterGetRecord()
            begin
                IF Status = Status::Open then begin
                    txtPurchaseHeader := 'Approval Pending'
                end else
                    if status = status::"Pending Approval" then begin
                        txtPurchaseHeader := 'Approval Pending '
                    end else
                        if status = status::Released then begin
                            txtPurchaseHeader := 'Approved'
                        end;
                if NOT (Status = status::Released) then begin
                    CompInfo.GET();
                    CompInfo.CalcFields(DraftImage);
                    CompInfo.CalcFields(Picture);
                end;



                SupplierName := '';
                SupplierAdd := '';
                SupplierEmail := '';
                SupplierPhoneNo := '';
                SupplierGSTIN := '';
                PurchaseHeader.TestField("Buy-from Vendor No.");
                Customer.Get(PurchaseHeader."Buy-from Vendor No.");
                SupplierName := Customer.Name + '' + Customer."Name 2";
                if not recState.Get(Customer."State Code") then
                    Clear(recState);
                if not CountryRegion.Get(Customer."Country/Region Code") then
                    Clear(CountryRegion);
                SupplierAdd := Customer.Address + ', ' + Customer."Address 2" + ', ' + Customer.City + ', ' + FORMAT(Customer."Post Code") + ', ' + FORMAT(recState.Description) + ', ' + CountryRegion.Name;
                SupplierEmail := Customer."E-Mail";
                SupplierPhoneNo := Customer."Phone No.";
                SupplierGSTIN := Customer."GST Registration No.";
                SupplierPANNo := Customer."P.A.N. No.";

                LocationAdd := '';
                LocationEmail := '';
                LocationPhoneNo := '';
                LocationGSTIN := '';
                LocationName := '';
                IF PurchaseHeader."Location Code" <> '' THEN BEGIN
                    Location.RESET;
                    Location.SETRANGE(Code, PurchaseHeader."Location Code");
                    IF Location.FINDFIRST THEN BEGIN
                        if not recState.Get(Location."State Code") then
                            Clear(recState);
                        if not CountryRegion.Get(Location."Country/Region Code") then
                            Clear(CountryRegion);
                        LocationName := Location.Name;
                        LocName2 := Location."Name 2";
                        LocationAdd := Location.Address + ', ' + Location."Address 2" + ', ' + Location.City + ', ' + FORMAT(Location."Post Code") + ', ' + FORMAT(recState.Description) + ', ' + CountryRegion.Name;
                        LocationEmail := Location."E-Mail";
                        LocationPhoneNo := Location."Phone No.";
                        LocationGSTIN := Location."GST Registration No.";
                        LocationWebsite := Location."Home Page";
                    END;
                end;


                decAmountoVendor := 0;
                recPurchaseLine.Reset();
                recPurchaseLine.SetRange("Document Type", "Document Type");
                recPurchaseLine.SetRange("Document No.", "No.");
                IF recPurchaseLine.FindFirst() then begin
                    repeat
                        decAmountoVendor += recPurchaseLine.Amount;
                    until recPurchaseLine.Next() = 0;
                end;

                // IF PurchaseHeader."Currency Code" <> '' then
                //     CdCurrencyCode := PurchaseHeader."Currency Code"
                // else
                //     CdCurrencyCode := 'INR';

                CalcStatistics.GetPurchaseStatisticsAmount(PurchaseHeader, TotalAmttoVendor);
                CalcStatistics.OnGetPurchaseHeaderGSTAmount(PurchaseHeader, TotalInclTaxAmount);
                CalcStatistics.OnGetPurchaseHeaderTDSAmount(PurchaseHeader, TotalTDS);

                if TotalInclTaxAmount = 0 then begin
                    GetGSTAmounts(PurchaseHeader);
                    TotalInclTaxAmount := CGST_Amt + SGST_Amt + IGST_Amt;
                    if TotalInclTaxAmount <> 0 then
                        TotalAmttoVendor += TotalInclTaxAmount;
                end;

                // sandeep for unregistered vendor 
                PurchaseLine.Reset();
                PurchaseLine.SetRange("Document Type", "Document Type");
                PurchaseLine.SetRange("Document No.", "No.");
                PurchaseLine.CalcSums("Line Amount");

                IF (Customer."State Code" = "Location State Code") and (TotalInclTaxAmount <> 0) then begin
                    CGSTRsAmount_Var := (TotalInclTaxAmount / 2);
                    SGSTRsAmount_Var := (TotalInclTaxAmount / 2);
                END ELSE
                    IGSTRsAmount_Var := TotalInclTaxAmount;



                if Customer."GST Registration No." = '' then begin
                    TotalAmttoVendor := round(PurchaseLine."Line Amount", 1);
                    RoundoffAmt := abs(PurchaseLine."Line Amount" - Round(TotalAmttoVendor, 1));

                end else
                    RoundoffAmt := abs(TotalAmttoVendor - Round(TotalAmttoVendor, 1));
                //TotalAmttoVendor + abs(TotalInclTaxAmount);

                TotalAmttoVendor := Round(TotalAmttoVendor, 1);

                PostedVoucher.InitTextVariable;
                PostedVoucher.FormatNoText(AmtWords, Round(TotalAmttoVendor, 1), PurchaseHeader."Currency Code");

                txtcomment := '';
                PurchCommentLine.Reset();
                PurchCommentLine.SetRange("Document Type", "Document Type");
                //PurchCommentLine.SetRange(Type, PurchCommentLine.Type::"Term & Condition");
                PurchCommentLine.SetRange("No.", "No.");
                IF PurchCommentLine.FindSet() then begin
                    repeat
                        txtcomment += PurchCommentLine.Comment;
                    until PurchCommentLine.Next() = 0;
                end;

                txtcommentNote := '';
                PurchCommentLine.Reset();
                PurchCommentLine.SetRange("Document Type", "Document Type");
                PurchCommentLine.SetRange("Document Line No.", PurchCommentLine."Document Line No.");
                PurchCommentLine.SetRange("No.", "No.");
                IF PurchCommentLine.FindSet() then begin
                    repeat
                        txtcommentNote += PurchCommentLine.Comment;
                    until PurchCommentLine.Next() = 0;

                end;
                txtDescription := '';
                ExtendedTextLine.Reset();
                ExtendedTextLine.SetRange("Table Name", ExtendedTextLine."Table Name"::Item);
                ExtendedTextLine.SetRange("No.", PurchaseLine."Vendor Item No.");
                IF ExtendedTextLine.FINDFIRST THEN BEGIN
                    repeat
                        txtDescription += ExtendedTextLine.Text;
                    UNTIL ExtendedTextLine.NEXT() = 0;

                    // END ELSE
                    //txtDescription := "Purchase Line".Description + '' + "Purchase Line"."Description 2";
                end;
                PayTerms := '';
                PaymentTerms.SetRange(Code, PurchaseHeader."Payment Terms Code");
                if PaymentTerms.FindFirst() then begin
                    repeat
                        PayTerms += PaymentTerms.Description;
                    until PaymentTerms.Next() = 0;
                end;

                txtVendorComment := '';
                VendorComment.Reset();
                VendorComment.SetRange("Table Name", VendorComment."Table Name"::Vendor);
                //VendorComment.SetRange(Type, VendorComment.Type::"Term & Condition");
                VendorComment.SetRange("No.", "Buy-from Vendor No.");
                IF VendorComment.FindFirst() then begin
                    repeat
                        txtVendorComment += VendorComment.Comment;
                    until VendorComment.Next() = 0;

                end;

                userId := '';
                PreparedBy := '';
                ApprovalEntry.RESET;
                ApprovalEntry.SETRANGE("Table ID", 38);
                ApprovalEntry.SETRANGE("Document No.", "No.");
                ApprovalEntry.SETRANGE(Status, ApprovalEntry.Status::Approved);
                IF ApprovalEntry.FindLast() THEN
                    if PurchaseHeader.Status <> PurchaseHeader.Status::Open then
                        userId := ApprovalEntry."Last Modified By User ID";
                PreparedBy := ApprovalEntry."Sender ID";

                Clear(TermsBuilder);
                txtTermsAndCondition := '';

                POOrderTerms.Reset();
                POOrderTerms.SetRange("Voucher Type", PurchaseHeader."Voucher Type");
                POOrderTerms.SetRange(Active, true);
                POOrderTerms.SetCurrentKey(Code);

                if POOrderTerms.FindSet() then
                    repeat
                        if DelChr(POOrderTerms."Terms and Condition", '=', ' ') <> '' then
                            TermsBuilder.AppendLine(POOrderTerms."Terms and Condition");
                    until POOrderTerms.Next() = 0;

                txtTermsAndCondition := TermsBuilder.ToText();



                txtTermName := '';
                txtCommentNote := '';

                PurchCommentLine.Reset();
                PurchCommentLine.SetRange("Document Type", "Document Type");
                PurchCommentLine.SetRange("No.", "No.");
                PurchCommentLine.SetRange("Document Line No.", 0);

                if PurchCommentLine.FindSet() then
                    repeat

                        if DelChr(PurchCommentLine.Comment, '=', ' ') <> '' then begin

                            if txtTermName = '' then begin
                                txtTermName := PurchCommentLine."Order Terms";
                                txtCommentNote := PurchCommentLine.Comment;
                            end else begin
                                txtTermName += '\n' + PurchCommentLine."Order Terms";
                                txtCommentNote += '\n' + PurchCommentLine.Comment;
                            end;

                        end;

                    until PurchCommentLine.Next() = 0;



            end;

        }
        dataitem(PurchaseLine; "Purchase Line")
        {
            DataItemLink = "Document Type" = FIELD("Document Type"), "Document No." = FIELD("No.");
            DataItemLinkReference = purchaseHeader;
            DataItemTableView = SORTING("Document Type", "Document No.", "Line No.");

            column(Description; Description + ', ' + PurchaseLine."Description 2")
            {
            }
            column(ExttxtDesc; txtDescription)
            {
            }
            column(Line_No_; PurchaseLine."Line No.")
            {
            }
            column(UOM; PurchaseLine."Unit of Measure Code")
            {
            }
            column(HSN_SAC_Code;
            "HSN/SAC Code")
            {
            }
            column(Quantity;
            Quantity)
            {
            }
            column(Direct_Unit_Cost;
            "Direct Unit Cost")
            {
            }
            column(freeQty; freeQty)
            {
            }
            column(Line_Amount; "Line Amount")
            {
            }
            column(Line_Discount__; "Line Discount %")
            {
            }
            column(GrossAmt; Quantity * "Direct Unit Cost")
            {

            }
            column(IGSTRatePercnt_Var;
            IGSTRatePercnt_Var)
            {
            }
            column(CGSTRatePercnt_Var;
            CGSTRatePercnt_Var)
            {
            }
            column(SGSTRatePercnt_Var;
            SGSTRatePercnt_Var)
            {
            }
            column(Line_Discount_Amount;
            "Line Discount Amount")
            {
            }
            column(Inv__Discount_Amount;
            "Inv. Discount Amount" + "Line Discount Amount")
            {
            }
            column(Amount; Amount)
            {
            }
            column(SNo; SNo)
            {
            }
            column(decGSTPer;
            decGSTPer)
            {
            }
            column(ItemCode;
            PurchaseLine."No.")
            {
            }
            column(LineGSTAmount;
            LineGSTAmount)
            {
            }
            column(Planned_Receipt_Date; Format("Planned Receipt Date", 0, '<Day,2>-<Month Text,3>-<Year4>'))
            {
            }
            trigger OnPreDataItem()
            begin
                SNo := 0;
            end;

            trigger OnAfterGetRecord()
            begin
                SNo += 1;
                decGSTPer := 0;
                LineGSTAmount := 0;
                TaxTransactionValue.Reset();
                TaxTransactionValue.SetFilter("Tax Record ID", '%1', PurchaseLine.RecordId);
                TaxTransactionValue.SetFilter("Value Type", '%1', TaxTransactionValue."Value Type"::Component);
                TaxTransactionValue.SetFilter("Tax Type", '%1', 'GST');
                TaxTransactionValue.SetRange("Visible on Interface", TRUE);
                if TaxTransactionValue.FindSet() then
                    repeat
                        IF TaxTransactionValue.Percent <> 0 then begin
                            decGSTPer += TaxTransactionValue.Percent;
                        end;
                    until TaxTransactionValue.Next() = 0;
                LineGSTAmount := PurchaseLine."Line Amount" * decGSTPer / 100;

                if userc.Get(SystemCreatedBy) then;
                if userm.Get(SystemModifiedBy) then;

            end;
        }
    }
    requestpage
    {
        layout
        {
            area(content)
            {
                group(GroupName)
                {
                }
            }
        }
        actions
        {
            area(processing)
            {
            }
        }
    }
    trigger OnPreReport()
    begin
        CompInfo.GET;
        CompInfo.CALCFIELDS(Picture);
        if not recState.Get(CompInfo."State Code") then
            Clear(recState);
        if not CountryRegion.Get(CompInfo."Country/Region Code") then
            Clear(CountryRegion);
        CompAdd := CompInfo.Address + ', ' + CompInfo."Address 2" + ', ' + CompInfo.City + ', ' + FORMAT(CompInfo."Post Code") + ', ' + FORMAT(recState.Description) + ', ' + CountryRegion.Name;
        Email := CompInfo."E-Mail";
        PhoneNo := CompInfo."Phone No.";
        GSTIN := CompInfo."GST Registration No.";
        DrugLigNo := CompInfo."Registration No.";
    end;

    var
        CompInfo: Record "Company Information";
        Customer: Record "Vendor";
        PurchLine: Record "Purchase Line";
        CompAdd: Text[500];
        recState: Record State;
        CountryRegion: Record "Country/Region";
        Email: Code[100];
        PhoneNo: Code[50];
        GSTIN: Code[15];
        DrugLigNo: Code[200];
        Location: Record Location;
        LocationName: Text[100];
        LocName2: Text[100];
        LocName3: Text[100];
        LocationEmail: Code[100];
        LocationPhoneNo: Code[50];
        LocationGSTIN: Code[15];
        LocationWebsite: Text[200];
        LocationAdd: Code[200];
        SupplierName: Text[300];
        SupplierAdd: Text[500];
        SupplierEmail: Text[100];
        SupplierPhoneNo: Text[30];
        SupplierGSTIN: Code[20];
        SupplierPANNo: Code[10];
        freeQty: Decimal;
        LineGSTAmount: Decimal;
        DetailedGSTLedgerEntry: Record "Detailed GST Ledger Entry";
        IGSTRatePercnt_Var: Decimal;
        IGSTRsAmount_Var: Decimal;
        SGSTRatePercnt_Var: Decimal;
        SGSTRsAmount_Var: Decimal;
        CGSTRatePercnt_Var: Decimal;
        CGSTRsAmount_Var: Decimal;
        recPurchaseLine: Record "Purchase Line";
        Sno: Integer;
        decAmountoVendor: Decimal;
        CheckReport: Report "Check";
        AmtWords: array[2] of Text[500];
        TotalInclTaxAmount: Decimal;
        decGSTPer: Decimal;
        TotalTDS: Decimal;
        TotalAmttoVendor: Decimal;
        RoundoffAmt: Decimal;
        rpt: Report 18008;
        CalcStatistics: Codeunit "Calculate Statistics";
        RecordIDList: List of [RecordID];
        TaxTransactionValue: Record "Tax Transaction Value";
        ComponentJObject: JsonObject;
        ScriptDatatypeMgmt: Codeunit "Script Data Type Mgmt.";
        CdCurrencyCode: Code[20];
        PostedVoucher: Report "Posted Voucher";
        PurchCommentLine: Record "Purch. Comment Line";
        VendorComment: Record "Comment Line";
        txtcommentNote: Text;
        txtcomment: Text;
        txtVendorComment: Text;
        txtPurchaseHeader: Text[150];
        userc: Record User;
        userm: Record User;
        userId: Text;
        PreparedBy: Text;
        ApprovalEntry: Record "Approval Entry";
        ExtendedTextLine: Record "Extended Text Line";
        txtDescription: Text;
        PaymentTerms: Record "Payment Terms";
        PayTerms: Text;
        IGSTLbl: Label 'IGST';
        SGSTLbl: Label 'SGST';
        CGSTLbl: Label 'CGST';
        CESSLbl: Label 'CESS';
        GSTLbl: Label 'GST';
        GSTCESSLbl: Label 'GST CESS';
        CGST_Amt: Decimal;
        IGST_Amt: Decimal;
        SGST_Amt: Decimal;
        DT: Text;
        DeliveryTerms: Text[100];
        FeturedReq: Text[100];
        RecCompanyName: Code[100];
        txtTermName: Text;
        POOrderTerms: Record "E3 PO Order Terms & Conditions";
        txtTermsAndCondition: Text;
        TermsBuilder: TextBuilder;



    local procedure GetGSTAmounts(PurchHeader: Record "Purchase Header")
    var
        TaxTransactionValue: Record "Tax Transaction Value";
        PurchaseLine: Record "Purchase Line";
        GSTSetup: Record "GST Setup";
        ComponentName: Code[30];
    begin
        GSTSetup.Get();
        Clear(IGST_Amt);
        Clear(SGST_Amt);
        Clear(CGST_Amt);

        PurchaseLine.Reset();
        PurchaseLine.SetRange("Document Type", PurchaseHeader."Document Type");
        PurchaseLine.SetRange("Document No.", PurchaseHeader."No.");
        if PurchaseLine.FindSet() then
            repeat
                if (PurchaseLine.Type <> PurchaseLine.Type::" ") then begin
                    ComponentName := GetComponentName(PurchaseLine, GSTSetup);

                    TaxTransactionValue.Reset();
                    TaxTransactionValue.SetRange("Tax Record ID", PurchaseLine.RecordId);
                    TaxTransactionValue.SetRange("Tax Type", GSTSetup."GST Tax Type");
                    TaxTransactionValue.SetRange("Value Type", TaxTransactionValue."Value Type"::COMPONENT);
                    TaxTransactionValue.SetFilter(Percent, '<>%1', 0);
                    if TaxTransactionValue.FindSet() then
                        repeat
                            case TaxTransactionValue."Value ID" of
                                6:
                                    SGST_Amt += Round(TaxTransactionValue.Amount, GetGSTRoundingPrecision(ComponentName));
                                2:
                                    CGST_Amt += Round(TaxTransactionValue.Amount, GetGSTRoundingPrecision(ComponentName));
                                3:
                                    IGST_Amt += Round(TaxTransactionValue.Amount, GetGSTRoundingPrecision(ComponentName));
                            end;
                        until TaxTransactionValue.Next() = 0;
                end;
            until PurchaseLine.Next() = 0;
    end;

    local procedure GetComponentName(PurchaseLine: Record "Purchase Line";
        GSTSetup: Record "GST Setup"): Code[30]
    var
        ComponentName: Code[30];
    begin
        if GSTSetup."GST Tax Type" = GSTLbl then
            if PurchaseLine."GST Jurisdiction Type" = PurchaseLine."GST Jurisdiction Type"::Interstate then
                ComponentName := IGSTLbl
            else
                ComponentName := CGSTLbl
        else
            if GSTSetup."Cess Tax Type" = GSTCESSLbl then
                ComponentName := CESSLbl;
        exit(ComponentName)
    end;

    procedure GetGSTRoundingPrecision(ComponentName: Code[30]): Decimal
    var
        TaxComponent: Record "Tax Component";
        GSTSetup: Record "GST Setup";
        GSTRoundingPrecision: Decimal;
    begin
        if not GSTSetup.Get() then
            exit;
        GSTSetup.TestField("GST Tax Type");

        TaxComponent.SetRange("Tax Type", GSTSetup."GST Tax Type");
        TaxComponent.SetRange(Name, ComponentName);
        TaxComponent.FindFirst();
        if TaxComponent."Rounding Precision" <> 0 then
            GSTRoundingPrecision := TaxComponent."Rounding Precision"
        else
            GSTRoundingPrecision := 1;
        exit(GSTRoundingPrecision);
    end;


}
