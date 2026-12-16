codeunit 50039 "E3 Get Capitalization Lines"
{
    procedure ImportSelection(var PurchaseHeader: Record "Purchase Header"; var Selection: Record "E3 Capitalization Line")
    var
        CapitalizationLine: Record "E3 Capitalization Line";
        InvoiceLine: Record "Purchase Line";
        NextLineNo: Integer;
    begin
        PurchaseHeader.LockTable();
        PurchaseHeader.Get(PurchaseHeader."Document Type"::Invoice, PurchaseHeader."No.");
        PurchaseHeader.TestStatusOpen();
        PurchaseHeader.TestField("Buy-from Vendor No.");
        if not Selection.FindSet() then
            exit;

        InvoiceLine.LockTable();
        InvoiceLine.SetRange("Document Type", PurchaseHeader."Document Type");
        InvoiceLine.SetRange("Document No.", PurchaseHeader."No.");
        if InvoiceLine.FindLast() then
            NextLineNo := InvoiceLine."Line No.";

        CapitalizationLine.LockTable();
        repeat
            CapitalizationLine.Get(Selection."Entry No.");
            NextLineNo += 10000;
            ImportLine(PurchaseHeader, CapitalizationLine, NextLineNo);
        until Selection.Next() = 0;
    end;

    local procedure ImportLine(PurchaseHeader: Record "Purchase Header"; var CapitalizationLine: Record "E3 Capitalization Line"; LineNo: Integer)
    var
        InvoiceLine: Record "Purchase Line";
        CurrencyExchangeRate: Record "Currency Exchange Rate";
        LineCost: Decimal;
        PositiveQuantityErr: Label 'Capitalization entry %1 must have a positive quantity.', Comment = '%1 = capitalization entry number';
    begin
        CapitalizationLine.TestField("Get Capitalization Line", false);
        CapitalizationLine.TestField("Reference Asset No.");
        CapitalizationLine.TestField("Vendor Code", PurchaseHeader."Buy-from Vendor No.");
        if CapitalizationLine.Quantity <= 0 then
            Error(PositiveQuantityErr, CapitalizationLine."Entry No.");

        LineCost := CapitalizationLine."Line Amount (INR)";
        if PurchaseHeader."Currency Code" <> '' then begin
            PurchaseHeader.TestField("Currency Factor");
            LineCost := CurrencyExchangeRate.ExchangeAmtLCYToFCY(
                PurchaseHeader."Posting Date", PurchaseHeader."Currency Code", LineCost, PurchaseHeader."Currency Factor");
        end;

        InvoiceLine.Init();
        InvoiceLine."Document Type" := PurchaseHeader."Document Type";
        InvoiceLine."Document No." := PurchaseHeader."No.";
        InvoiceLine."Line No." := LineNo;
        InvoiceLine.Validate(Type, InvoiceLine.Type::"Fixed Asset");
        InvoiceLine.Validate("No.", CapitalizationLine."Reference Asset No.");
        InvoiceLine.Validate(Quantity, CapitalizationLine.Quantity);
        if PurchaseHeader."Prices Including VAT" then
            LineCost := LineCost * (1 + InvoiceLine."VAT %" / 100);
        InvoiceLine.Validate("Direct Unit Cost", LineCost / CapitalizationLine.Quantity);
        InvoiceLine.Insert(true);

        CapitalizationLine."Get Capitalization Line" := true;
        CapitalizationLine.Modify(true);
    end;
}
