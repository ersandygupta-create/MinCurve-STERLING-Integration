page 50061 "E3 Vendor Master API"
{
    APIGroup = 'apiHIS';
    APIPublisher = 'mindcurve';
    APIVersion = 'v2.0';
    ApplicationArea = All;
    Caption = 'VendorMasterAPI';
    DelayedInsert = true;
    EntityName = 'vendorMaster';
    EntitySetName = 'vendorMasters';
    PageType = API;
    SourceTable = "E3 HIS Master Staging";
    Extensible = false;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field(hisCode; Rec."HIS Code")
                {
                    Caption = 'HIS Code';
                    // trigger OnValidate()
                    // begin
                    //     DuplicateCheck();
                    // end;
                }
                field(name; Rec.Name)
                {
                    Caption = 'Name';
                }
                field(name2; Rec."Name 2")
                {
                    Caption = 'Name 2';
                }
                field(address; Rec.Address)
                {
                    Caption = 'Address';
                }
                field(address2; Rec."Address 2")
                {
                    Caption = 'Address 2';
                }
                field(city; Rec.City)
                {
                    Caption = 'City';
                }
                field(postCode; Rec."Post Code")
                {
                    Caption = 'Post Code';
                }
                field(countryRegionCode; Rec."Country/Region Code")
                {
                    Caption = 'Country/Region Code';
                }
                field(county; Rec.County)
                {
                    Caption = 'County';
                }
                field(contact; Rec.Contact)
                {
                    Caption = 'Contact';
                }
                field(phoneNo; Rec."Phone No.")
                {
                    Caption = 'Phone No.';
                }
                field(eMail; Rec."E-Mail")
                {
                    Caption = 'Email';
                }
                field(stateCode; Rec."State Code")
                {
                    Caption = 'State Code';
                }
                field(pANNo; Rec."P.A.N. No.")
                {
                    Caption = 'P.A.N. No.';
                }
                field(gstVendorType; Rec."GST Vendor Type")
                {
                    Caption = 'GST Vendor Type';
                }
                field(gstRegistrationNo; Rec."GST Registration No.")
                {
                    Caption = 'GST Registration No.';
                }
                field(paymentTermsCode; Rec."Payment Terms Code")
                {
                    Caption = 'Payment Terms Code';
                }
                field(globalDimension1Code; Rec."Global Dimension 1 Code")
                {
                    Caption = 'Global Dimension 1 Code';
                }
                // field(globalDimension2Code; Rec."Global Dimension 2 Code")
                // {
                //     Caption = 'Global Dimension 2 Code';
                // }
                field(msmeNo; Rec."MSME No.")
                {
                    Caption = 'MSME No.';
                }
                field(msmeType; Rec."MSME Type")
                {
                    Caption = 'MSME Type';
                }
                // field(hisType; Rec."HIS Type")
                // {
                //     Caption = 'HIS Type';
                // }
                field(typeOfEnterprises; Rec."Type Of Enterprises")
                {
                    Caption = 'Type Of Enterprises';
                }
                field(activityType; Rec."Activity Type")
                {
                    Caption = 'Activity Type';
                }
                field(genBusPostingGroup; Rec."Gen. Bus. Posting Group")
                {
                    Caption = 'Gen. Bus. Posting Group';
                }
                field(vendorPostingGroup; Rec."Vendor Posting Group")
                {
                    Caption = 'Vendor Posting Group';
                }
                // field(applicationMethod; Rec."Application Method")
                // {
                //     Caption = 'Application Method';
                // }
                field(vcBankAccountName; Rec."VC Bank Account Name")
                {
                    Caption = 'Name 2';
                }
                field(bankAccountNo; Rec."Bank Account No.")
                {
                    Caption = 'Bank Account No.';
                }
                field(bankBranchNo; Rec."Bank Branch No.")
                {
                    Caption = 'Bank Branch No.';
                }
                field(bankPostCode; Rec."Bank Post Code")
                {
                    Caption = 'Bank Post Code';
                }
                field(bankCity; Rec."Bank City")
                {
                    Caption = 'Bank City';
                }
                field(ifscCode; Rec."IFSC Code")
                {
                    Caption = 'IFSC Code';
                }
                field(responseStatus; Rec."Response Status")
                {
                    Caption = 'Response Status';
                }
                field(responseMessage; Rec."Response Message")
                {
                    Caption = 'Response Message';
                }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Rec."Party Type" := Rec."Party Type"::Vendor;

        if Rec."GST Registration No." <> '' then
            Rec.Validate("GST Vendor Type", Rec."GST Vendor Type"::Registered)
        else
            Clear(Rec."GST Vendor Type");

        if IsDuplicateVendor() then
            Error(
                'Duplicate Entry. Vendor HIS Code %1 already exists.',
                Rec."HIS Code");

        Rec."Response Status" := 'Success';
        Rec."Response Message" := 'Vendor data received successfully.';

        exit(true);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec."Party Type" := Rec."Party Type"::Vendor;
        Rec."Gen. Bus. Posting Group" := 'GEN';
        //DuplicateCheck();
    end;

    local procedure IsDuplicateVendor(): Boolean
    var
        RevenueStaging: Record "E3 HIS Master Staging";
    begin
        RevenueStaging.Reset();
        RevenueStaging.SetRange(
            "Party Type",
            RevenueStaging."Party Type"::Vendor);

        RevenueStaging.SetRange(
            "HIS Code",
            Rec."HIS Code");

        exit(RevenueStaging.FindFirst());
    end;

    local procedure DuplicateCheck()
    var
        RevenueStaging: Record "E3 HIS Master Staging";
    begin
        //RevenueStaging.SetFilter("Entry No.", '<>%1', Rec."Entry No.");
        RevenueStaging.SetRange("Party Type", Rec."Party Type"::Vendor);
        RevenueStaging.SetRange("HIS Code", Rec."HIS Code");
        if not RevenueStaging.IsEmpty then
            error('Duplicate Entry');
    end;
}
