codeunit 50035 "E3 Settlement Posting"
{
    TableNo = "Job Queue Entry";

    trigger OnRun()
    var
        IntegrationSetup: Record "E3 HIS Integartion Setup";
        SettlementHeader: Record "E3 Settlement Header";
        PendingSettlement: Record "E3 Settlement Header";
        PendingLine: Record "E3 Settlement Line";
    begin
        IntegrationSetup.Get();
        if not (IntegrationSetup."Integration Enabled" and IntegrationSetup."Settlement Creation Enabled") then
            exit;

        PendingSettlement.SetRange(IsCreated, false);
        if PendingSettlement.FindSet() then
            repeat
                PendingLine.SetRange("Document No.", PendingSettlement."Document No.");
                if (PendingSettlement."No. of Lines" > 0) and
                   (PendingLine.Count() >= PendingSettlement."No. of Lines")
                then begin
                    SettlementHeader := PendingSettlement;
                    PostSettlement(SettlementHeader);
                    Commit();
                end;
            until PendingSettlement.Next() = 0;
    end;

    procedure CreateSettlementJournal(var SettlementHeader: Record "E3 Settlement Header")
    var
        IntegrationMgmt: Codeunit "E3 HIS Integration Mgmt.";
        JournalLine: Record "Gen. Journal Line";
        JournalReadyMsg: Label 'The general journal for settlement %1 is ready to post.';
    begin
        if IntegrationMgmt.InitGenJnlLineSettlementStaging(SettlementHeader, JournalLine) then
            Message(JournalReadyMsg, SettlementHeader."Document No.");
    end;

    [CommitBehavior(CommitBehavior::Error)]
    procedure PostSettlement(var SettlementHeader: Record "E3 Settlement Header")
    var
        IntegrationMgmt: Codeunit "E3 HIS Integration Mgmt.";
        JournalLine: Record "Gen. Journal Line";
    begin
        if not IntegrationMgmt.InitGenJnlLineSettlementStaging(SettlementHeader, JournalLine) then
            exit;

        PostSettlementJournal(JournalLine);
        SettlementHeader.IsCreated := true;
        SettlementHeader.Modify(true);
    end;

    local procedure PostSettlementJournal(var JournalLine: Record "Gen. Journal Line")
    var
        PostBatch: Codeunit "Gen. Jnl.-Post Batch";
    begin
        JournalLine.FindFirst();
        PostBatch.SetSuppressCommit(true);
        PostBatch.Run(JournalLine);
    end;
}
