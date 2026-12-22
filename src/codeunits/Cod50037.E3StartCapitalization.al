codeunit 50037 "E3 Start Capitalization"
{
    Permissions = tabledata "Purch. Rcpt. Header" = m;

    procedure CreateLines(var ReceiptHeader: Record "Purch. Rcpt. Header"; var CapitalizationLine: Record "E3 Capitalization Line")
    var
        ReceiptLine: Record "Purch. Rcpt. Line";
        ExistingLine: Record "E3 Capitalization Line";
        Item: Record Item;
        CumulativeStart: Integer;
        NoLinesErr: Label 'Posted purchase receipt %1 has no positive item lines to capitalize.', Comment = '%1 = receipt number';
    begin
        ReceiptHeader.TestField("No.");
        ReceiptHeader.LockTable();
        ReceiptHeader.Get(ReceiptHeader."No.");
        CapitalizationLine.Reset();
        CapitalizationLine.SetRange("Receipt No.", ReceiptHeader."No.");
        if ReceiptHeader."Capitalization Lines Created" then
            exit;

        ReceiptLine.SetRange("Document No.", ReceiptHeader."No.");
        ReceiptLine.SetRange(Type, ReceiptLine.Type::Item);
        ReceiptLine.SetFilter(Quantity, '>0');
        if not ReceiptLine.FindSet() then
            Error(NoLinesErr, ReceiptHeader."No.");

        ExistingLine.LockTable();
        ExistingLine.SetRange("Receipt No.", ReceiptHeader."No.");
        repeat
            ExistingLine.SetRange("GRN Line No.", ReceiptLine."Line No.");
            ExistingLine.SetRange("Split Sequence", 0);
            if ExistingLine.IsEmpty() then begin
                Item.Get(ReceiptLine."No.");
                InitLine(CapitalizationLine, ReceiptHeader, ReceiptLine, Item, CumulativeStart);
                CapitalizationLine.Insert(true);
                CumulativeStart += CapitalizationLine."Units to Create";
            end else begin
                ExistingLine.SetRange("Split Sequence");
                if ExistingLine.FindSet() then
                    repeat
                        CumulativeStart += ExistingLine."Units to Create";
                    until ExistingLine.Next() = 0;
            end;
        until ReceiptLine.Next() = 0;

        ReceiptHeader."Capitalization Lines Created" := true;
        ReceiptHeader.Modify(true);

        CapitalizationLine.Reset();
        CapitalizationLine.SetRange("Receipt No.", ReceiptHeader."No.");
    end;

    local procedure InitLine(var CapitalizationLine: Record "E3 Capitalization Line"; ReceiptHeader: Record "Purch. Rcpt. Header"; ReceiptLine: Record "Purch. Rcpt. Line"; Item: Record Item; CumulativeStart: Integer)
    var
        AssetGroupLine: Record "E3 Asset Group Line";
    begin
        Clear(CapitalizationLine);
        CapitalizationLine.Init();
        CapitalizationLine."Line No." := ReceiptLine."Line No.";
        CapitalizationLine."GRN Line No." := ReceiptLine."Line No.";
        CapitalizationLine."Receipt No." := ReceiptHeader."No.";
        CapitalizationLine."Item No." := ReceiptLine."No.";
        CapitalizationLine."PO Line No." := ReceiptLine."Order Line No.";
        CapitalizationLine."PO No." := ReceiptLine."Order No.";
        CapitalizationLine.Description := ReceiptLine.Description;
        CapitalizationLine.Quantity := ReceiptLine.Quantity;
        CapitalizationLine."Unit of Measure Code" := ReceiptLine."Unit of Measure Code";
        CapitalizationLine."Capitalisation Type" := Item."Capitalisation Type";
        CapitalizationLine."Assets Group Code" := Item."Assets Group Code";
        CapitalizationLine."Assets Group" := Item."Assets Group";
        CapitalizationLine."Unit Code" := ReceiptLine."Shortcut Dimension 1 Code";
        if (Item."Assets Group Code" <> '') and AssetGroupLine.Get(Item."Assets Group Code", CapitalizationLine."Unit Code") then begin
            CapitalizationLine."FA Class Code" := AssetGroupLine."FA Class Code";
            CapitalizationLine."Depreciation Book Code" := AssetGroupLine."Depreciation Book Code";
            CapitalizationLine."FA Posting Group" := AssetGroupLine."FA Posting Group";
            CapitalizationLine."Gen. Prod. Posting Group" := AssetGroupLine."Gen. Prod. Posting Group";
            CapitalizationLine."Depreciation Years" := AssetGroupLine."Depreciation Years";
        end;

        CapitalizationLine."Dept Code" := ReceiptLine."Shortcut Dimension 2 Code";
        CapitalizationLine."Location Code" := ReceiptLine."Location Code";
        CapitalizationLine."Vendor Code" := ReceiptHeader."Buy-from Vendor No.";
        CapitalizationLine."Vendor Name" := ReceiptHeader."Buy-from Vendor Name";
        CapitalizationLine."Receipt Date" := ReceiptHeader."Posting Date";
        CapitalizationLine."Challan No." := ReceiptHeader."Vendor Invoice No.";
        if CapitalizationLine."Challan No." <> '' then
            CapitalizationLine."Challan Date" := ReceiptHeader."Document Date";
        CapitalizationLine."Order No." := ReceiptLine."Order No.";
        if CapitalizationLine."Order No." = '' then
            CapitalizationLine."Order No." := ReceiptHeader."Order No.";

        // CapitalizationLine."Cumulative Start" := CumulativeStart;
        // case CapitalizationLine."Capitalisation Type" of
        //     CapitalizationLine."Capitalisation Type"::"Many to One":
        //         CapitalizationLine."Units to Create" := 1;
        //     CapitalizationLine."Capitalisation Type"::"One to Many":
        //         if ReceiptLine.Quantity = Round(ReceiptLine.Quantity, 1) then
        //             CapitalizationLine."Units to Create" := ReceiptLine.Quantity;
        // end;

        CapitalizationLine."Line Amount (INR)" := Round(ReceiptLine.Quantity * ReceiptLine."Unit Cost (LCY)", 0.01);
        CapitalizationLine.Status := CapitalizationLine.Status::Inserted;
        SetInvoiceDetails(CapitalizationLine);
    end;

    local procedure SetInvoiceDetails(var CapitalizationLine: Record "E3 Capitalization Line")
    var
        InvoiceLine: Record "Purch. Inv. Line";
        InvoiceHeader: Record "Purch. Inv. Header";
        InvoiceNo: Code[20];
    begin
        InvoiceLine.SetRange("Receipt No.", CapitalizationLine."Receipt No.");
        InvoiceLine.SetRange("Receipt Line No.", CapitalizationLine."GRN Line No.");
        if not InvoiceLine.FindFirst() then
            exit;

        InvoiceNo := InvoiceLine."Document No.";
        InvoiceLine.SetFilter("Document No.", '<>%1', InvoiceNo);
        if not InvoiceLine.IsEmpty() then
            exit;

        if InvoiceHeader.Get(InvoiceNo) then begin
            CapitalizationLine."Invoice No." := InvoiceHeader."No.";
            CapitalizationLine."Invoice Date" := InvoiceHeader."Document Date";
        end;
    end;
}
