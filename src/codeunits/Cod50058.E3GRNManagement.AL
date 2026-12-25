codeunit 50058 "E3 GRN Invoice Management"
{
    Permissions = tabledata "Purch. Rcpt. Line" = m,
                  tabledata "Purch. Rcpt. Header" = m,
                  tabledata 122 = m;


    procedure CreateInvoicesFromSelectedReceipts(var capitalizationLines: Record "E3 Capitalization Line")
    var
        CapLinesToProcess: Record "E3 Capitalization Line";
        PONoLines: Record "E3 Capitalization Line";
        PurchHeader: Record "Purchase Header";
        CurrentPONo: Code[20];
        LastPONo: Code[20];
        InvoiceCount: Integer;
        CreatedInvoicesText: Text;
    begin
        CapLinesToProcess.CopyFilters(capitalizationLines);
        // CapLinesToProcess.SetRange("Purchase Invoice Created", false);
        CapLinesToProcess.SetCurrentKey("PO No.");
        CapLinesToProcess.SetAscending("PO No.", true);


        if not CapLinesToProcess.FindSet() then begin
            Message('No Purchase Invoices were created for selected receipts.');
            exit;
        end;

        LastPONo := '';

        repeat
            CurrentPONo := CapLinesToProcess."PO No.";
            if (CurrentPONo <> '') and (CurrentPONo <> LastPONo) then begin
                LastPONo := CurrentPONo;

                PONoLines.CopyFilters(capitalizationLines);
                PONoLines.SetRange("PO No.", CurrentPONo);

                if CreateInvoiceForPONo(PONoLines, PurchHeader) then begin
                    InvoiceCount += 1;

                    if CreatedInvoicesText <> '' then
                        CreatedInvoicesText += '\';
                    CreatedInvoicesText += StrSubstNo(
                        '- Inv: %1 (Capitalization Fixed assets no : %2, Vendor: %3)',
                        PurchHeader."No.",
                        CapLinesToProcess."Reference Asset No.",
                        PurchHeader."Buy-from Vendor No."
                    );
                end;
            end;
        until CapLinesToProcess.Next() = 0;

        if InvoiceCount > 0 then
            Message('%1 Purchase Invoice(s) created successfully from selected capitalization line:\%2', InvoiceCount, CreatedInvoicesText)
        else
            Message('No Purchase Invoices were created for selected capitalization line.');
    end;

    local procedure CreateInvoiceForPONo(var PONoLines: Record "E3 Capitalization Line"; var PurchHeader: Record "Purchase Header"): Boolean
    var
        PurchRcptLine: Record "Purch. Rcpt. Line";
        TempPurchRcptLine: Record "Purch. Rcpt. Line" temporary;
        PurchGetReceipt: Codeunit "Purch.-Get Receipt";
        PaymentTerms: Record "Payment Terms";
        PurchaseHeaderRec: Record "Purchase Header";
        PurchLine: Record "Purchase Line";
        headerCreated: Boolean;
        PurchLineRec: Record "Purchase Line";
        LineNo: Integer;
        FACard: Record "Fixed Asset";

    begin
        headerCreated := false;
        LineNo := 10000;
        if not PONoLines.FindSet() then
            exit(false);
        repeat
            // Step 1: Create Purchase Invoice Header for this specific GRN
            if headerCreated = false then begin
                PurchaseHeaderRec.Reset();
                PurchaseHeaderRec.SetRange("No.", PONoLines."PO No.");
                if PurchaseHeaderRec.Find('-') then;
                Clear(PurchHeader);
                PurchHeader.Init();
                PurchHeader."Document Type" := PurchHeader."Document Type"::Invoice;
                if PurchaseHeaderRec."Voucher Type" <> '' then
                    PurchHeader.Validate("Voucher Type", PurchaseHeaderRec."Voucher Type");
                PurchHeader.Insert(true); // Generates No. from No. Series

                PurchHeader.Validate("Buy-from Vendor No.", PurchaseHeaderRec."Buy-from Vendor No.");
                PurchHeader."Vendor Invoice No." := PurchaseHeaderRec."Vendor Invoice No.";
                PurchHeader."Purchase Narration" := PurchaseHeaderRec."Purchase Narration";
                PurchHeader."Document Date" := WorkDate();
                PurchHeader.Validate("Order Date", PurchaseHeaderRec."Order Date");
                PurchHeader.Validate("Posting Date", WorkDate());
                PurchHeader.Validate("Document Date", PurchaseHeaderRec."Document Date");
                PurchHeader.Validate("Pay-to Vendor No.", PurchaseHeaderRec."Pay-to Vendor No.");
                PurchHeader."Posting Description" := PurchaseHeaderRec."Posting Description";
                if PurchaseHeaderRec."Location Code" <> '' then
                    PurchHeader.Validate("Location Code", PurchaseHeaderRec."Location Code");
                PurchHeader.Validate("Currency Code", PurchaseHeaderRec."Currency Code");
                if PurchHeader."Payment Terms Code" = '' then
                    PurchHeader."Due Date" := PurchaseHeaderRec."Posting Date";
                PurchHeader.Modify(true);
                headerCreated := true;

            end;
            PurchLineRec.Reset();
            PurchLineRec.SetRange("Document Type", PurchLineRec."Document Type"::Order);
            PurchLineRec.SetRange("Document No.", PONoLines."PO No.");
            PurchLineRec.SetRange("Line No.", PONoLines."PO Line No.");
            if not PurchLineRec.FindFirst() then
                exit;

            PurchLine.Init();
            PurchLine."Document Type" := PurchHeader."Document Type";
            PurchLine."Document No." := PurchHeader."No.";
            PurchLine."Line No." := GetNextPurchLineNo(PurchHeader);
            // PurchLine."Line No." := PurchLine.GetNextPurchLineNo(PurchHeader);

            // Copy base fields from the PO line first, then re-validate key fields
            PurchLine.Type := PurchLine.Type::"Fixed Asset";
            PurchLine.Validate("No.", PONoLines."Reference Asset No.");
            FACard.Get(PONoLines."Reference Asset No.");
            PurchLine."Variant Code" := PurchLineRec."Variant Code";
            PurchLine.Description := FACard.Description;
            PurchLine."Description 2" := PurchLineRec."Description 2";
            PurchLine."Location Code" := PurchLineRec."Location Code";
            PurchLine."Bin Code" := PurchLineRec."Bin Code";
            PurchLine."Unit of Measure Code" := PurchLineRec."Unit of Measure Code";

            // Quantities & pricing (validate Quantity before Unit Cost / Line Discount if needed)
            PurchLine.Validate(Quantity, PONoLines.Quantity);
            PurchLine.Validate("Direct Unit Cost", PurchLineRec."Direct Unit Cost");
            PurchLine.Validate("Line Discount %", PurchLineRec."Line Discount %");

            // India GST / HSN-SAC fields (verify exact field names/IDs in your localization)
            PurchLine.Validate("GST Group Code", PurchLineRec."GST Group Code");
            PurchLine.Validate("HSN/SAC Code", PurchLineRec."HSN/SAC Code");
            PurchLine.Validate("GST Credit", PurchLineRec."GST Credit");
            PurchLine."GST Jurisdiction Type" := PurchLineRec."GST Jurisdiction Type";
            //  PurchLine."GST Place of Supply" := PurchLineRec."GST Place of Supply";
            // PurchLine."Exempted from GST" := PurchLineRec."Exempted from GST";

            // Dimensions & receipt reference
            PurchLine."Shortcut Dimension 1 Code" := PurchLineRec."Shortcut Dimension 1 Code";
            PurchLine."Shortcut Dimension 2 Code" := PurchLineRec."Shortcut Dimension 2 Code";
            PurchLine."Dimension Set ID" := PurchLineRec."Dimension Set ID";
            //  PurchLine."Receipt No." := PONoLines."Receipt No."; // if your table stores GRN No.
            //  PurchLine."Receipt Line No." := PONoLines."Receipt Line No.";

            PurchLine.Insert(true);
            LineNo += 10000;

            PurchLineRec.Validate("Quantity Invoiced", PurchLineRec."Quantity Invoiced" + PONoLines.Quantity);
            PurchLineRec.Validate("Qty. to Invoice", PurchLineRec."Qty. to Invoice" - PONoLines.Quantity);
            PurchLineRec.Validate("Order No.", PONoLines."PO No.");
            PurchLineRec.Validate("Order Line No.", PONoLines."PO Line No.");
            PurchLineRec.Modify();

            PurchRcptLine.Reset();
            PurchRcptLine.SetRange("Order No.", PONoLines."PO No.");
            PurchRcptLine.SetRange("Order Line No.", PONoLines."PO Line No.");
            if PurchRcptLine.Find('-') then begin
                PurchRcptLine.Validate("Quantity Invoiced", PurchRcptLine."Quantity Invoiced" + PONoLines.Quantity);
                PurchRcptLine.Modify();
                
            end;

            PONoLines."Purchase Invoice Created" := true;
            PONoLines."Purchase Invoice No." := PurchLine."Document No.";
            PONoLines.Modify();
        until PONoLines.Next() = 0;
        exit(true);
    end;

    local procedure GetNextPurchLineNo(PurchaseHeader: Record "Purchase Header"): Integer
    var
        PurchLine: Record "Purchase Line";
    begin
        PurchLine.Reset();
        PurchLine.SetRange("Document Type", PurchaseHeader."Document Type");
        PurchLine.SetRange("Document No.", PurchaseHeader."No.");
        if PurchLine.FindLast() then
            exit(PurchLine."Line No." + 10000);

        exit(10000);
    end;
}