report 50064 "Sales Invoice - GST"
{
    DefaultLayout = RDLC;
    RDLCLayout = './src/reports/Rpt50064.SalesInvoiceGST.rdl';
    PreviewMode = PrintLayout;

    dataset
    {
        dataitem("Sales Invoice Header"; "Sales Invoice Header")
        {
            CalcFields = "Amount Including VAT";
            DataItemTableView = SORTING("No.");
            RequestFilterFields = "No.", "Posting Date";
            column(cmpny_name; rec_company.Name)
            {
            }
            column(cmpny_address; rec_company.Address)
            {
            }
            column(cmpny_city; rec_company.City)
            {
            }
            column(cmpny_postcode; rec_company."Post Code")
            {
            }
            column(cmpny_phnno; rec_location."Phone No.")
            {
            }
            column(cmpny_panno; rec_company."P.A.N. No.")
            {
            }
            column(Comp_Picture; rec_company.Picture)
            {
            }
            column(loc_postcode; rec_location."Post Code")
            {
            }
            column(loc_addrs2; rec_location."Address 2")
            {
            }
            column(loc_city; rec_location.City)
            {
            }
            column(loc_country; rec_location.County)
            {
            }
            column(loc_telexno; rec_location."Phone No.")
            {
            }
            column(loc_addrs; rec_location.Address)
            {
            }
            column(loc_gstno; rec_location."GST Registration No.")
            {
            }
            column(loc_name; rec_location.Name)
            {
            }
            column(invoiceNo; "Sales Invoice Header"."No.")
            {
            }
            column(postingDate; FORMAT("Sales Invoice Header"."Posting Date", 0, '<Day,2>-<Month,2>-<Year4>'))
            {
            }
            column(pono; "Sales Invoice Header"."External Document No.")
            {
            }
            column(documentdate; "Sales Invoice Header"."Document Date")
            {
            }
            column(VEC_NO; "Sales Invoice Header"."Vehicle No.")
            {
            }
            column(TIMEOFREMOVAL; "Sales Invoice Header"."Time of Removal")
            {
            }
            column(salesordr_no; "Sales Invoice Header"."Order No.")
            {
            }
            column(PAYMENTTERMS; "Sales Invoice Header"."Payment Terms Code")
            {
            }
            column(ShiptoCode_SalesInvoiceHeader; "Sales Invoice Header"."Ship-to Code")
            {
            }
            column(ShiptoContact_SalesInvoiceHeader; "Sales Invoice Header"."Ship-to Contact")
            {
            }
            column(ShiptoCity_SalesInvoiceHeader; "Sales Invoice Header"."Ship-to City")
            {
            }
            column(ShiptoAddress2_SalesInvoiceHeader; "Sales Invoice Header"."Ship-to Address 2")
            {
            }
            column(ShiptoAddress_SalesInvoiceHeader; "Sales Invoice Header"."Ship-to Address")
            {
            }
            column(ShiptoName_SalesInvoiceHeader; "Sales Invoice Header"."Ship-to Name")
            {
            }
            column(ShipToPostCode; "Sales Invoice Header"."Ship-to Post Code")
            {
            }
            column(picture; rec_company.Picture)
            {
            }
            column(cust_statecode; Var_StateDescription)
            {
            }
            column(cust_gstin; rec_customer."GST Registration No.")
            {
            }
            column(cust_name; rec_customer.Name)
            {
            }
            column(cust_Adrs; rec_customer.Address)
            {
            }
            column(cust_address2; rec_customer."Address 2")
            {
            }
            column(cust_city; rec_customer.City)
            {
            }
            column(cust_postcode; rec_customer."Post Code")
            {
            }
            column(statedesc; var_statedesc)
            {
            }
            column(cust_phonenum; rec_customer."Phone No.")
            {
            }
            column(ShiptoCode; VShipToState)
            {
            }
            column(ShipRegNo; Var_Statecode)
            {
            }
            column(RoundOff; VRoundOff)
            {
            }
            column(GrossAmount; InvoiceTotal)
            {
            }
            column(ExternalDocNo; "Sales Invoice Header"."External Document No.")
            {
            }
            column(SalesPersonName; VSalesPersonName)
            {
            }
            column(NoofBags; '')
            {
            }
            column(NoofBoxs; '')
            {
            }
            column(CustPhneNo; CustPhoneNo)
            {
            }
            column(TaxIsPayableonRevCharge; FORMAT(VarTaxRev))
            {
            }
            column(ModeofTransport; "Sales Invoice Header"."Mode of Transport")
            {
            }
            column(VehicleNo; "Sales Invoice Header"."Vehicle No.")
            {
            }
            column(DatenTimeofsupply; "Sales Invoice Header"."Posting Date")
            {
            }
            column(Logo; rec_company.Picture)
            {
            }
            column(EmailWeb; rec_company."E-Mail" + ', ' + rec_company."Home Page")
            {
            }
            column(Amtinwords; AmountInWords[1])
            {
            }
            column(ShiptoVGSTRegNo; VGSTRegNo)
            {
            }
            column(SalesOrderDate; "Sales Invoice Header"."Order Date")
            {
            }
            column(TripID; '')
            {
            }
            column(MSNo; '')
            {
            }
            column(TotalBagVAr; '')
            {
            }
            column(QRCode; QRString)
            {
            }
            column(IRNNumber; IRNNumber)
            {
            }
            column(AckNo; AckNo)
            {
            }
            column(AckDateTime; FORMAT(AckDateTime, 0, '<Day,2>-<Month,2>-<Year4> <Hours24,2>:<Minutes,2>:<Seconds,2>'))
            {
            }
            column(ShowQR; ShowQR)
            {
            }
            dataitem(CopyLoop; Integer)
            {
                DataItemTableView = SORTING(Number);
                column(OutputNo; OutputNo)
                {
                }
                column(CopyText; STRSUBSTNO(CopyText))
                {
                }
                dataitem("Sales Invoice Line"; "Sales Invoice Line")
                {
                    DataItemLink = "Document No." = FIELD("No.");
                    DataItemLinkReference = "Sales Invoice Header";
                    DataItemTableView = SORTING("Document No.", "Line No.")
                                        WHERE(Quantity = FILTER(<> 0),
                                              "System-Created Entry" = CONST(false));
                    column(itemdesc; "Sales Invoice Line".Description)
                    {
                    }
                    column(qty; "Sales Invoice Line".Quantity)
                    {
                    }
                    column(rate; "Sales Invoice Line"."Unit Price")
                    {
                    }
                    column(value; "Sales Invoice Line".Amount)
                    {
                    }
                    column(UQC; "Sales Invoice Line"."Unit of Measure Code")
                    {
                    }
                    column(IGST_RATE; VAR_RATEIGST)
                    {
                    }
                    column(IGST_AMT; VAR_AMTIGST)
                    {
                    }
                    column(SGST_AMT; VAR_AMTSGST)
                    {
                    }
                    column(SGST_RATE; VAR_RATESGST)
                    {
                    }
                    column(CGST_RATE; VAR_RATECGST)
                    {
                    }
                    column(CGST_AMT; VAR_AMTCGST)
                    {
                    }
                    column(FESS_AMT; VAR_AMTFESS)
                    {
                    }
                    column(FESS_RATE; VAR_RATEFESS)
                    {
                    }
                    column(slno; sl_no)
                    {
                    }
                    column(hsnsac_code; "Sales Invoice Line"."HSN/SAC Code")
                    {
                    }
                    column(LineDiscount; "Sales Invoice Line"."Line Discount Amount")
                    {
                    }
                    column(Linediscp; "Sales Invoice Line"."Line Discount %")
                    {
                    }
                    column(TotalValue; "Sales Invoice Line".Quantity * "Sales Invoice Line"."Unit Price")
                    {
                        DecimalPlaces = 2 : 2;
                    }
                    column(TCSAmount; LineTCSAmount)
                    {
                    }

                    trigger OnAfterGetRecord()
                    begin
                        SINo += 1;
                        Clear(LineTCSAmount);
                        if SINo = 1 then
                            LineTCSAmount := InvoiceTCSAmount;

                        Clear(VAR_RATEIGST);
                        Clear(VAR_RATECGST);
                        Clear(VAR_RATESGST);
                        Clear(VAR_AMTSGST);
                        Clear(VAR_AMTCGST);
                        Clear(VAR_AMTIGST);
                        Clear(VAR_AMTFESS);
                        Clear(VAR_RATEFESS);
                        Rec_DeteiledLEdEntry.RESET;
                        Rec_DeteiledLEdEntry.SETCURRENTKEY(Rec_DeteiledLEdEntry."Transaction Type", Rec_DeteiledLEdEntry."Document Type",
                                                            Rec_DeteiledLEdEntry."Document No.", Rec_DeteiledLEdEntry."Transaction No.");
                        Rec_DeteiledLEdEntry.SETRANGE("Transaction Type", Rec_DeteiledLEdEntry."Transaction Type"::Sales);
                        Rec_DeteiledLEdEntry.SETRANGE(Rec_DeteiledLEdEntry."Document Type", Rec_DeteiledLEdEntry."Document Type"::Invoice);
                        Rec_DeteiledLEdEntry.SETRANGE(Rec_DeteiledLEdEntry."Document No.", "Sales Invoice Line"."Document No.");
                        Rec_DeteiledLEdEntry.SETRANGE(Rec_DeteiledLEdEntry."Document Line No.", "Line No.");
                        //Rec_DeteiledLEdEntry.SETRANGE(Rec_DeteiledLEdEntry."No.","No.");
                        //Rec_DeteiledLEdEntry.SETRANGE("Product Type","Sales Invoice Line".Type::Item);
                        //Rec_DeteiledLEdEntry.SETRANGE(Rec_DeteiledLEdEntry."No.","Sales Invoice Line"."No.");
                        IF Rec_DeteiledLEdEntry.FINDSET THEN
                            REPEAT
                                IF Rec_DeteiledLEdEntry."GST Component Code" = 'CGST' THEN BEGIN

                                    VAR_RATECGST := Rec_DeteiledLEdEntry."GST %";
                                    VAR_AMTCGST := ABS(Rec_DeteiledLEdEntry."GST Amount");
                                END
                                ELSE
                                    IF Rec_DeteiledLEdEntry."GST Component Code" = 'SGST' THEN BEGIN
                                        VAR_RATESGST := Rec_DeteiledLEdEntry."GST %";
                                        VAR_AMTSGST := ABS(Rec_DeteiledLEdEntry."GST Amount");
                                    END
                                    //  ELSE IF Rec_DeteiledLEdEntry."GST Component Code"='UTGST' THEN
                                    // BEGIN
                                    //    VAR_RATEUTGST:=Rec_DeteiledLEdEntry."GST %";
                                    //  VAR_AMTUTGST:=ABS(Rec_DeteiledLEdEntry."GST Amount");
                                    //   END
                                    ELSE
                                        IF Rec_DeteiledLEdEntry."GST Component Code" = 'FCESS' THEN BEGIN
                                            VAR_RATEFESS := Rec_DeteiledLEdEntry."GST %";
                                            VAR_AMTFESS := ABS(Rec_DeteiledLEdEntry."GST Amount");
                                        END
                                        ELSE
                                            IF Rec_DeteiledLEdEntry."GST Component Code" = 'IGST' THEN BEGIN
                                                VAR_RATEIGST := Rec_DeteiledLEdEntry."GST %";
                                                VAR_AMTIGST := ABS(Rec_DeteiledLEdEntry."GST Amount");
                                            END;


                            UNTIL Rec_DeteiledLEdEntry.NEXT = 0;
                        sl_no += 1;




                    end;

                    trigger OnPreDataItem()
                    begin
                        SINo := 0;
                        sl_no := 0;
                    end;
                }
                dataitem(Integer; Integer)
                {
                    column(Number_Integer; Integer.Number)
                    {
                    }

                    trigger OnPreDataItem()
                    begin
                        IF (SINo MOD 29) <= 11 THEN BEGIN
                            IF (SINo MOD 29) <> 0 THEN
                                SETRANGE(Number, 1, (11 - (SINo MOD 29)))
                            ELSE
                                CurrReport.BREAK;
                        END ELSE
                            IF (SINo MOD 29) > 11 THEN BEGIN
                                IF (SINo MOD 29) <> 0 THEN
                                    SETRANGE(Number, 1, (29 - (SINo MOD 29)))
                                ELSE
                                    CurrReport.BREAK;
                            END ELSE BEGIN
                                IF SINo MOD 11 <> 0 THEN
                                    SETRANGE(Number, 1, (11 - (SINo MOD 11)))
                                ELSE
                                    CurrReport.BREAK;
                            END;
                    end;
                }

                trigger OnAfterGetRecord()
                begin


                    IF Number = 1 THEN
                        CopyText := 'ORIGINAL-CUSTOMER COPY'
                    ELSE
                        IF Number = 2 THEN
                            CopyText := 'DUPLICATE'
                        ELSE
                            IF Number = 3 THEN
                                CopyText := 'TRIPLICATE'
                            ELSE
                                IF Number = 4 THEN
                                    CopyText := 'QUADRUPLICATE'
                                ELSE
                                    IF Number >= 5 THEN
                                        CopyText := 'EXTRA COPY';


                    OutputNo := Number;
                end;

                trigger OnPreDataItem()
                begin
                    NoOfLoops := NoOfCopies;
                    if NoOfLoops < 1 then
                        NoOfLoops := 1;
                    CopyText := '';
                    SETRANGE(Number, 1, NoOfLoops);
                    OutputNo := 1;
                end;
            }

            trigger OnAfterGetRecord()
            begin
                rec_customer.RESET;
                Clear(rec_customer);
                var_statecode1 := '';
                Var_StateDescription := '';
                VGSTRegNo := '';
                rec_customer.RESET;
                IF rec_customer.GET("Sales Invoice Header"."Sell-to Customer No.") THEN BEGIN
                    VGSTRegNo := rec_customer."GST Registration No.";
                    rec_state.RESET;
                    IF rec_state.GET(rec_customer."State Code") THEN BEGIN
                        Var_StateDescription := rec_state.Description;
                        var_statecode1 := rec_state."State Code (GST Reg. No.)";

                    END;
                END;


                VShipToState := '';
                Var_Statecode := '';

                Rec_ShiptADD.RESET;
                IF "Sales Invoice Header"."Ship-to Code" <> '' THEN BEGIN
                    Rec_ShiptADD.SETRANGE("Customer No.", "Sales Invoice Header"."Sell-to Customer No.");//T15410_Added_22ndJan2020
                    Rec_ShiptADD.SETRANGE(Code, "Sales Invoice Header"."Ship-to Code");
                    IF Rec_ShiptADD.FINDSET THEN BEGIN
                        VGSTRegNo := Rec_ShiptADD."GST Registration No.";
                        rec_state.RESET;
                        IF rec_state.GET(Rec_ShiptADD.State) THEN BEGIN
                            VShipToState := rec_state.Description;
                            Var_Statecode := rec_state."State Code (GST Reg. No.)";

                        END;
                    END;

                END ELSE
                    IF "Sales Invoice Header"."Ship-to Code" = '' THEN BEGIN
                        VShipToState := Var_StateDescription;
                        Var_Statecode := var_statecode1;

                    END;

                Clear(rec_location);
                IF rec_location.GET("Sales Invoice Header"."Location Code") THEN;

                VRoundOff := 0;
                RecSalesInvLine.RESET;
                RecSalesInvLine.SETRANGE("Document No.", "No.");
                RecSalesInvLine.SETRANGE(Type, RecSalesInvLine.Type::"G/L Account");
                RecSalesInvLine.SETRANGE("System-Created Entry", TRUE);
                IF RecSalesInvLine.FINDFIRST THEN
                    VRoundOff := RecSalesInvLine.Amount;

                Clear(CustPhoneNo);
                IF "Ship-to Code" = '' THEN BEGIN
                    Customer.RESET;
                    IF Customer.GET("Sell-to Customer No.") THEN BEGIN
                        CustPhoneNo := Customer."Phone No.";
                    END;
                END ELSE BEGIN
                    ShipAddrRec.RESET;
                    IF ShipAddrRec.GET("Sell-to Customer No.", "Ship-to Code") THEN BEGIN
                        CustPhoneNo := ShipAddrRec."Phone No.";
                    END;
                END;

                VarTaxRev := FALSE;
                RecCust.RESET;
                IF RecCust.GET("Sales Invoice Header"."Sell-to Customer No.") THEN BEGIN
                    IF RecCust."GST Customer Type" = RecCust."GST Customer Type"::Unregistered THEN BEGIN
                        VarTaxRev := TRUE;
                    END;
                END;

                LoadInvoiceTotals();
                LoadEInvoiceDetails();
            end;
        }
    }

    requestpage
    {

        layout
        {
            area(content)
            {
                group(Options)
                {
                    Caption = 'Options';
                    field(NoofCopies; NoOfCopies)
                    {
                        Caption = 'No. of Copies';
                        ApplicationArea = All;
                    }
                    field("Page Type"; Pagetype)
                    {
                        Caption = 'Page Type';
                        Editable = false;
                        ApplicationArea = All;
                    }
                }
            }
        }

        actions
        {
        }
    }

    labels
    {
    }

    trigger OnInitReport()
    begin
        NoOfCopies := 1;
    end;

    trigger OnPreReport()
    begin
        rec_company.RESET;
        rec_company.GET();
        rec_company.CALCFIELDS(Picture);
    end;

    var
        rec_customer: Record "Customer";
        rec_company: Record "Company Information";
        Rec_DeteiledLEdEntry: Record "Detailed GST Ledger Entry";
        VAR_RATEIGST: Decimal;
        VAR_AMTIGST: Decimal;
        VAR_RATESGST: Decimal;
        VAR_AMTSGST: Decimal;
        VAR_RATECGST: Decimal;
        VAR_AMTCGST: Decimal;
        VAR_AMTFESS: Decimal;
        VAR_RATEFESS: Decimal;
        sl_no: Integer;
        rec_location: Record "Location";
        rec_state: Record State;
        var_statedesc: Text;
        RecStateRegNo: Record State;
        VStateRegNo: Code[30];
        VShipToState: Code[30];
        RecCustomer: Record "Ship-to Address";
        RecSalesInvLine: Record "Sales Invoice Line";
        VRoundOff: Decimal;
        VSalesPersonName: Text[30];
        RecSalesPerson: Record "Salesperson/Purchaser";
        Customer: Record "Customer";
        CustPhoneNo: Text;
        ShipAddrRec: Record "Ship-to Address";
        VarTaxRev: Boolean;
        RecCust: Record "Customer";
        Var_Statecode: Code[2];
        Rec_ShiptADD: Record "Ship-to Address";
        Var_StateDescription: Text[50];
        var_statecode1: Code[2];
        SINo: Integer;
        NoOfLoops: Integer;
        NoOfCopies: Integer;
        CopyText: Text;
        OutputNo: Integer;
        NumToText: Report "Check";
        AmountInWords: array[2] of Text[500];
        VGSTRegNo: Code[20];
        No: Code[20];
        Pagetype: Integer;
        SalesInvoiceHeader: Record "Sales Invoice Header";
        eInvoiceLog: Record "E3 e-Invoice Log";
        IRNNumber: Text[250];
        ShowQR: Boolean;
        QRString: Text;
        Base64Convert: Codeunit "Base64 Convert";
        InvoiceTotal: Decimal;
        InvoiceTCSAmount: Decimal;
        LineTCSAmount: Decimal;
        AckNo: Text[50];
        AckDateTime: DateTime;

    local procedure LoadInvoiceTotals()
    var
        CustomerLedgerEntry: Record "Cust. Ledger Entry";
        TCSEntry: Record "TCS Entry";
    begin
        InvoiceTotal := "Sales Invoice Header"."Amount Including VAT";
        CustomerLedgerEntry.SetRange("Document Type", CustomerLedgerEntry."Document Type"::Invoice);
        CustomerLedgerEntry.SetRange("Document No.", "Sales Invoice Header"."No.");
        CustomerLedgerEntry.SetRange("Customer No.", "Sales Invoice Header"."Bill-to Customer No.");
        if CustomerLedgerEntry.FindFirst() then begin
            CustomerLedgerEntry.CalcFields("Original Amount");
            InvoiceTotal := CustomerLedgerEntry."Original Amount";
        end;

        TCSEntry.SetRange("Document Type", TCSEntry."Document Type"::Invoice);
        TCSEntry.SetRange("Document No.", "Sales Invoice Header"."No.");
        TCSEntry.CalcSums("TCS Amount");
        InvoiceTCSAmount := Abs(TCSEntry."TCS Amount");

        Clear(VSalesPersonName);
        if RecSalesPerson.Get("Sales Invoice Header"."Salesperson Code") then
            VSalesPersonName := RecSalesPerson.Name;

        NumToText.InitTextVariable();
        NumToText.FormatNoText(AmountInWords, InvoiceTotal, "Sales Invoice Header"."Currency Code");
    end;

    local procedure LoadEInvoiceDetails()
    var
        QRCodeStream: InStream;
    begin
        Clear(QRString);
        Clear(IRNNumber);
        Clear(AckNo);
        Clear(AckDateTime);
        Clear(ShowQR);

        eInvoiceLog.Reset();
        eInvoiceLog.SetRange("Document Type", eInvoiceLog."Document Type"::Invoice);
        eInvoiceLog.SetRange("Document No.", "Sales Invoice Header"."No.");
        eInvoiceLog.SetRange("IRN Status", eInvoiceLog."IRN Status"::Generated);
        if not eInvoiceLog.FindFirst() then
            exit;
        if eInvoiceLog.IRN = '' then
            exit;

        IRNNumber := 'IRN: ' + eInvoiceLog.IRN;
        AckNo := eInvoiceLog."Acknowledgment Number";
        AckDateTime := eInvoiceLog."Acknowledgment Date";
        eInvoiceLog.CalcFields("QR Code");
        if eInvoiceLog."QR Code".HasValue() then begin
            eInvoiceLog."QR Code".CreateInStream(QRCodeStream);
            QRString := Base64Convert.ToBase64(QRCodeStream);
            ShowQR := true;
        end;
    end;

    procedure SetReportHeading(Headno: Integer; Documentno: Code[20])
    begin

        IF Headno = 1 THEN
            CopyText := 'ORIGINAL CUSTOMER COPY';
        IF Headno = 2 THEN
            CopyText := 'DUPLICATE';
        IF Headno = 3 THEN
            CopyText := 'TRIPLICATE';
        IF Headno = 4 THEN
            CopyText := 'QUADRUPLICATE';
        IF Headno = 5 THEN
            CopyText := 'EXTRA-COPY';
    end;
}

