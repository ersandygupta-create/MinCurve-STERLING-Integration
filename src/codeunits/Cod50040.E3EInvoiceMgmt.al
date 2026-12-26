codeunit 50040 "E3 E-Invoice Management"
{
    Permissions = tabledata "E3 e-Invoice Log" = rimd,
                  tabledata "Sales Invoice Header" = rm,
                  tabledata "Sales Cr.Memo Header" = rm;

    trigger OnRun()
    begin
        if IsInvoice then
            GenerateSalesInvoice(SalesInvoiceHeader)
        else
            GenerateSalesCreditMemo(SalesCrMemoHeader);
    end;

    procedure SetSalesInvoice(Invoice: Record "Sales Invoice Header")
    begin
        SalesInvoiceHeader := Invoice;
        IsInvoice := true;
    end;

    procedure SetSalesInvHeader(Invoice: Record "Sales Invoice Header")
    begin
        SetSalesInvoice(Invoice);
    end;

    procedure SetCrMemoHeader(CreditMemo: Record "Sales Cr.Memo Header")
    begin
        SalesCrMemoHeader := CreditMemo;
        IsInvoice := false;
    end;

    procedure BuildLegacyPayload(Invoice: Record "Sales Invoice Header"; CreditMemo: Record "Sales Cr.Memo Header"; InvoiceSelected: Boolean; Setup: Record "E3 E-Invoice Setup"): JsonObject
    begin
        EInvoiceConnectionSetup := Setup;
        if InvoiceSelected then begin
            SetSalesInvoice(Invoice);
            exit(BuildPayload(Invoice."No.", Invoice."GST Customer Type", Invoice."Ship-to Code", Invoice."Currency Factor"));
        end;
        SetCrMemoHeader(CreditMemo);
        exit(BuildPayload(CreditMemo."No.", CreditMemo."GST Customer Type", CreditMemo."Ship-to Code", CreditMemo."Currency Factor"));
    end;

    var
        EInvoiceConnectionSetup: Record "E3 E-Invoice Setup";
        SalesInvoiceHeader: Record "Sales Invoice Header";
        SalesCrMemoHeader: Record "Sales Cr.Memo Header";
        IsInvoice: Boolean;
        DocumentNo: Code[20];
        CurrExRate: Decimal;
        BuyerGSTIN: Code[15];
        BuyerAdd1: Text[100];
        BuyerAdd2: Text[100];
        BuyerLoc: Text[100];
        BuyerPin: Text[10];
        BuyerStcd: Text[100];
        BuyerPOS: Text[10];
        BuyerLglNm: Text[150];
        BuyerCountry: Text[150];
        transactionMode: Text[10];
        GlobalStcd: Code[10];
        Depth: Integer;
        Objects: array[8] of JsonObject;
        Arrays: array[8] of JsonArray;
        IsArray: array[8] of Boolean;
        PropertyNames: array[8] of Text;
        Payload: JsonObject;
        SupressMessages: Boolean;
        SalesLinesErr: Label 'The e-invoice supports up to 1000 lines. This document has %1 lines.';
        IntegrationDisabledErr: Label 'E-invoice integration is disabled in company %1. Setup key: %2. Setup System ID: %3.';

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnAfterPostSalesDoc', '', false, false)]
    local procedure GenerateAfterPosting(var SalesHeader: Record "Sales Header"; SalesInvHdrNo: Code[20]; SalesCrMemoHdrNo: Code[20]; CommitIsSuppressed: Boolean; InvtPickPutaway: Boolean; PreviewMode: Boolean)
    var
        Setup: Record "E3 E-Invoice Setup";
        Invoice: Record "Sales Invoice Header";
        CreditMemo: Record "Sales Cr.Memo Header";
        Management: Codeunit "E3 E-Invoice Management";
        PostedDocumentNo: Code[20];
    begin
        if PreviewMode or CommitIsSuppressed or InvtPickPutaway then
            exit;
        if SalesHeader."GST Customer Type" in [SalesHeader."GST Customer Type"::Unregistered, SalesHeader."GST Customer Type"::" "] then
            exit;
        if not Setup.Get('0') then
            exit;
        if not (Setup."Integration Enabled") then
            exit;

        if (SalesInvHdrNo <> '') and Invoice.Get(SalesInvHdrNo) then begin
            if Invoice."IRN Hash" <> '' then
                exit;
            Management.SetSalesInvHeader(Invoice);
            PostedDocumentNo := SalesInvHdrNo;
        end else
            if (SalesCrMemoHdrNo <> '') and CreditMemo.Get(SalesCrMemoHdrNo) then begin
                if CreditMemo."IRN Hash" <> '' then
                    exit;
                Management.SetCrMemoHeader(CreditMemo);
                PostedDocumentNo := SalesCrMemoHdrNo;
            end else
                exit;

        if not Management.Run() then
            if GuiAllowed() then
                Message('Automatic e-invoice generation failed for %1. %2', PostedDocumentNo, GetLastErrorText());
    end;

    procedure GenerateSalesInvoice(var Invoice: Record "Sales Invoice Header"): Boolean
    begin
        SalesInvoiceHeader := Invoice;
        IsInvoice := true;
        if not Generate(Invoice."No.", Invoice."Location GST Reg. No.", Invoice."GST Customer Type", Invoice."Ship-to Code", Invoice."Currency Factor") then
            exit(false);

        Invoice := SalesInvoiceHeader;
        exit(true);
    end;

    procedure GenerateSalesCreditMemo(var CreditMemo: Record "Sales Cr.Memo Header"): Boolean
    begin
        SetCrMemoHeader(CreditMemo);
        if not Generate(CreditMemo."No.", CreditMemo."Location GST Reg. No.", CreditMemo."GST Customer Type", CreditMemo."Ship-to Code", CreditMemo."Currency Factor") then
            exit(false);

        CreditMemo := SalesCrMemoHeader;
        exit(true);
    end;

    local procedure Generate(No: Code[20]; GSTIN: Code[20]; CustomerType: Enum "GST Customer Type"; ShipToCode: Code[10]; CurrencyFactor: Decimal): Boolean
    var
        Log: Record "E3 e-Invoice Log";
        RequestText: Text;
    begin
        EInvoiceConnectionSetup.Get('0');
        if not EInvoiceConnectionSetup."Integration Enabled" then
            Error(IntegrationDisabledErr, CompanyName(), EInvoiceConnectionSetup."Primary Key", EInvoiceConnectionSetup.SystemId);
        EInvoiceConnectionSetup.TestField("Generate E-Invoice API");
        if not LowerCase(EInvoiceConnectionSetup."Generate E-Invoice API").StartsWith('https://') then
            Error('The Generate IRN API must use HTTPS.');

        EInvoiceConnectionSetup.TestField("Generate E-Invoice API");
        if not LowerCase(EInvoiceConnectionSetup."Generate E-Invoice API").StartsWith('https://') then
            Error('The Generate IRN API must use HTTPS.');
        EInvoiceConnectionSetup.TestField("User ID");
        EInvoiceConnectionSetup.TestField(Password);
        if CustomerType in [CustomerType::Unregistered, CustomerType::" "] then
            Error('E-invoicing is not applicable to this GST customer type.');
        if StrLen(No) > 16 then
            Error('Document number %1 exceeds the 16-character e-invoice limit.', No);

        if EInvoiceConnectionSetup."Integration Mode" = EInvoiceConnectionSetup."Integration Mode"::Sandbox then begin
            EInvoiceConnectionSetup.TestField("Demo GSTIN");
            EInvoiceConnectionSetup.TestField("Demo City");
            EInvoiceConnectionSetup.TestField("Demo Post Code");
            GSTIN := EInvoiceConnectionSetup."Demo GSTIN";
        end;
        if GSTIN = '' then
            Error('Enter the location GST registration number for document %1.', No);

        Payload := BuildPayload(No, CustomerType, ShipToCode, CurrencyFactor);
        Payload.WriteTo(RequestText);

        if IsInvoice then
            Log."Document Type" := Log."Document Type"::Invoice
        else
            Log."Document Type" := Log."Document Type"::"Credit Memo";
        if IsInvoice then begin
            SalesInvoiceHeader.LockTable();
            SalesInvoiceHeader.Get(No);
            if SalesInvoiceHeader."IRN Hash" <> '' then
                Error('An IRN has already been issued for document %1.', No);
        end else begin
            SalesCrMemoHeader.LockTable();
            SalesCrMemoHeader.Get(No);
            SalesCrMemoHeader.TestField("IRN Hash", '');
        end;
        Log.LockTable();
        Log.SetRange("Document Type", Log."Document Type");
        Log.SetRange("Document No.", No);
        Log.SetFilter("IRN Status", '%1|%2', Log."IRN Status"::Generated, Log."IRN Status"::Cancelled);
        if not Log.IsEmpty() then
            Error('An IRN has already been issued for document %1.', No);
        Log.SetRange("IRN Status");
        Log.Init();
        Log."Document No." := No;
        Log.GSTIN := GSTIN;
        Log."Sync Date Time" := CurrentDateTime();
        while not Log.Insert() do
            Log."Sync Date Time" += 1;
        exit(SendForGeneration(Log, RequestText));
    end;

    local procedure BuildPayload(No: Code[20]; CustomerType: Enum "GST Customer Type"; ShipToCode: Code[10]; CurrencyFactor: Decimal): JsonObject
    begin
        Clear(Payload);
        Clear(Depth);
        Clear(GlobalStcd);
        DocumentNo := No;
        CurrExRate := 1;
        if CurrencyFactor <> 0 then
            CurrExRate := 1 / CurrencyFactor;
        WriteFileHeader();
        ReadSupplierDtls();
        ReadTransDtls(CustomerType, ShipToCode);
        ReadDocDtls();
        ReadBuyerDtls();
        ReadShipDtls();
        if CustomerType in [CustomerType::Export, CustomerType::"Deemed Export"] then
            ReadExpDtls();
        ReadValDtls();
        ReadItemList();
        WriteEndObject();
        WriteEndArray();
        WriteEndObject();
        exit(Payload);
    end;

    local procedure WriteFileHeader()
    begin
        WriteStartObject;
    end;

    local procedure ReadSupplierDtls()
    var
        CompanyInformationBuff: Record "Company Information";
        LocationBuff: Record "Location";
        StateBuff: Record State;
        Gstin: Text[15];
        TrdNm: Text[100];
        Add1: Text[60];
        Add2: Text[60];
        Loc: Text[60];
        StateName: Text[60];
        Pin: Text[6];
        Stcd: Text[2];
        Ph: Text[10];
        Em: Text[50];
        LegName: Text[100];
    begin
        IF IsInvoice THEN
            WITH SalesInvoiceHeader DO BEGIN
                LocationBuff.GET(SalesInvoiceHeader."Location Code");
                Gstin := SalesInvoiceHeader."Location GST Reg. No."; //LocationBuff."GST Registration No.";
                CompanyInformationBuff.GET;
                TrdNm := CompanyInformationBuff.Name;
                LegName := CompanyInformationBuff.Name;

                Add1 := LocationBuff.Address;
                Add2 := LocationBuff."Address 2";
                Loc := LocationBuff.City;
                Pin := COPYSTR(LocationBuff."Post Code", 1, 6);
                StateBuff.GET(LocationBuff."State Code");
                StateName := StateBuff.Description;
                Stcd := StateBuff."State Code (GST Reg. No.)";
                Ph := ''; //COPYSTR(LocationBuff."Phone No.",1,10);
                Em := ''; //COPYSTR(LocationBuff."E-Mail",1,50);
            END
        ELSE
            WITH SalesCrMemoHeader DO BEGIN
                LocationBuff.GET(SalesCrMemoHeader."Location Code");
                Gstin := SalesCrMemoHeader."Location GST Reg. No.";  //LocationBuff."GST Registration No.";
                CompanyInformationBuff.GET;
                TrdNm := CompanyInformationBuff.Name;
                LegName := CompanyInformationBuff.Name;

                Add1 := LocationBuff.Address;
                Add2 := LocationBuff."Address 2";
                Loc := LocationBuff.City;
                StateName := LocationBuff.City;
                Pin := COPYSTR(LocationBuff."Post Code", 1, 6);
                StateBuff.GET(LocationBuff."State Code");
                StateName := StateBuff.Description;
                Stcd := StateBuff."State Code (GST Reg. No.)";
                Ph := ''; //COPYSTR(LocationBuff."Phone No.",1,10);
                Em := ''; //COPYSTR(LocationBuff."E-Mail",1,50);
            END;

        IF EInvoiceConnectionSetup."Integration Mode" = EInvoiceConnectionSetup."Integration Mode"::Sandbox THEN BEGIN
            GlobalStcd := Stcd;
            Gstin := EInvoiceConnectionSetup."Demo GSTIN";
            Loc := EInvoiceConnectionSetup."Demo City";
            Pin := EInvoiceConnectionSetup."Demo Post Code";
            Stcd := CopyStr(Gstin, 1, 2);
            Ph := '';
            Em := '';
        END;

        WriteSupplierDtls(Gstin, TrdNm, LegName, Add1, Add2, Loc, StateName, Pin, Stcd, Ph, Em);
    end;

    local procedure WriteSupplierDtls(Gstin: Text[15]; TrdNm: Text[100]; LegName: Text[100]; Add1: Text[60]; Add2: Text[60]; Loc: Text[60]; StateName: Text[60]; Pin: Text[6]; Stcd: Text[2]; Ph: Text[10]; Em: Text[50])
    begin
        WritePropertyName('supplier_GSTIN');
        WriteValue(Gstin);

        WritePropertyName('supplier_Legal_Name');
        WriteValue(LegName);

        WritePropertyName('supplier_trading_name');
        WriteValue(TrdNm);

        WritePropertyName('supplier_Address1');
        WriteValue(Add1);

        WritePropertyName('supplier_Address2');
        WriteValue(Add2);

        WritePropertyName('supplier_City');
        WriteValue(Loc);

        WritePropertyName('supplier_Pincode');
        WriteValue(Pin);

        WritePropertyName('supplier_State');
        WriteValue(Stcd);

        WritePropertyName('supplier_Phone');
        IF Ph <> '' THEN
            WriteValue(Ph)
        ELSE
            WriteNull;

        WritePropertyName('supplier_Email');
        IF Em <> '' THEN
            WriteValue(Em)
        ELSE
            WriteNull;
    end;

    local procedure ReadTransDtls(GSTCustType: Enum "GST Customer Type"; ShipToCode: Code[10])
    var
        SalesInvoiceLine: Record "Sales Invoice Line";
        SalesCrMemoLine: Record "Sales Cr.Memo Line";
        catg: Text[10];
        Typ: Text[3];
        IgstOnIntra: Text[1];
    begin
        transactionMode := '';
        IgstOnIntra := 'N';
        IF IsInvoice THEN BEGIN
            IF GSTCustType IN [SalesInvoiceHeader."GST Customer Type"::Registered, SalesInvoiceHeader."GST Customer Type"::Exempted] THEN
                catg := 'B2B'
            ELSE
                IF SalesInvoiceHeader."GST Without Payment of Duty" THEN BEGIN
                    CASE SalesInvoiceHeader."GST Customer Type" OF
                        SalesInvoiceHeader."GST Customer Type"::Export:
                            catg := 'EXPWOP';
                        SalesInvoiceHeader."GST Customer Type"::"Deemed Export":
                            catg := 'DEXP';
                        SalesInvoiceHeader."GST Customer Type"::"SEZ Unit",
                      SalesInvoiceHeader."GST Customer Type"::"SEZ Development":
                            catg := 'SEZWOP';
                    END;
                END ELSE BEGIN
                    CASE SalesInvoiceHeader."GST Customer Type" OF
                        SalesInvoiceHeader."GST Customer Type"::Export:
                            catg := 'EXPWP';
                        SalesInvoiceHeader."GST Customer Type"::"Deemed Export":
                            catg := 'DEXP';
                        SalesInvoiceHeader."GST Customer Type"::"SEZ Unit",
                      SalesInvoiceHeader."GST Customer Type"::"SEZ Development":
                            catg := 'SEZWP';
                    END;
                END;

            IF ShipToCode <> '' THEN BEGIN
                SalesInvoiceLine.SETRANGE("Document No.", DocumentNo);
                IF SalesInvoiceLine.FINDSET THEN
                    REPEAT
                        IF SalesInvoiceLine."GST Place of Supply" <> SalesInvoiceLine."GST Place of Supply"::"Ship-to Address" THEN
                            Typ := 'SHP'
                        ELSE
                            Typ := 'REG';
                    UNTIL SalesInvoiceLine.NEXT = 0;
            END ELSE
                Typ := 'REG';
            IgstOnIntra := 'N';

        END ELSE BEGIN
            IF GSTCustType IN [SalesCrMemoHeader."GST Customer Type"::Registered, SalesCrMemoHeader."GST Customer Type"::Exempted] THEN
                catg := 'B2B'
            ELSE
                IF SalesCrMemoHeader."GST Without Payment of Duty" THEN BEGIN
                    CASE SalesCrMemoHeader."GST Customer Type" OF
                        SalesCrMemoHeader."GST Customer Type"::Export:
                            catg := 'EXPWOP';
                        SalesCrMemoHeader."GST Customer Type"::"Deemed Export":
                            catg := 'DEXP';
                        SalesCrMemoHeader."GST Customer Type"::"SEZ Unit",
                      SalesCrMemoHeader."GST Customer Type"::"SEZ Development":
                            catg := 'SEZWOP';
                    END;
                END ELSE BEGIN
                    CASE SalesCrMemoHeader."GST Customer Type" OF
                        SalesCrMemoHeader."GST Customer Type"::Export:
                            catg := 'EXPWP';
                        SalesCrMemoHeader."GST Customer Type"::"Deemed Export":
                            catg := 'DEXP';
                        SalesCrMemoHeader."GST Customer Type"::"SEZ Unit",
                      SalesCrMemoHeader."GST Customer Type"::"SEZ Development":
                            catg := 'SEZWP';
                    END;
                END;

            SalesCrMemoLine.SETRANGE("Document No.", DocumentNo);
            IF SalesCrMemoLine.FINDSET THEN
                REPEAT
                    IF SalesCrMemoLine."GST Place of Supply" = SalesCrMemoLine."GST Place of Supply"::"Ship-to Address" THEN
                        Typ := 'REG'
                    ELSE
                        Typ := 'SHP';
                UNTIL SalesCrMemoLine.NEXT = 0;
            IgstOnIntra := 'N';
        END;

        transactionMode := Typ;
        WriteTransDtls(catg, 'N', Typ, 'N', 'Y', '', IgstOnIntra);
    end;

    local procedure WriteTransDtls(catg: Text[10]; RegRev: Text[2]; Typ: Text[3]; EcmTrnSel: Text[5]; EcmTrn: Text[1]; EcmGstin: Text[15]; IgstOnIntra: Text[1])
    begin
        WritePropertyName('inv');
        WriteStartArray;
        WriteStartObject;

        WritePropertyName('transaction_details');
        WriteStartObject;

        WritePropertyName('transactionMode');
        WriteValue(Typ);

        WritePropertyName('invoice_type_code');
        WriteValue(catg);

        WritePropertyName('reversecharge');
        WriteValue(RegRev);

        WritePropertyName('IgstOnIntra');
        WriteValue(IgstOnIntra);

        WritePropertyName('ecom_GSTIN');
        WriteValue(EcmGstin);

        WriteEndObject;
    end;

    local procedure ReadDocDtls()
    var
        Typ: Text[3];
        Dt: Text[10];
        OrgInvNo: Text[16];
        RDt: Text[6];
    begin
        CLEAR(OrgInvNo);
        IF IsInvoice THEN BEGIN
            IF SalesInvoiceHeader."Invoice Type" = SalesInvoiceHeader."Invoice Type"::Taxable THEN
                Typ := 'INV'
            ELSE
                IF (SalesInvoiceHeader."Invoice Type" = SalesInvoiceHeader."Invoice Type"::"Debit Note") OR
                    (SalesInvoiceHeader."Invoice Type" = SalesInvoiceHeader."Invoice Type"::Supplementary)
                THEN
                    Typ := 'DBN'
                ELSE
                    Typ := 'INV';
            Dt := FORMAT(SalesInvoiceHeader."Posting Date", 0, '<Day,2>-<Month,2>-<Year4>');
            RDt := '12' + FORMAT(SalesInvoiceHeader."Posting Date", 0, '<Year4>');
        END ELSE BEGIN
            Typ := 'CRN';
            Dt := FORMAT(SalesCrMemoHeader."Posting Date", 0, '<Day,2>-<Month,2>-<Year4>');
            RDt := '12' + FORMAT(SalesCrMemoHeader."Posting Date", 0, '<Year4>');

            IF SalesCrMemoHeader."Applies-to Doc. Type" = SalesCrMemoHeader."Applies-to Doc. Type"::Invoice THEN
                IF SalesCrMemoHeader."Applies-to Doc. No." <> '' THEN
                    OrgInvNo := SalesCrMemoHeader."Applies-to Doc. No.";
        END;


        WriteDocDtls(Typ, COPYSTR(DocumentNo, 1, 16), Dt, OrgInvNo, RDt);
    end;

    local procedure WriteDocDtls(Typ: Text[3]; No: Text[16]; Dt: Text[10]; OrgInvNo: Text[16]; RDt: Text[6])
    begin
        WritePropertyName('document_details');
        WriteStartObject;

        WritePropertyName('invoice_subtype_code');
        WriteValue(Typ);

        WritePropertyName('invoiceNum');
        WriteValue(No);

        WritePropertyName('invoiceDate');
        WriteValue(Dt);

        WritePropertyName('return_period');
        WriteValue(RDt);

        WritePropertyName('transaction_id');
        WriteValue('');

        WritePropertyName('plant');
        WriteValue('');

        WritePropertyName('custom');
        WriteValue('');

        WriteEndObject;
    end;

    local procedure ReadBuyerDtls()
    var
        Contact: Record "Contact";
        SalesInvoiceLine: Record "Sales Invoice Line";
        SalesCrMemoLine: Record "Sales Cr.Memo Line";
        ShipToAddr: Record "Ship-to Address";
        StateBuff: Record State;
        Gstin: Text[15];
        TrdNm: Text[100];
        Add1: Text[60];
        Add2: Text[60];
        Flno: Text[60];
        Loc: Text[60];
        StateName: Text[60];
        Pin: Text[6];
        Stcd: Text[2];
        Ph: Text[10];
        Em: Text[50];
        LegName: Text[100];
        Cust: Record "Customer";
        RecLoc: Record "Location";
        PlaceOfSupp: Text[2];
    begin
        CLEAR(Stcd);
        CLEAR(Ph);
        CLEAR(Em);
        CLEAR(Add1);
        CLEAR(Add2);

        BuyerGSTIN := '';
        BuyerAdd1 := '';
        BuyerAdd2 := '';
        BuyerLoc := '';
        BuyerPin := '';
        BuyerStcd := '';
        BuyerLglNm := '';
        BuyerPOS := '';

        IF IsInvoice THEN
            WITH SalesInvoiceHeader DO BEGIN
                Cust.GET(SalesInvoiceHeader."Bill-to Customer No.");
                Gstin := SalesInvoiceHeader."Customer GST Reg. No."; //Cust."GST Registration No.";
                TrdNm := "Bill-to Name";
                LegName := "Bill-to Name";
                Add1 := "Bill-to Address";
                Add2 := "Bill-to Address 2";
                Loc := "Bill-to City";
                StateName := '';
                Pin := COPYSTR("Bill-to Post Code", 1, 6);
                SalesInvoiceLine.SETRANGE("Document No.", "No.");
                SalesInvoiceLine.SetFilter(Type, '<>0');
                IF SalesInvoiceLine.FINDFIRST THEN
                    IF SalesInvoiceLine."GST Place of Supply" = SalesInvoiceLine."GST Place of Supply"::"Bill-to Address" THEN BEGIN
                        IF NOT ("GST Customer Type" = "GST Customer Type"::Export) THEN BEGIN
                            StateBuff.GET("GST Bill-to State Code");
                            Stcd := StateBuff."State Code (GST Reg. No.)";
                            PlaceOfSupp := Stcd;
                            StateName := StateBuff.Description;
                        END ELSE BEGIN
                            StateName := '';
                            Stcd := '96';
                            PlaceOfSupp := '96';
                            IF Gstin = '' THEN
                                Gstin := 'URP';
                            Pin := '';
                        END;

                        IF Contact.GET("Bill-to Contact No.") THEN BEGIN
                            Ph := ''; //COPYSTR(Contact."Phone No.",1,10);
                            Em := ''; //COPYSTR(Contact."E-Mail",1,50);
                        END ELSE BEGIN
                            Ph := '';
                            Em := '';
                        END;
                    END ELSE
                        IF SalesInvoiceLine."GST Place of Supply" = SalesInvoiceLine."GST Place of Supply"::"Ship-to Address" THEN BEGIN
                            IF NOT ("GST Customer Type" = "GST Customer Type"::Export) THEN BEGIN
                                StateBuff.GET("GST Ship-to State Code");
                                PlaceOfSupp := StateBuff."State Code (GST Reg. No.)";
                                StateName := StateBuff.Description;
                                ShipToAddr.GET("Sell-to Customer No.", "Ship-to Code");
                                Gstin := ShipToAddr."GST Registration No.";
                                TrdNm := "Ship-to Name";
                                LegName := "Ship-to Name";
                                Add1 := "Ship-to Address";
                                Add2 := "Ship-to Address 2";
                                Loc := "Ship-to City";
                                Pin := COPYSTR("Ship-to Post Code", 1, 6);
                                StateBuff.GET("GST Ship-to State Code");
                                Stcd := StateBuff."State Code (GST Reg. No.)";

                            END ELSE BEGIN
                                PlaceOfSupp := '96';
                                Stcd := '96';
                                IF Gstin = '' THEN
                                    Gstin := 'URP';
                                Pin := '';
                            END;

                            IF ShipToAddr.GET("Sell-to Customer No.", "Ship-to Code") THEN BEGIN
                                Ph := ''; //COPYSTR(ShipToAddr."Phone No.",1,10);
                                Em := ''; //COPYSTR(ShipToAddr."E-Mail",1,50);
                            END ELSE BEGIN
                                Ph := '';
                                Em := '';
                            END;
                        END ELSE BEGIN
                            IF ("GST Customer Type" = "GST Customer Type"::Export) THEN
                                Stcd := '96'
                            ELSE
                                Stcd := '';
                            Ph := '';
                            Em := '';
                        END;
            END
        ELSE
            WITH SalesCrMemoHeader DO BEGIN
                Cust.GET(SalesCrMemoHeader."Bill-to Customer No.");
                Gstin := SalesCrMemoHeader."Customer GST Reg. No."; //Cust."GST Registration No.";
                TrdNm := "Bill-to Name";
                LegName := "Bill-to Name";
                Add1 := "Bill-to Address";
                Add2 := "Bill-to Address 2";
                Loc := "Bill-to City";
                Pin := COPYSTR("Bill-to Post Code", 1, 6);
                SalesCrMemoLine.SETRANGE("Document No.", "No.");
                SalesCrMemoLine.SETFILTER(Type, '<>%1', SalesCrMemoLine.Type::" ");
                IF SalesCrMemoLine.FINDFIRST THEN
                    IF SalesCrMemoLine."GST Place of Supply" = SalesCrMemoLine."GST Place of Supply"::"Bill-to Address" THEN BEGIN
                        IF NOT ("GST Customer Type" = "GST Customer Type"::Export) THEN BEGIN
                            StateBuff.GET("GST Bill-to State Code");
                            Stcd := StateBuff."State Code (GST Reg. No.)";
                            PlaceOfSupp := Stcd;
                            StateName := StateBuff.Description;
                        END ELSE BEGIN
                            PlaceOfSupp := '96';
                            Stcd := '96';
                            IF Gstin = '' THEN
                                Gstin := 'URP';
                            Pin := '';
                        END;

                        IF Contact.GET("Bill-to Contact No.") THEN BEGIN
                            Ph := ''; //COPYSTR(Contact."Phone No.",1,10);
                            Em := ''; //COPYSTR(Contact."E-Mail",1,50);
                        END ELSE BEGIN
                            Ph := '';
                            Em := '';
                        END;
                    END ELSE
                        IF SalesCrMemoLine."GST Place of Supply" = SalesCrMemoLine."GST Place of Supply"::"Ship-to Address" THEN BEGIN
                            IF NOT (SalesCrMemoHeader."GST Customer Type" = SalesCrMemoHeader."GST Customer Type"::Export) THEN BEGIN
                                StateBuff.GET("GST Ship-to State Code");
                                PlaceOfSupp := StateBuff."State Code (GST Reg. No.)";
                                StateName := StateBuff.Description;
                                ShipToAddr.GET("Sell-to Customer No.", "Ship-to Code");
                                Gstin := ShipToAddr."GST Registration No.";
                                TrdNm := "Ship-to Name";
                                LegName := "Ship-to Name";
                                Add1 := "Ship-to Address";
                                Add2 := "Ship-to Address 2";
                                Loc := "Ship-to City";
                                Pin := COPYSTR("Ship-to Post Code", 1, 6);
                                StateBuff.GET("GST Ship-to State Code");
                                Stcd := StateBuff."State Code (GST Reg. No.)";

                            END ELSE BEGIN
                                PlaceOfSupp := '96';
                                Stcd := '96';
                                IF Gstin = '' THEN
                                    Gstin := 'URP';
                                Pin := '';
                            END;

                            IF ShipToAddr.GET("Sell-to Customer No.", "Ship-to Code") THEN BEGIN
                                Ph := ''; //COPYSTR(ShipToAddr."Phone No.",1,10);
                                Em := ''; //COPYSTR(ShipToAddr."E-Mail",1,50);
                            END ELSE BEGIN
                                Ph := '';
                                Em := '';
                            END;
                        END ELSE BEGIN
                            IF (SalesCrMemoHeader."GST Customer Type" = SalesCrMemoHeader."GST Customer Type"::Export) THEN
                                Stcd := '96'
                            ELSE
                                Stcd := '';
                            Ph := '';
                            Em := '';
                        END;
            END;



        BuyerGSTIN := Gstin;
        BuyerLglNm := LegName;
        BuyerAdd1 := Add1;
        BuyerAdd2 := Add2;
        BuyerLoc := Loc;
        BuyerPin := Pin;

        if Stcd = '' then
            Stcd := CopyStr(Gstin, 1, 2);
        if PlaceOfSupp = '' then
            PlaceOfSupp := Stcd;
        BuyerStcd := Stcd;
        BuyerPOS := PlaceOfSupp;
        WriteBuyerDtls(Gstin, TrdNm, LegName, Add1, Add2, Loc, StateName, Pin, Stcd, Ph, Em, PlaceOfSupp);

    end;

    local procedure WriteBuyerDtls(Gstin: Text[15]; TrdNm: Text[100]; LegName: Text[100]; Add1: Text[60]; Add2: Text[60]; Loc: Text[60]; StateName: Text[60]; Pin: Text[6]; Stcd: Text[2]; Ph: Text[10]; Em: Text[50]; PlaceOfSupp: Text[2])
    var
        IntPin: Integer;
        IntStcd: Integer;
        IntPh: Integer;
    begin
        WritePropertyName('billing_Information');
        WriteStartObject;

        WritePropertyName('billing_GSTIN');
        IF Gstin <> '' THEN
            WriteValue(Gstin)
        ELSE
            WriteNull;

        WritePropertyName('billing_Name');
        IF LegName <> '' THEN
            WriteValue(LegName)
        ELSE
            WriteNull;

        WritePropertyName('billing_trade_name');
        IF TrdNm <> '' THEN
            WriteValue(TrdNm)
        ELSE
            WriteNull;

        WritePropertyName('billing_Address1');
        IF Add1 <> '' THEN
            WriteValue(Add1)
        ELSE
            WriteNull;

        WritePropertyName('billing_Address2');
        IF Add2 <> '' THEN
            WriteValue(Add2)
        ELSE
            WriteNull;

        WritePropertyName('billing_City');
        IF Loc <> '' THEN
            WriteValue(Loc)
        ELSE
            WriteNull;

        WritePropertyName('billing_Pincode');
        IF Pin <> '' THEN
            WriteValue(Pin)
        ELSE
            WriteNull;

        WritePropertyName('billing_POS');
        IF Stcd <> '' THEN
            WriteValue(PlaceOfSupp)
        ELSE
            WriteNull;

        WritePropertyName('billing_State');
        IF Stcd <> '' THEN
            WriteValue(Stcd)
        ELSE
            WriteNull;

        WritePropertyName('billing_Phone');
        IF Ph <> '' THEN
            WriteValue(Ph)
        ELSE
            WriteNull;
        WritePropertyName('billing_Email');
        IF Em <> '' THEN
            WriteValue(Em)
        ELSE
            WriteNull;

        WriteEndObject;
    end;

    local procedure ReadShipDtls()
    var
        ShipToAddr: Record "Ship-to Address";
        StateBuff: Record State;
        Gstin: Text[15];
        TrdNm: Text[100];
        LegName: Text[100];
        Add1: Text[60];
        Add2: Text[60];
        Flno: Text[60];
        Loc: Text[60];
        Dst: Text[60];
        Pin: Text[6];
        Stcd: Text[2];
        Ph: Text[10];
        Em: Text[50];
    begin
        IF IsInvoice THEN BEGIN
            IF (SalesInvoiceHeader."Ship-to Code" <> '') THEN BEGIN
                WITH SalesInvoiceHeader DO BEGIN
                    ShipToAddr.GET("Sell-to Customer No.", "Ship-to Code");
                    Gstin := ShipToAddr."GST Registration No.";
                    TrdNm := "Ship-to Name";
                    LegName := "Ship-to Name";
                    Add1 := "Ship-to Address";
                    Add2 := "Ship-to Address 2";
                    Loc := "Ship-to City";
                    Dst := "Ship-to City";
                    Pin := COPYSTR("Ship-to Post Code", 1, 6);
                    StateBuff.GET("GST Ship-to State Code");
                    Stcd := StateBuff."State Code (GST Reg. No.)";
                    Ph := COPYSTR(ShipToAddr."Phone No.", 1, 10);
                    Em := COPYSTR(ShipToAddr."E-Mail", 1, 50);
                END;
            END ELSE BEGIN
                Gstin := BuyerGSTIN;
                TrdNm := BuyerLglNm;
                LegName := BuyerLglNm;
                Add1 := BuyerAdd1;
                Add2 := BuyerAdd2;
                Loc := BuyerLoc;
                Stcd := BuyerStcd;
                Pin := BuyerPin;
            END;
        END ELSE
            IF SalesCrMemoHeader."Ship-to Code" <> '' THEN BEGIN
                WITH SalesCrMemoHeader DO BEGIN
                    ShipToAddr.GET("Sell-to Customer No.", "Ship-to Code");
                    Gstin := ShipToAddr."GST Registration No.";
                    TrdNm := "Ship-to Name";
                    LegName := "Ship-to Name";
                    Add1 := "Ship-to Address";
                    Add2 := "Ship-to Address 2";
                    Loc := "Ship-to City";
                    Dst := "Ship-to City";
                    Pin := COPYSTR("Ship-to Post Code", 1, 6);
                    StateBuff.GET("GST Ship-to State Code");
                    Stcd := StateBuff."State Code (GST Reg. No.)";
                    Ph := COPYSTR(ShipToAddr."Phone No.", 1, 10);
                    Em := COPYSTR(ShipToAddr."E-Mail", 1, 50);
                END;
            END ELSE BEGIN
                Gstin := BuyerGSTIN;
                TrdNm := BuyerLglNm;
                LegName := BuyerLglNm;
                Add1 := BuyerAdd1;
                Add2 := BuyerAdd2;
                Loc := BuyerLoc;
                Stcd := BuyerStcd;
                Pin := BuyerPin;
            END;

        WriteShipDtls(Gstin, TrdNm, LegName, Add1, Add2, Loc, Dst, Pin, Stcd, Ph, Em);
        IF transactionMode IN ['CMB', 'DIS'] THEN
            WriteDispatchDtls(Gstin, TrdNm, LegName, Add1, Add2, Loc, Dst, Pin, Stcd, Ph, Em);
    end;

    local procedure WriteShipDtls(Gstin: Text[15]; TrdNm: Text[100]; LegName: Text[100]; Add1: Text[60]; Add2: Text[60]; Loc: Text[60]; Dst: Text[60]; Pin: Text[6]; Stcd: Text[2]; Ph: Text[10]; Em: Text[50])
    begin
        WritePropertyName('shipping_Information');
        WriteStartObject;

        WritePropertyName('shippingTo_GSTIN');
        IF Gstin <> '' THEN
            WriteValue(Gstin)
        ELSE
            WriteNull;

        WritePropertyName('shippingTo_Name');
        IF LegName <> '' THEN
            WriteValue(LegName)
        ELSE
            WriteNull;

        WritePropertyName('shippingTo_trade_name');
        IF TrdNm <> '' THEN
            WriteValue(TrdNm)
        ELSE
            WriteNull;

        WritePropertyName('shippingTo_Address1');
        IF Add1 <> '' THEN
            WriteValue(Add1)
        ELSE
            WriteNull;

        WritePropertyName('shippingTo_Address2');
        IF Add2 <> '' THEN
            WriteValue(Add2)
        ELSE
            WriteNull;

        WritePropertyName('shippingTo_Place');
        IF Loc <> '' THEN
            WriteValue(Loc)
        ELSE
            WriteNull;

        WritePropertyName('shippingTo_Pincode');
        IF Pin <> '' THEN
            WriteValue(Pin)
        ELSE
            WriteNull;

        WritePropertyName('shippingTo_State');
        IF Stcd <> '' THEN
            WriteValue(Stcd)
        ELSE
            WriteNull;

        WriteEndObject;
    end;

    local procedure WriteDispatchDtls(Gstin: Text[15]; TrdNm: Text[100]; LegName: Text[100]; Add1: Text[60]; Add2: Text[60]; Loc: Text[60]; Dst: Text[60]; Pin: Text[6]; Stcd: Text[2]; Ph: Text[10]; Em: Text[50])
    begin
        WritePropertyName('delivery_Information');
        WriteStartObject;

        WritePropertyName('company_Name');
        IF LegName <> '' THEN
            WriteValue(LegName)
        ELSE
            WriteNull;

        WritePropertyName('address1');
        IF Add1 <> '' THEN
            WriteValue(Add1)
        ELSE
            WriteNull;

        WritePropertyName('address2');
        IF Add2 <> '' THEN
            WriteValue(Add2)
        ELSE
            WriteNull;

        WritePropertyName('city');
        IF Loc <> '' THEN
            WriteValue(Loc)
        ELSE
            WriteNull;

        WritePropertyName('pincode');
        IF Pin <> '' THEN
            WriteValue(Pin)
        ELSE
            WriteNull;

        WritePropertyName('state');
        IF Stcd <> '' THEN
            WriteValue(Stcd)
        ELSE
            WriteNull;

        WriteEndObject;
    end;

    local procedure ReadExpDtls()
    var
        SalesInvoiceLine: Record "Sales Invoice Line";
        SalesCrMemoLine: Record "Sales Cr.Memo Line";
        ExpCat: Text[3];
        WithPay: Text[1];
        ShipBNo: Text[16];
        ShipBDt: Text[10];
        Port: Text[10];
        InvForCur: Decimal;
        ForCur: Text[3];
        CntCode: Text[2];
        RefClm: Text[2];
    begin
        RefClm := 'N';
        IF IsInvoice THEN
            WITH SalesInvoiceHeader DO BEGIN
                IF "GST Customer Type" IN
                   ["GST Customer Type"::Export,
                    "GST Customer Type"::"Deemed Export",
                    "GST Customer Type"::"SEZ Unit",
                    "GST Customer Type"::"SEZ Development"]
                THEN BEGIN
                    CASE "GST Customer Type" OF
                        "GST Customer Type"::Export:
                            ExpCat := 'DIR';
                        "GST Customer Type"::"Deemed Export":
                            ExpCat := 'DEM';
                        "GST Customer Type"::"SEZ Unit":
                            ExpCat := 'SEZ';
                        "GST Customer Type"::"SEZ Development":
                            ExpCat := 'SED';
                    END;
                    IF "GST Without Payment of Duty" THEN
                        WithPay := 'N'
                    ELSE
                        WithPay := 'Y';
                    ShipBNo := COPYSTR("Bill Of Export No.", 1, 16);
                    ShipBDt := FORMAT("Bill Of Export Date", 0, '<Day,2>-<Month,2>-<Year4>');
                    Port := "Exit Point";
                    SalesInvoiceLine.SETRANGE("Document No.", "No.");
                    IF SalesInvoiceLine.FINDSET THEN
                        REPEAT

                            InvForCur := InvForCur + SalesInvoiceLine.Amount;
                        UNTIL SalesInvoiceLine.NEXT = 0;
                    ForCur := COPYSTR("Currency Code", 1, 3);
                    CntCode := COPYSTR("Bill-to Country/Region Code", 1, 2);
                    IF "GST Without Payment of Duty" THEN
                        RefClm := 'Y';
                END ELSE
                    EXIT;
            END
        ELSE
            WITH SalesCrMemoHeader DO BEGIN
                IF "GST Customer Type" IN
                   ["GST Customer Type"::Export,
                    "GST Customer Type"::"Deemed Export",
                    "GST Customer Type"::"SEZ Unit",
                    "GST Customer Type"::"SEZ Development"]
                THEN BEGIN
                    CASE "GST Customer Type" OF
                        "GST Customer Type"::Export:
                            ExpCat := 'DIR';
                        "GST Customer Type"::"Deemed Export":
                            ExpCat := 'DEM';
                        "GST Customer Type"::"SEZ Unit":
                            ExpCat := 'SEZ';
                        "GST Customer Type"::"SEZ Development":
                            ExpCat := 'SED';
                    END;
                    IF "GST Without Payment of Duty" THEN
                        WithPay := 'N'
                    ELSE
                        WithPay := 'Y';
                    ShipBNo := COPYSTR("Bill Of Export No.", 1, 16);
                    ShipBDt := FORMAT("Bill Of Export Date", 0, '<Day,2>-<Month,2>-<Year4>');
                    Port := "Exit Point";
                    SalesCrMemoLine.SETRANGE("Document No.", "No.");
                    IF SalesCrMemoLine.FINDSET THEN
                        REPEAT

                            InvForCur := InvForCur + SalesCrMemoLine.Amount;
                        UNTIL SalesCrMemoLine.NEXT = 0;
                    ForCur := COPYSTR("Currency Code", 1, 3);
                    CntCode := COPYSTR("Bill-to Country/Region Code", 1, 2);
                    IF "GST Without Payment of Duty" THEN
                        RefClm := 'Y';
                END ELSE
                    EXIT;
            END;

        WriteExpDtls(ExpCat, WithPay, ShipBNo, ShipBDt, Port, InvForCur, ForCur, CntCode, RefClm);
    end;

    local procedure WriteExpDtls(ExpCat: Text[3]; WithPay: Text[1]; ShipBNo: Text[16]; ShipBDt: Text[10]; Port: Text[10]; InvForCur: Decimal; ForCur: Text[3]; CntCode: Text[2]; RefClm: Text[2])
    begin
        WritePropertyName('export_details');
        WriteStartObject;

        WritePropertyName('shipping_bill_no');
        IF ShipBNo <> '' THEN
            WriteValue(ShipBNo)
        ELSE
            WriteNull;
        WritePropertyName('shipping_bill_date');
        IF ShipBDt <> '' THEN
            WriteValue(ShipBDt)
        ELSE
            WriteNull;

        WritePropertyName('cnt_code');
        IF CntCode <> '' THEN
            WriteValue(CntCode)
        ELSE
            WriteNull;

        WritePropertyName('invoice_currency_code');
        IF ForCur <> '' THEN
            WriteValue(ForCur)
        ELSE
            WriteNull;

        WritePropertyName('port_code');
        IF Port <> '' THEN
            WriteValue(Port)
        ELSE
            WriteNull;


        WritePropertyName('refClm');
        WriteValue(RefClm);


        WriteEndObject;

    end;

    local procedure ReadValDtls()
    var
        AssVal: Decimal;
        CgstVal: Decimal;
        SgstVal: Decimal;
        IgstVal: Decimal;
        CesVal: Decimal;
        StCesVal: Decimal;
        CesNonAdval: Decimal;
        Disc: Decimal;
        OthChrg: Decimal;
        TotInvVal: Decimal;
        TotInvAddCurr: Decimal;
        RoundOff: Decimal;
    begin
        GetGSTVal(AssVal, CgstVal, SgstVal, IgstVal, CesVal, StCesVal, CesNonAdval, Disc, OthChrg, TotInvVal, TotInvAddCurr, RoundOff);
        WriteValDtls(AssVal, CgstVal, SgstVal, IgstVal, CesVal, StCesVal, CesNonAdval, Disc, OthChrg, TotInvVal, TotInvAddCurr, RoundOff);
    end;

    local procedure WriteValDtls(Assval: Decimal; CgstVal: Decimal; SgstVAl: Decimal; IgstVal: Decimal; CesVal: Decimal; StCesVal: Decimal; CesNonAdVal: Decimal; Disc: Decimal; OthChrg: Decimal; TotInvVal: Decimal; TotInvAddCurr: Decimal; RoundOff: Decimal)
    begin
        WritePropertyName('document_Total');
        WriteStartObject;

        WritePropertyName('total_assVal');
        WriteValue(Assval);

        WritePropertyName('cgstvalue');
        WriteValue(CgstVal);

        WritePropertyName('sgstvalue');
        WriteValue(SgstVAl);

        WritePropertyName('igstvalue');
        WriteValue(IgstVal);

        WritePropertyName('cessvalue');
        WriteValue(CesVal);

        WritePropertyName('stateCessValue');
        WriteValue(StCesVal);

        WritePropertyName('Discount');
        WriteValue(Disc);

        WritePropertyName('OthChrg');
        WriteValue(OthChrg);

        WritePropertyName('roundoff');
        WriteValue(RoundOff);

        WritePropertyName('total_Invoice_Value');
        WriteValue(TotInvVal);

        IF TotInvAddCurr <> 0 THEN BEGIN
            WritePropertyName('val_for_cur');
            WriteValue(TotInvAddCurr);
        END;

        WriteEndObject;
    end;

    local procedure ReadItemList()
    var
        SalesInvoiceLine: Record "Sales Invoice Line";
        SalesCrMemoLine: Record "Sales Cr.Memo Line";
        AssAmt: Decimal;
        CgstRt: Decimal;
        SgstRt: Decimal;
        IgstRt: Decimal;
        CesRt: Decimal;
        CesNonAdval: Decimal;
        StateCes: Decimal;
        IsService: Boolean;
        CgstVal: Decimal;
        SgstVal: Decimal;
        IgstVal: Decimal;
        CesVal: Decimal;
        StateCesVal: Decimal;
        LineSlNo: Integer;
        UQC: Code[10];
        UnitofMeasure: Record "Unit of Measure";
        TransferShipmentLine: Record "Transfer Shipment Line";
    begin

        LineSlNo := 0;
        IF IsInvoice THEN BEGIN
            SalesInvoiceLine.SETRANGE("Document No.", DocumentNo);
            SalesInvoiceLine.SetFilter(Type, '<>0');
            SalesInvoiceLine.SetFilter(Quantity, '<>0');
            SalesInvoiceLine.SetRange("System-Created Entry", false);
            if SalesInvoiceLine.IsEmpty() then
                Error('Document %1 has no lines eligible for e-invoicing.', DocumentNo);
            IF SalesInvoiceLine.FINDSET THEN BEGIN
                IF SalesInvoiceLine.COUNT > 1000 THEN
                    ERROR(SalesLinesErr, SalesInvoiceLine.COUNT);
                WritePropertyName('items');
                WriteStartArray;
                REPEAT
                    IF NOT SalesInvoiceLine."System-Created Entry" THEN BEGIN
                        LineSlNo += 1;
                        AssAmt := SalesInvoiceLine.Amount;
                        IF SalesInvoiceLine."Unit of Measure Code" <> '' THEN BEGIN
                            UnitofMeasure.GET(SalesInvoiceLine."Unit of Measure Code");
                            UQC := UnitofMeasure."International Standard Code";
                        END ELSE
                            UQC := 'NOS';

                        IsService := SalesInvoiceLine."GST Group Type" = SalesInvoiceLine."GST Group Type"::Service;

                        GetGSTCompRate(SalesInvoiceLine."Document No.", SalesInvoiceLine."Line No.",
                          CgstRt, SgstRt, IgstRt, CesRt, CesNonAdval, StateCes, CgstVal, SgstVal, IgstVal, CesVal, StateCesVal);
                        WriteItem(
                          FORMAT(LineSlNo), CopyStr(SalesInvoiceLine.Description + SalesInvoiceLine."Description 2", 1, 100),
                          SalesInvoiceLine."HSN/SAC Code", '',
                          SalesInvoiceLine.Quantity, 0,
                          UQC,
                          SalesInvoiceLine."Unit Price",
                          SalesInvoiceLine."Line Amount" + SalesInvoiceLine."Line Discount Amount",
                          SalesInvoiceLine."Line Discount Amount",
                          0,
                          AssAmt, CgstRt, SgstRt, IgstRt, CesRt, CesNonAdval, StateCes,
                          (SalesInvoiceLine.Amount + (CgstVal + SgstVal + IgstVal + CesVal + CesNonAdval + StateCesVal) / CurrExRate),
                          LineSlNo, IsService, CgstVal, SgstVal, IgstVal, CesVal, StateCesVal);
                    END;
                UNTIL SalesInvoiceLine.NEXT = 0;
                WriteEndArray;
            END;
        END ELSE BEGIN
            SalesCrMemoLine.SETRANGE("Document No.", DocumentNo);
            SalesCrMemoLine.SETFILTER(Type, '<>%1', SalesCrMemoLine.Type::" ");
            SalesCrMemoLine.SetFilter(Quantity, '<>0');
            SalesCrMemoLine.SetRange("System-Created Entry", false);
            if SalesCrMemoLine.IsEmpty() then
                Error('Document %1 has no lines eligible for e-invoicing.', DocumentNo);
            IF SalesCrMemoLine.FIND('-') THEN BEGIN
                IF SalesCrMemoLine.COUNT > 1000 THEN
                    ERROR(SalesLinesErr, SalesCrMemoLine.COUNT);
                WritePropertyName('items');
                WriteStartArray;
                REPEAT
                    IF NOT SalesCrMemoLine."System-Created Entry" THEN BEGIN
                        LineSlNo += 1;
                        AssAmt := SalesCrMemoLine.Amount;

                        IF SalesCrMemoLine."Unit of Measure Code" <> '' THEN BEGIN
                            UnitofMeasure.GET(SalesCrMemoLine."Unit of Measure Code");
                            UQC := UnitofMeasure."International Standard Code";
                        END ELSE
                            UQC := 'NOS';

                        IsService := SalesCrMemoLine."GST Group Type" = SalesCrMemoLine."GST Group Type"::Service;

                        GetGSTCompRate(SalesCrMemoLine."Document No.", SalesCrMemoLine."Line No.",
                          CgstRt, SgstRt, IgstRt, CesRt, CesNonAdval, StateCes, CgstVal, SgstVal, IgstVal, CesVal, StateCesVal);
                        WriteItem(
                          FORMAT(LineSlNo), CopyStr(SalesCrMemoLine.Description + SalesCrMemoLine."Description 2", 1, 100),
                          SalesCrMemoLine."HSN/SAC Code", '',
                          SalesCrMemoLine.Quantity, 0,
                          UQC,
                          SalesCrMemoLine."Unit Price",
                          SalesCrMemoLine."Line Amount" + SalesCrMemoLine."Line Discount Amount",
                          SalesCrMemoLine."Line Discount Amount",
                          0,
                          AssAmt, CgstRt, SgstRt, IgstRt, CesRt, CesNonAdval, StateCes,
                          (SalesCrMemoLine.Amount + (CgstVal + SgstVal + IgstVal + CesVal + CesNonAdval + StateCesVal) / CurrExRate),
                          LineSlNo, IsService, CgstVal, SgstVal, IgstVal, CesVal, StateCesVal);
                    END;
                UNTIL SalesCrMemoLine.NEXT = 0;
                WriteEndArray;
            END;
        END;
    end;

    local procedure WriteItem(PrdNm: Text[100]; PrdDesc: Text[100]; HsnCd: Text[8]; Barcde: Text[30]; Qty: Decimal; FreeQty: Decimal; Unit: Text[3]; UnitPrice: Decimal; TotAmt: Decimal; Discount: Decimal; OthChrg: Decimal; AssAmt: Decimal; CgstRt: Decimal; SgstRt: Decimal; IgstRt: Decimal; CesRt: Decimal; CesNonAdval: Decimal; StateCes: Decimal; TotItemVal: Decimal; SILineNo: Integer; IsServ: Boolean; CgstVal: Decimal; SgstVal: Decimal; IgstVal: Decimal; CesVal: Decimal; StateCesVal: Decimal)
    var
        ValueEntry: Record "Value Entry";
        ItemLedgerEntry: Record "Item Ledger Entry";
        ValueEntryRelation: Record "Value Entry Relation";
        ItemTrackingManagement: Codeunit "Item Tracking Management";
        InvoiceRowID: Text[250];
        SerialNumber: Text[30];
        LotNumber: Text[30];
        ExpDate: Date;
        WtDate: Date;
    begin
        WriteStartObject;

        WritePropertyName('slno');
        IF PrdNm <> '' THEN
            WriteValue(PrdNm)
        ELSE
            WriteNull;

        WritePropertyName('item_Description');
        IF PrdDesc <> '' THEN
            WriteValue(PrdDesc)
        ELSE
            WriteNull;

        WritePropertyName('service');
        IF IsServ THEN
            WriteValue('Y')
        ELSE
            WriteValue('N');

        WritePropertyName('hsn_code');
        IF HsnCd <> '' THEN
            WriteValue(HsnCd)
        ELSE
            WriteNull;

        WritePropertyName('barcode');
        IF Barcde <> '' THEN
            WriteValue(Barcde)
        ELSE
            WriteNull;

        WritePropertyName('quantity');
        WriteValue(Qty);

        WritePropertyName('freeQty');
        WriteValue(FreeQty);

        WritePropertyName('uqc');
        IF Unit <> '' THEN
            WriteValue(Unit)
        ELSE
            WriteNull;

        WritePropertyName('rate');
        WriteValue(ROUND(UnitPrice * CurrExRate, 0.01));

        WritePropertyName('grossAmount');
        WriteValue(ROUND(TotAmt * CurrExRate, 0.01));

        WritePropertyName('discountAmount');
        WriteValue(ROUND(Discount * CurrExRate, 0.01));

        WritePropertyName('preTaxAmount');
        WriteValue(ROUND(ROUND(TotAmt - Discount, 0.01) * CurrExRate, 0.01));

        WritePropertyName('assesseebleValue');
        WriteValue(ROUND(AssAmt * CurrExRate, 0.01));

        WritePropertyName('igst_rt');
        WriteValue(IgstRt);

        WritePropertyName('cgst_rt');
        WriteValue(CgstRt);

        WritePropertyName('sgst_rt');
        WriteValue(SgstRt);

        WritePropertyName('iamt');
        WriteValue(IgstVal);

        WritePropertyName('camt');
        WriteValue(CgstVal);

        WritePropertyName('samt');
        WriteValue(SgstVal);

        WritePropertyName('cess_rt');
        WriteValue(CesRt);

        WritePropertyName('csamt');
        WriteValue(CesVal);

        WritePropertyName('cessnonadval');
        WriteValue(CesNonAdval);

        WritePropertyName('state_cess');
        WriteValue(StateCes);

        WritePropertyName('stateCessAmt');
        WriteValue(StateCesVal);

        WritePropertyName('stateCesNonAdvlAmt');
        WriteValue(0);

        WritePropertyName('otherCharges');
        WriteValue(ROUND(OthChrg * CurrExRate, 0.01));

        WritePropertyName('itemTotal');
        WriteValue(ROUND(TotItemVal * CurrExRate, 0.01));

        WritePropertyName('origin_Country');
        WriteValue('');

        WriteEndObject;
    end;

    local procedure GetRefInvNo(DocNo: Code[20]) RefInvNo: Code[20]
    var
        ReferenceInvoiceNo: Record "Reference Invoice No.";
    begin
        ReferenceInvoiceNo.SETRANGE("Document No.", DocNo);
        IF ReferenceInvoiceNo.FINDFIRST THEN
            RefInvNo := ReferenceInvoiceNo."Reference Invoice Nos."
        ELSE
            RefInvNo := '';
    end;

    local procedure GetGSTCompRate(DocNo: Code[20]; LineNo: Integer; var CgstRt: Decimal; var SgstRt: Decimal; var IgstRt: Decimal; var CesRt: Decimal; var CesNonAdval: Decimal; var StateCes: Decimal; var CgstVal: Decimal; var SgstVal: Decimal; var IgstVal: Decimal; var CesVal: Decimal; var StateCesVal: Decimal)
    var
        DetailedGSTLedgerEntry: Record "Detailed GST Ledger Entry";
    begin
        CLEAR(CgstRt);
        CLEAR(SgstRt);
        CLEAR(IgstRt);
        CLEAR(CesRt);
        CLEAR(CesNonAdval);
        CLEAR(StateCes);
        CLEAR(CgstVal);
        CLEAR(SgstVal);
        CLEAR(IgstVal);
        CLEAR(CesVal);
        CLEAR(StateCesVal);

        DetailedGSTLedgerEntry.SetRange("Transaction Type", DetailedGSTLedgerEntry."Transaction Type"::Sales);
        if IsInvoice then
            DetailedGSTLedgerEntry.SetRange("Document Type", DetailedGSTLedgerEntry."Document Type"::Invoice)
        else
            DetailedGSTLedgerEntry.SetRange("Document Type", DetailedGSTLedgerEntry."Document Type"::"Credit Memo");
        DetailedGSTLedgerEntry.SetRange("Document No.", DocNo);
        DetailedGSTLedgerEntry.SETRANGE("Document Line No.", LineNo);

        DetailedGSTLedgerEntry.SETRANGE("GST Component Code", 'CGST');
        IF DetailedGSTLedgerEntry.FINDFIRST THEN BEGIN
            CgstRt := DetailedGSTLedgerEntry."GST %";
            CgstVal := 0;
            REPEAT
                CgstVal := CgstVal + ABS(DetailedGSTLedgerEntry."GST Amount");
            UNTIL DetailedGSTLedgerEntry.NEXT = 0;
        END ELSE BEGIN
            CgstRt := 0;
            CgstVal := 0;
        END;

        DetailedGSTLedgerEntry.SETRANGE("GST Component Code", 'SGST');
        IF DetailedGSTLedgerEntry.FINDFIRST THEN BEGIN
            SgstRt := DetailedGSTLedgerEntry."GST %";
            SgstVal := 0;
            REPEAT
                SgstVal := SgstVal + ABS(DetailedGSTLedgerEntry."GST Amount");
            UNTIL DetailedGSTLedgerEntry.NEXT = 0;
        END ELSE BEGIN
            SgstRt := 0;
            SgstVal := 0;
        END;

        DetailedGSTLedgerEntry.SETRANGE("GST Component Code", 'IGST');
        IF DetailedGSTLedgerEntry.FINDFIRST THEN BEGIN
            IgstRt := DetailedGSTLedgerEntry."GST %";
            IgstVal := 0;
            REPEAT
                IgstVal := IgstVal + ABS(DetailedGSTLedgerEntry."GST Amount");
            UNTIL DetailedGSTLedgerEntry.NEXT = 0;
        END ELSE BEGIN
            IgstRt := 0;
            IgstVal := 0;
        END;

        CesRt := 0;
        CesNonAdval := 0;
        DetailedGSTLedgerEntry.SETRANGE("GST Component Code", 'CESS');
        IF DetailedGSTLedgerEntry.FINDFIRST THEN
            IF DetailedGSTLedgerEntry."GST %" > 0 THEN BEGIN
                CesRt := DetailedGSTLedgerEntry."GST %";
                CesVal := ABS(DetailedGSTLedgerEntry."GST Amount");
            END ELSE
                CesNonAdval := ABS(DetailedGSTLedgerEntry."GST Amount");

        DetailedGSTLedgerEntry.SETRANGE("GST Component Code", 'INTERCESS');
        IF DetailedGSTLedgerEntry.FINDFIRST THEN BEGIN
            CesRt := DetailedGSTLedgerEntry."GST %";
            CesVal := ABS(DetailedGSTLedgerEntry."GST Amount");
        END;

        StateCes := 0;
        StateCesVal := 0;

        DetailedGSTLedgerEntry.SETRANGE("GST Component Code");
        IF DetailedGSTLedgerEntry.FINDSET THEN
            REPEAT
                IF NOT (DetailedGSTLedgerEntry."GST Component Code" IN ['CGST', 'SGST', 'IGST', 'CESS', 'INTERCESS'])
                THEN
                    StateCes := DetailedGSTLedgerEntry."GST %";
            UNTIL DetailedGSTLedgerEntry.NEXT = 0;
    end;

    local procedure GetGSTVal(var AssVal: Decimal; var CgstVal: Decimal; var SgstVal: Decimal; var IgstVal: Decimal; var CesVal: Decimal; var StCesVal: Decimal; var CesNonAdval: Decimal; var Disc: Decimal; var OthChrg: Decimal; var TotInvVal: Decimal; var TotInvAddCurr: Decimal; var RoundOff: Decimal)
    var
        SalesInvoiceLine: Record "Sales Invoice Line";
        SalesCrMemoLine: Record "Sales Cr.Memo Line";
        TransferShipmentLine: Record "Transfer Shipment Line";
        GSTLedgerEntry: Record "GST Ledger Entry";
        DetailedGSTLedgerEntry: Record "Detailed GST Ledger Entry";
        CurrExchRate: Record "Currency Exchange Rate";
        CustLedgerEntry: Record "Cust. Ledger Entry";
        TotGSTAmt: Decimal;
    begin
        CLEAR(AssVal);
        CLEAR(CgstVal);
        CLEAR(SgstVal);
        CLEAR(IgstVal);
        CLEAR(CesVal);
        CLEAR(StCesVal);
        CLEAR(CesNonAdval);
        CLEAR(Disc);
        CLEAR(OthChrg);
        CLEAR(TotInvVal);
        CLEAR(TotInvAddCurr);
        CLEAR(RoundOff);

        IF IsInvoice THEN
            GSTLedgerEntry.SETRANGE("Document Type", GSTLedgerEntry."Document Type"::Invoice)
        ELSE
            GSTLedgerEntry.SETRANGE("Document Type", GSTLedgerEntry."Document Type"::"Credit Memo");

        GSTLedgerEntry.SetRange("Transaction Type", GSTLedgerEntry."Transaction Type"::Sales);
        GSTLedgerEntry.SetRange("Document No.", DocumentNo);

        GSTLedgerEntry.SETRANGE("GST Component Code", 'CGST');
        IF GSTLedgerEntry.FINDSET THEN BEGIN
            REPEAT
                CgstVal += ABS(GSTLedgerEntry."GST Amount");
            UNTIL GSTLedgerEntry.NEXT = 0;
        END ELSE
            CgstVal := 0;

        GSTLedgerEntry.SETRANGE("GST Component Code", 'SGST');
        IF GSTLedgerEntry.FINDSET THEN BEGIN
            REPEAT
                SgstVal += ABS(GSTLedgerEntry."GST Amount")
            UNTIL GSTLedgerEntry.NEXT = 0;
        END ELSE
            SgstVal := 0;

        GSTLedgerEntry.SETRANGE("GST Component Code", 'IGST');
        IF GSTLedgerEntry.FINDSET THEN BEGIN
            REPEAT
                IgstVal += ABS(GSTLedgerEntry."GST Amount")
            UNTIL GSTLedgerEntry.NEXT = 0;
        END ELSE
            IgstVal := 0;

        CesVal := 0;
        CesNonAdval := 0;

        GSTLedgerEntry.SETRANGE("GST Component Code", 'INTERCESS');
        IF GSTLedgerEntry.FINDSET THEN
            REPEAT
                CesVal += ABS(GSTLedgerEntry."GST Amount")
            UNTIL GSTLedgerEntry.NEXT = 0;

        DetailedGSTLedgerEntry.SetRange("Transaction Type", DetailedGSTLedgerEntry."Transaction Type"::Sales);
        if IsInvoice then
            DetailedGSTLedgerEntry.SetRange("Document Type", DetailedGSTLedgerEntry."Document Type"::Invoice)
        else
            DetailedGSTLedgerEntry.SetRange("Document Type", DetailedGSTLedgerEntry."Document Type"::"Credit Memo");
        DetailedGSTLedgerEntry.SetRange("Document No.", DocumentNo);
        DetailedGSTLedgerEntry.SETRANGE("GST Component Code", 'CESS');
        IF DetailedGSTLedgerEntry.FINDFIRST THEN
            REPEAT
                IF DetailedGSTLedgerEntry."GST %" > 0 THEN
                    CesVal += ABS(DetailedGSTLedgerEntry."GST Amount")
                ELSE
                    CesNonAdval += ABS(DetailedGSTLedgerEntry."GST Amount");
            UNTIL GSTLedgerEntry.NEXT = 0;

        GSTLedgerEntry.SETFILTER("GST Component Code", '<>CGST&<>SGST&<>IGST&<>CESS&<>INTERCESS');
        IF GSTLedgerEntry.FINDSET THEN BEGIN
            REPEAT
                StCesVal += ABS(GSTLedgerEntry."GST Amount");
            UNTIL GSTLedgerEntry.NEXT = 0;
        END;

        RoundOff := 0;
        IF IsInvoice THEN BEGIN
            SalesInvoiceLine.SETRANGE("Document No.", DocumentNo);
            IF SalesInvoiceLine.FINDSET THEN BEGIN
                REPEAT
                    IF SalesInvoiceLine."System-Created Entry" THEN
                        RoundOff += SalesInvoiceLine.Amount
                    ELSE BEGIN
                        AssVal += SalesInvoiceLine.Amount;


                    END;

                UNTIL SalesInvoiceLine.NEXT = 0;
            END;
            TotGSTAmt := (CgstVal + SgstVal + IgstVal + CesVal + CesNonAdval + StCesVal) / CurrExRate;
            TotInvAddCurr := AssVal + TotGSTAmt + OthChrg - Disc + RoundOff;

            AssVal := ROUND(
                CurrExchRate.ExchangeAmtFCYToLCY(
                  SalesInvoiceHeader."Posting Date", SalesInvoiceHeader."Currency Code", AssVal, SalesInvoiceHeader."Currency Factor"), 0.01, '=');
            TotGSTAmt := ROUND(
                CurrExchRate.ExchangeAmtFCYToLCY(
                  SalesInvoiceHeader."Posting Date", SalesInvoiceHeader."Currency Code", TotGSTAmt, SalesInvoiceHeader."Currency Factor"), 0.01, '=');
            Disc := ROUND(
                CurrExchRate.ExchangeAmtFCYToLCY(
                  SalesInvoiceHeader."Posting Date", SalesInvoiceHeader."Currency Code", Disc, SalesInvoiceHeader."Currency Factor"), 0.01, '=');

            RoundOff := ROUND(
                CurrExchRate.ExchangeAmtFCYToLCY(
                  SalesInvoiceHeader."Posting Date", SalesInvoiceHeader."Currency Code", RoundOff, SalesInvoiceHeader."Currency Factor"), 0.01, '=');

            TotInvVal := AssVal + TotGSTAmt + OthChrg - Disc + RoundOff;
        END ELSE BEGIN
            SalesCrMemoLine.SETRANGE("Document No.", DocumentNo);
            IF SalesCrMemoLine.FINDSET THEN BEGIN
                REPEAT
                    IF SalesCrMemoLine."System-Created Entry" THEN
                        RoundOff += SalesCrMemoLine.Amount
                    ELSE BEGIN
                        AssVal += SalesCrMemoLine.Amount;


                    END;

                UNTIL SalesCrMemoLine.NEXT = 0;
            END;
            TotGSTAmt := (CgstVal + SgstVal + IgstVal + CesVal + CesNonAdval + StCesVal) / CurrExRate;
            TotInvAddCurr := AssVal + TotGSTAmt + OthChrg - Disc + RoundOff;

            AssVal := ROUND(
                CurrExchRate.ExchangeAmtFCYToLCY(
                  SalesCrMemoHeader."Posting Date", SalesCrMemoHeader."Currency Code", AssVal, SalesCrMemoHeader."Currency Factor"), 0.01, '=');
            TotGSTAmt := ROUND(
                CurrExchRate.ExchangeAmtFCYToLCY(
                  SalesCrMemoHeader."Posting Date", SalesCrMemoHeader."Currency Code", TotGSTAmt, SalesCrMemoHeader."Currency Factor"), 0.01, '=');
            Disc := ROUND(
                CurrExchRate.ExchangeAmtFCYToLCY(
                  SalesCrMemoHeader."Posting Date", SalesCrMemoHeader."Currency Code", Disc, SalesCrMemoHeader."Currency Factor"), 0.01, '=');

            RoundOff := ROUND(
                CurrExchRate.ExchangeAmtFCYToLCY(
                  SalesCrMemoHeader."Posting Date", SalesCrMemoHeader."Currency Code", RoundOff, SalesCrMemoHeader."Currency Factor"), 0.01, '=');

            TotInvVal := AssVal + TotGSTAmt + OthChrg - Disc + RoundOff;
        END;
    end;

    local procedure SendForGeneration(var Log: Record "E3 e-Invoice Log"; RequestText: Text): Boolean
    var
        Client: HttpClient;
        Content: HttpContent;
        Headers: HttpHeaders;
        Response: HttpResponseMessage;
        Base64: Codeunit "Base64 Convert";
        ResponseText: Text;
        Reply: JsonObject;
        ResponseToken: JsonToken;
        Details: JsonObject;
        Info: JsonToken;
        Entry: JsonToken;
        Duplicate: JsonObject;
        Output: OutStream;
        Authorization: SecretText;
        ProviderError: Text;
        HasJsonResponse: Boolean;
    begin
        Authorization := SecretStrSubstNo('Basic %1', Base64.ToBase64(EInvoiceConnectionSetup."User ID" + ':' + EInvoiceConnectionSetup.Password));
        Client.DefaultRequestHeaders().Add('Authorization', Authorization);
        Content.WriteFrom(RequestText);
        Content.GetHeaders(Headers);
        Headers.Remove('Content-Type');
        Headers.Add('Content-Type', 'application/json');
        if Client.Post(EInvoiceConnectionSetup."Generate E-Invoice API", Content, Response) then begin
            Response.Content().ReadAs(ResponseText);
            HasJsonResponse := ResponseToken.ReadFrom(ResponseText);
            if HasJsonResponse and TryReadResponseObject(ResponseToken, Reply) then begin
                Details := ReadObject(Reply, 'RESPONSE');
                if Details.Contains('Data') then
                    Details := ReadObject(Details, 'Data')
                else
                    if not Reply.Contains('RESPONSE') then
                        Details := ReadObject(Reply, 'Data');
                if (ReadText(Details, 'Irn') = '') and (ReadText(Reply, 'Irn') <> '') then
                    Details := Reply;
                if Response.IsSuccessStatusCode() and ((UpperCase(ReadText(Reply, 'STATUS')) = 'SUCCESS') or ((not Reply.Contains('STATUS')) and (ReadText(Details, 'Irn') <> ''))) then
                    StoreIRN(Log, Details)
                else
                    if Details.Get('InfoDtls', Info) and Info.IsArray() then
                        foreach Entry in Info.AsArray() do
                            if Entry.IsObject() then begin
                                Duplicate := Entry.AsObject();
                                if ReadText(Duplicate, 'InfCd') = 'DUPIRN' then
                                    StoreIRN(Log, ReadObject(Duplicate, 'Desc'));
                            end;
            end;
            if (Log.IRN = '') and HasJsonResponse then begin
                ProviderError := ReadProviderError(ResponseToken);
                if (ProviderError = '') and ResponseToken.IsArray() then
                    ProviderError := StrSubstNo('The provider returned a JSON array (HTTP %1). Expected an object with STATUS and RESPONSE.', Response.HttpStatusCode());
                Log."Error Message" := CopyStr(ProviderError, 1, MaxStrLen(Log."Error Message"));
            end;
            if (Log.IRN = '') and (Log."Error Message" = '') then
                Log."Error Message" := CopyStr(StrSubstNo('The provider returned HTTP %1 without an IRN.', Response.HttpStatusCode()), 1, MaxStrLen(Log."Error Message"));
        end else
            Log."Error Message" := 'Could not connect to the e-invoice provider.';

        if EInvoiceConnectionSetup."Save Request" then begin
            Log."Request Payload".CreateOutStream(Output, TextEncoding::UTF8);
            Output.WriteText(RequestText);
            Clear(Output);
            Log."Response Payload".CreateOutStream(Output, TextEncoding::UTF8);
            Output.WriteText(ResponseText);
        end;
        if Log.IRN <> '' then begin
            if not RenderQRCodeImage(Log) then
                Log."Error Message" := 'IRN received. The signed QR image could not be created.';
            if IsInvoice then
                UpdatePostedInvoiceEInvoice(Log)
            else begin
                SalesCrMemoHeader."IRN Hash" := CopyStr(Log.IRN, 1, MaxStrLen(SalesCrMemoHeader."IRN Hash"));
                SalesCrMemoHeader.Modify();
            end;
        end;
        Log.Modify();
        exit(Log.IRN <> '');
    end;

    local procedure TryReadResponseObject(Token: JsonToken; var Result: JsonObject): Boolean
    var
        Entries: JsonArray;
        Entry: JsonToken;
    begin
        if Token.IsObject() then begin
            Result := Token.AsObject();
            exit(true);
        end;
        if not Token.IsArray() then
            exit(false);

        Entries := Token.AsArray();
        if Entries.Count() <> 1 then
            exit(false);
        if not Entries.Get(0, Entry) then
            exit(false);
        if not Entry.IsObject() then
            exit(false);

        Result := Entry.AsObject();
        exit(true);
    end;

    local procedure ReadProviderError(Token: JsonToken): Text
    var
        ErrorObject: JsonObject;
        Child: JsonToken;
        Entry: JsonToken;
        ErrorFields: List of [Text];
        FieldName: Text;
        MessageText: Text;
    begin
        if Token.IsArray() then begin
            foreach Entry in Token.AsArray() do begin
                MessageText := ReadProviderError(Entry);
                if MessageText <> '' then
                    exit(MessageText);
            end;
            exit('');
        end;
        if Token.IsValue() then begin
            if not Token.AsValue().IsNull() then
                exit(Token.AsValue().AsText());
            exit('');
        end;
        if not Token.IsObject() then
            exit('');

        ErrorObject := Token.AsObject();
        ErrorFields.Add('RESPONSE');
        ErrorFields.Add('ErrorMessage');
        ErrorFields.Add('ErrorDetails');
        ErrorFields.Add('Message');
        ErrorFields.Add('message');
        ErrorFields.Add('error');
        foreach FieldName in ErrorFields do
            if ErrorObject.Get(FieldName, Child) then begin
                MessageText := ReadProviderError(Child);
                if MessageText <> '' then
                    exit(MessageText);
            end;
    end;

    local procedure UpdatePostedInvoiceEInvoice(var Log: Record "E3 e-Invoice Log")
    var
        ImageInput: InStream;
        ImageOutput: OutStream;
    begin
        SalesInvoiceHeader."IRN Hash" := CopyStr(Log.IRN, 1, MaxStrLen(SalesInvoiceHeader."IRN Hash"));
        if Log."QR Code".HasValue() then begin
            Log."QR Code".CreateInStream(ImageInput);
            SalesInvoiceHeader."QR Code".CreateOutStream(ImageOutput);
            CopyStream(ImageOutput, ImageInput);
            Clear(ImageOutput);
        end;
        SalesInvoiceHeader.Modify(false);
    end;

    procedure CreatePostedInvoiceQRImage(InvoiceNo: Code[20])
    var
        Log: Record "E3 e-Invoice Log";
    begin
        SalesInvoiceHeader.LockTable();
        SalesInvoiceHeader.Get(InvoiceNo);
        Log.LockTable();
        Log.SetRange("Document Type", Log."Document Type"::Invoice);
        Log.SetRange("Document No.", InvoiceNo);
        Log.SetRange("IRN Status", Log."IRN Status"::Generated);
        if not Log.FindLast() then
            Error('There is no generated e-invoice for posted sales invoice %1.', InvoiceNo);
        if (SalesInvoiceHeader."IRN Hash" <> '') and (SalesInvoiceHeader."IRN Hash" <> Log.IRN) then
            Error('The posted invoice IRN differs from the IRN in the Sterling e-invoice log.');

        Log.CalcFields("QR Code", "Signed QR Code");
        if not Log."QR Code".HasValue() then begin
            if not RenderQRCodeImage(Log) then
                Error('Could not create the QR image for invoice %1. Check that the provider returned a signed QR code.', InvoiceNo);
            Clear(Log."Error Message");
            Log.Modify();
        end;
        UpdatePostedInvoiceEInvoice(Log);
    end;

    local procedure RenderQRCodeImage(var Log: Record "E3 e-Invoice Log"): Boolean
    var
        ImageBlob: Codeunit "Temp Blob";
        SignedQRStream: InStream;
        ImageStream: InStream;
        ImageOutput: OutStream;
        SignedQR: Text;
    begin
        if not Log."Signed QR Code".HasValue() then
            exit(false);
        Log."Signed QR Code".CreateInStream(SignedQRStream, TextEncoding::UTF8);
        SignedQRStream.ReadText(SignedQR);
        if SignedQR = '' then
            exit(false);
        if not TryEncodeQRCode(SignedQR, ImageBlob) then begin
            ClearLastError();
            exit(false);
        end;
        if not ImageBlob.HasValue() then
            exit(false);

        ImageBlob.CreateInStream(ImageStream);
        Log."QR Code".CreateOutStream(ImageOutput);
        CopyStream(ImageOutput, ImageStream);
        Clear(ImageOutput);
        exit(Log."QR Code".HasValue());
    end;

    [TryFunction]
    local procedure TryEncodeQRCode(SignedQR: Text; var ImageBlob: Codeunit "Temp Blob")
    var
        BarcodeProvider: Interface "Barcode Image Provider 2D";
    begin
        BarcodeProvider := Enum::"Barcode Image Provider 2D"::Dynamics2D;
        ImageBlob := BarcodeProvider.EncodeImage(SignedQR, Enum::"Barcode Symbology 2D"::"QR-Code");
    end;

    local procedure StoreIRN(var Log: Record "E3 e-Invoice Log"; Details: JsonObject)
    var
        Output: OutStream;
        SignedInvoice: JsonToken;
        SignedInvoiceObject: JsonObject;
        SignedInvoiceText: Text;
    begin
        Log.IRN := CopyStr(ReadText(Details, 'Irn'), 1, MaxStrLen(Log.IRN));
        if Log.IRN = '' then
            exit;
        Log."IRN Status" := Log."IRN Status"::Generated;
        Log."Acknowledgment Number" := CopyStr(ReadText(Details, 'AckNo'), 1, MaxStrLen(Log."Acknowledgment Number"));
        //Log."Acknowledgment Date" := CopyStr(ReadText(Details, 'AckDt'), 1, MaxStrLen(Log."Acknowledgment Date"));
        if not Evaluate(Log."Acknowledgment Date", ConvertStr(ReadText(Details, 'AckDt'), ' ', 'T'), 9) then Log."Acknowledgment Date" := 0DT;
        Log."Signed QR Code".CreateOutStream(Output, TextEncoding::UTF8);
        Output.WriteText(ReadText(Details, 'SignedQRCode'));
        Clear(Output);
        Log."Signed Invoice".CreateOutStream(Output, TextEncoding::UTF8);
        if Details.Get('SignedInvoice', SignedInvoice) and SignedInvoice.IsObject() then begin
            SignedInvoiceObject := SignedInvoice.AsObject();
            SignedInvoiceObject.WriteTo(SignedInvoiceText);
            Output.WriteText(SignedInvoiceText);
        end else
            Output.WriteText(ReadText(Details, 'SignedInvoice'));
    end;

    local procedure ReadObject(Parent: JsonObject; Name: Text): JsonObject
    var
        Token: JsonToken;
        ResponseObject: JsonObject;
    begin
        if Parent.Get(Name, Token) then
            if TryReadResponseObject(Token, ResponseObject) then
                exit(ResponseObject);
        Clear(ResponseObject);
        exit(ResponseObject);
    end;

    local procedure ReadText(Parent: JsonObject; Name: Text): Text
    var
        Token: JsonToken;
    begin
        if Parent.Get(Name, Token) and Token.IsValue() then
            if not Token.AsValue().IsNull() then
                exit(Token.AsValue().AsText());
    end;

    local procedure WriteStartObject()
    begin
        Depth += 1;
        Clear(Objects[Depth]);
        IsArray[Depth] := false;
    end;

    local procedure WriteStartArray()
    begin
        Depth += 1;
        Clear(Arrays[Depth]);
        IsArray[Depth] := true;
    end;

    local procedure WriteEndObject()
    var
        Value: JsonObject;
    begin
        Value := Objects[Depth];
        Depth -= 1;
        if Depth = 0 then
            Payload := Value
        else
            AddValue(Value.AsToken());
    end;

    local procedure WriteEndArray()
    var
        Value: JsonArray;
    begin
        Value := Arrays[Depth];
        Depth -= 1;
        AddValue(Value.AsToken());
    end;

    local procedure WritePropertyName(Name: Text)
    begin
        PropertyNames[Depth] := Name;
    end;

    local procedure WriteValue(Value: Text)
    var
        Json: JsonValue;
    begin
        Json.SetValue(Value);
        AddValue(Json.AsToken());
    end;

    local procedure WriteValue(Value: Decimal)
    var
        Json: JsonValue;
    begin
        Json.SetValue(Value);
        AddValue(Json.AsToken());
    end;

    local procedure WriteNull()
    var
        Json: JsonValue;
    begin
        Json.SetValueToNull();
        AddValue(Json.AsToken());
    end;

    local procedure AddValue(Token: JsonToken)
    begin
        if IsArray[Depth] then
            Arrays[Depth].Add(Token)
        else
            Objects[Depth].Add(PropertyNames[Depth], Token);
    end;

}
