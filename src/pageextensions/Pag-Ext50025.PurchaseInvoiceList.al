pageextension 50025 "E3 Purchase Invoice" extends 9308
{
    layout
    {
        addafter(Amount)
        {
            field("Submit to Finance"; Rec."Submit to Finance")
            {
                ToolTip = 'Submit to finance';
                ApplicationArea = all;
                Editable = false;
            }
            field("Receive Finance"; Rec."Receive Finance")
            {
                ApplicationArea = all;
                Editable = false;
                ToolTip = 'Receive by Finanace';
            }
            field("Submit Doc No."; Rec."Submit Doc No.")
            {
                ApplicationArea = all;
                ToolTip = 'Submit to doc No';
                Editable = false;
            }
            field("Cancel Remark"; Rec."Cancel Remark")
            {
                ApplicationArea = All;
                ToolTip = 'Cancel Remark';
                Editable = false;
            }

        }
    }

    actions
    {
        addafter(Action7)
        {
            action("Submit")
            {
                ApplicationArea = all;
                Caption = 'Submit to Finance';
                ToolTip = 'Submit to Finance';
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Image = Post;
                //  Visible = ShowSubmitButton;

                trigger OnAction()
                var
                    PurchaseHeader: Record "Purchase Header";
                    NoSeriesMgt: Codeunit "No. Series";
                    VoucherType: Record 50052;
                    NewDocNo: Code[20];
                    SelectedCount: Integer;
                    FirstVoucherType: Code[20];
                    FirstBUCode: Code[20];
                begin
                    // 1. Get selected records from the page
                    CurrPage.SetSelectionFilter(PurchaseHeader);

                    if not PurchaseHeader.FindSet() then
                        Error('No records selected.');

                    // 2. Store first selected invoice values
                    FirstVoucherType := PurchaseHeader."Voucher Type";
                    FirstBUCode := PurchaseHeader."Shortcut Dimension 1 Code";

                    repeat
                        if PurchaseHeader."Submit to Finance" then
                            Error(
                                'Purchase Invoice %1 has already been submitted to Finance. You cannot submit it again.',
                                PurchaseHeader."No.");

                        if PurchaseHeader."Voucher Type" <> FirstVoucherType then
                            Error(
                                'Selected Purchase Invoices have different Voucher Types. Please select invoices with the same Voucher Type.');

                        // Business Unit validation
                        if PurchaseHeader."Shortcut Dimension 1 Code" <> FirstBUCode then
                            Error(
                                'Selected Purchase Invoices belong to different Business Units. Please select invoices with the same Business Unit.');

                    until PurchaseHeader.Next() = 0;

                    // ADDED: Get selected records again after validation
                    Clear(PurchaseHeader);
                    CurrPage.SetSelectionFilter(PurchaseHeader);

                    // 2. Fetch the No. Series code from your setup table
                    if FirstVoucherType = '' then
                        Error('Specify a Voucher Type on the selected Purchase Invoices.');

                    VoucherType.Reset();
                    VoucherType.SetRange(Code, FirstVoucherType);
                    if not VoucherType.FindFirst() then
                        Error('Voucher Type %1 is missing from E3 Voucher Type setup.', FirstVoucherType);

                    VoucherType.TestField("Finance Doc. No.");
                    NewDocNo := NoSeriesMgt.GetNextNo(VoucherType."Finance Doc. No.", WorkDate());

                    // 4. Update all selected records with the same generated Document No.
                    if PurchaseHeader.FindSet(true) then
                        repeat
                            PurchaseHeader."Submit Doc No." := NewDocNo;
                            PurchaseHeader."Submit to Finance" := true;
                            PurchaseHeader.Modify(true);

                            SelectedCount += 1;
                        until PurchaseHeader.Next() = 0;

                    CurrPage.Update(false);

                    Message(
                        'Document No. %1 submitted to finance to %2 selected record(s).',
                        NewDocNo,
                        SelectedCount);
                end;
            }

            action("Accept")
            {
                ApplicationArea = All;
                Caption = 'Accept to Finance';
                ToolTip = 'Mark selected records as Received if Submitted Document No. is not blank.';
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Image = Approve;
                //  Visible = ShowAcceptButton;

                trigger OnAction()
                var
                    PurchaseHeader: Record "Purchase Header";
                begin
                    // 1. Get all user-selected rows from the page
                    CurrPage.SetSelectionFilter(PurchaseHeader);

                    // 2. Filter ONLY records where Submitted Document No. is NOT blank
                    PurchaseHeader.SetFilter("Submit Doc No.", '<>%1', '');

                    if PurchaseHeader.IsEmpty() then
                        Error('None of the selected records have a Submitted Document No.');

                    // Insert Bill Handling records for matching selected records


                    // 3. Update matching records
                    PurchaseHeader.ModifyAll("Receive Finance", true);

                    Message('%1 record(s) marked as Received.', PurchaseHeader.Count());
                end;
            }

            action("Reject")
            {
                ApplicationArea = All;
                Caption = 'Submit to Store';
                ToolTip = 'Reject selected records if Submitted Document No. is not blank.';
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                //  Visible = ShowAcceptButton;
                Image = Reject;

                trigger OnAction()
                var
                    PurchaseHeader: Record "Purchase Header";
                    CancelIndentDialog: Page "E3 Cancel Indent Dialog";
                    CancelReason: Text[250];
                    SelectedCount: Integer;
                begin
                    // 1. Get selected records from the page
                    CurrPage.SetSelectionFilter(PurchaseHeader);

                    // 2. Filter ONLY records where Submitted Document No. is NOT blank
                    PurchaseHeader.SetFilter("Submit Doc No.", '<>%1', '');

                    if PurchaseHeader.IsEmpty() then
                        Error('None of the selected records have a Submitted Document No.');

                    // 3. Open cancellation reason dialog
                    if CancelIndentDialog.RunModal() <> Action::OK then
                        exit;

                    // 4. Get entered reason
                    CancelReason := CancelIndentDialog.GetCancelReason();

                    // 5. Validate reason
                    if DelChr(CancelReason, '=', ' ') = '' then
                        Error('Please enter the cancellation reason.');

                    // 6. Insert Bill Handling with entered remarks


                    // 7. Update Purchase Invoice fields
                    PurchaseHeader.ModifyAll("Cancel Remark", CancelReason);
                    PurchaseHeader.ModifyAll("Receive Finance", false);
                    PurchaseHeader.ModifyAll("Submit to Finance", false);
                    PurchaseHeader.ModifyAll("Posting Date", WorkDate());
                    CurrPage.Update(false);

                    // 8. Confirmation
                    Message(
                        '%1 selected record(s) submitted to Store successfully.',
                        SelectedCount);
                end;
            }
        }
    }
    trigger OnOpenPage()
    var
        UserSetup: Record "User Setup";
    begin
        UserSetup.Get(UserId());

        if not UserSetup."Purchase Invoice" then
            Error('You do not have permission to open Purchase Invoice.');

        if UserSetup.Get(UserId) then
            if UserSetup."Purchase Resp. Ctr. Filter" <> '' then
                Rec.SetFilter(
                    "Responsibility Center",
                    UserSetup."Purchase Resp. Ctr. Filter");
    end;

}