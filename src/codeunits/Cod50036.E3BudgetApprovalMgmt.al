codeunit 50036 "E3 Budget Approval Mgmt."
{
    [IntegrationEvent(false, false)]
    procedure OnSendBudgetDocForApproval(var E3BudgetHeader: Record "E3 Budget Header")
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnCancelBudgetApprovalRequest(var E3BudgetHeader: Record "E3 Budget Header")
    begin
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"E3 Budget Approval Mgmt.", 'OnSendBudgetDocForApproval', '', false, false)]
    local procedure RunWorkflowOnSendBudgetDocForApproval(var E3BudgetHeader: Record "E3 Budget Header")
    var
        WorkflowManagement: Codeunit "Workflow Management";
    begin
        WorkflowManagement.HandleEvent(RunWorkflowOnSendBudgetDocForApprovalCode(), E3BudgetHeader);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"E3 Budget Approval Mgmt.", 'OnCancelBudgetApprovalRequest', '', false, false)]
    local procedure RunWorkflowOnCancelBudgetApprovalRequest(var E3BudgetHeader: Record "E3 Budget Header")
    var
        WorkflowManagement: Codeunit "Workflow Management";
    begin
        WorkflowManagement.HandleEvent(RunWorkflowOnCancelBudgetApprovalRequestCode(), E3BudgetHeader);
    end;

    local procedure RunWorkflowOnSendBudgetDocForApprovalCode(): Code[128]
    begin
        exit(UpperCase('RunWorkflowOnSendBudgetDocForApproval'));
    end;

    local procedure RunWorkflowOnCancelBudgetApprovalRequestCode(): Code[128]
    begin
        exit(UpperCase('RunWorkflowOnCancelBudgetApprovalRequest'));
    end;

    local procedure InsertBudgetDetailReqPageFields()
    var
        E3BudgetHeader: Record "E3 Budget Header";
        WorkflowRequestPageHandling: Codeunit "Workflow Request Page Handling";
    begin
        WorkflowRequestPageHandling.InsertDynReqPageField(Database::"E3 Budget Header", E3BudgetHeader.FieldNo("Document No."));
        WorkflowRequestPageHandling.InsertDynReqPageField(Database::"E3 Budget Header", E3BudgetHeader.FieldNo("Financial Year"));
        WorkflowRequestPageHandling.InsertDynReqPageField(Database::"E3 Budget Header", E3BudgetHeader.FieldNo(Status));
    end;

    local procedure InsertBudgetLineReqPageFields()
    var
        BudgetLines: Record "E3 Budget Line";
        WorkflowRequestPageHandling: Codeunit "Workflow Request Page Handling";
    begin
        WorkflowRequestPageHandling.InsertDynReqPageField(Database::"E3 Budget Line", BudgetLines.FieldNo("Document No."));
        WorkflowRequestPageHandling.InsertDynReqPageField(Database::"E3 Budget Line", BudgetLines.FieldNo("Unit Code"));
    end;

    local procedure InsertBudgetApprovalWorkflowDetails(var Workflow: Record Workflow)
    var
        WorkflowStepArgument: Record "Workflow Step Argument";
        E3BudgetHeader: Record "E3 Budget Header";
        WorkflowSetup: Codeunit "Workflow Setup";
        BlankDateFormula: DateFormula;
    begin
        WorkflowSetup.InitWorkflowStepArgument(WorkflowStepArgument, WorkflowStepArgument."Approver Type"::Approver, WorkflowStepArgument."Approver Limit Type"::"Approver Chain", 0, '', BlankDateFormula, true);
        WorkflowSetup.InsertDocApprovalWorkflowSteps(Workflow, BuildBudgetConditions(E3BudgetHeader.Status::Open), RunWorkflowOnSendBudgetDocForApprovalCode(), BuildBudgetConditions(E3BudgetHeader.Status::"Pending Approval"), RunWorkflowOnCancelBudgetApprovalRequestCode(), WorkflowStepArgument, true);
    end;

    local procedure BuildBudgetConditions(Status: Enum "Approval Status"): Text
    var
        E3BudgetHeader: Record "E3 Budget Header";
        BudgetLines: Record "E3 Budget Line";
        WorkflowSetup: Codeunit "Workflow Setup";
        BudgetCondnTxt: label '<?xml version="1.0" encoding="utf-8" standalone="yes"?><ReportParameters><DataItems><DataItem name="Budget Header">%1</DataItem><DataItem name="Budget Line">%2</DataItem></DataItems></ReportParameters>', Comment = '%1 Header, %2 Line';
    begin
        if Status = Status::Open then
            E3BudgetHeader.SetFilter(Status, '%1|%2', Status::Open, Status::Created)
        else
            E3BudgetHeader.SetRange(Status, Status);
        exit(StrSubstNo(BudgetCondnTxt, WorkflowSetup.Encode(E3BudgetHeader.GetView(FALSE)), WorkflowSetup.Encode(BudgetLines.GetView(FALSE))));
    end;

    local procedure GetBudgetCategoryCode(): Code[20]
    begin
        exit('BUDGET');
    end;

    local procedure IsBudgetApprovalsWorkflowEnabled(var E3BudgetHeader: Record "E3 Budget Header"): Boolean
    var
        WorkflowManagement: Codeunit "Workflow Management";
    begin
        if not IsDraft(E3BudgetHeader) then
            exit(false);
        exit(WorkflowManagement.CanExecuteWorkflow(E3BudgetHeader, RunWorkflowOnSendBudgetDocForApprovalCode()));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Event Handling", 'OnAddWorkflowEventsToLibrary', '', false, false)]
    local procedure AddBudgetEventsToLibrary()
    var
        WorkflowEventhandling: Codeunit "Workflow Event Handling";
        BudgetDocSendForApprovalEventDescTxt: Label 'Approval of a budget is requested.';
        BudgetDocApprReqCancelledEventDescTxt: Label 'An approval request for a budget is canceled.';
    begin
        WorkflowEventhandling.AddEventToLibrary(RunWorkflowOnSendBudgetDocForApprovalCode(), Database::"E3 Budget Header", BudgetDocSendForApprovalEventDescTxt, 0, false);
        WorkflowEventhandling.AddEventToLibrary(RunWorkflowOnCancelBudgetApprovalRequestCode(), Database::"E3 Budget Header", BudgetDocApprReqCancelledEventDescTxt, 0, false);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Event Handling", 'OnAddWorkflowEventPredecessorsToLibrary', '', false, false)]
    local procedure AddBudgetPredecessors(EventFunctionName: Code[128])
    var
        WorkflowEventHandling: Codeunit "Workflow Event Handling";
    begin
        case EventFunctionName of
            RunWorkflowOnCancelBudgetApprovalRequestCode():
                WorkflowEventHandling.AddEventPredecessor(RunWorkflowOnCancelBudgetApprovalRequestCode(), RunWorkflowOnSendBudgetDocForApprovalCode());
            WorkflowEventHandling.RunWorkflowOnApproveApprovalRequestCode():
                WorkflowEventHandling.AddEventPredecessor(WorkflowEventHandling.RunWorkflowOnApproveApprovalRequestCode(), RunWorkflowOnSendBudgetDocForApprovalCode());
            WorkflowEventHandling.RunWorkflowOnRejectApprovalRequestCode():
                WorkflowEventHandling.AddEventPredecessor(WorkflowEventHandling.RunWorkflowOnRejectApprovalRequestCode(), RunWorkflowOnSendBudgetDocForApprovalCode());
            WorkflowEventHandling.RunWorkflowOnDelegateApprovalRequestCode():
                WorkflowEventHandling.AddEventPredecessor(WorkflowEventHandling.RunWorkflowOnDelegateApprovalRequestCode(), RunWorkflowOnSendBudgetDocForApprovalCode());
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Response Handling", 'OnOpenDocument', '', false, false)]
    local procedure BudgetOpen(RecRef: RecordRef; var Handled: Boolean)
    var
        E3BudgetHeader: Record "E3 Budget Header";
    begin
        if RecRef.Number = Database::"E3 Budget Header" then begin
            RecRef.SetTable(E3BudgetHeader);
            E3BudgetHeader.Validate(Status, E3BudgetHeader.Status::Open);
            E3BudgetHeader.Modify(true);
            Handled := true;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Response Handling", 'OnReleaseDocument', '', false, false)]
    local procedure BudgetRelease(RecRef: RecordRef; var Handled: Boolean)
    var
        ApprovalEntry: Record "Approval Entry";
        E3BudgetHeader: Record "E3 Budget Header";
    begin
        if RecRef.Number <> Database::"E3 Budget Header" then
            exit;

        Handled := true;
        RecRef.SetTable(E3BudgetHeader);
        E3BudgetHeader.LockTable();
        E3BudgetHeader.Get(E3BudgetHeader."Entry No.");
        if E3BudgetHeader.Status = E3BudgetHeader.Status::Posted then
            exit;

        ApprovalEntry.SetRange("Record ID to Approve", E3BudgetHeader.RecordId());
        ApprovalEntry.SetFilter(Status, '%1|%2', ApprovalEntry.Status::Created, ApprovalEntry.Status::Open);
        if not ApprovalEntry.IsEmpty() then
            exit;

        E3BudgetHeader.Validate(Status, E3BudgetHeader.Status::Posted);
        E3BudgetHeader."Posted At" := CurrentDateTime();
        E3BudgetHeader."Posted By" := CopyStr(UserId(), 1, MaxStrLen(E3BudgetHeader."Posted By"));
        E3BudgetHeader.Modify(true);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Response Handling", 'OnAddWorkflowResponsePredecessorsToLibrary', '', false, false)]
    local procedure AddResponseHandlingForBudget(ResponseFunctionName: Code[128])
    var
        WorkflowResponseHandling: Codeunit "Workflow Response Handling";
    begin
        case ResponseFunctionName of
            WorkflowResponseHandling.CreateApprovalRequestsCode(),
            WorkflowResponseHandling.RestrictRecordUsageCode():
                WorkflowResponseHandling.AddResponsePredecessor(ResponseFunctionName, RunWorkflowOnSendBudgetDocForApprovalCode());
            WorkflowResponseHandling.SetStatusToPendingApprovalCode():
                WorkflowResponseHandling.AddResponsePredecessor(WorkflowResponseHandling.SetStatusToPendingApprovalCode(), RunWorkflowOnSendBudgetDocForApprovalCode());
            WorkflowResponseHandling.SendApprovalRequestForApprovalCode():
                WorkflowResponseHandling.AddResponsePredecessor(WorkflowResponseHandling.SendApprovalRequestForApprovalCode(), RunWorkflowOnSendBudgetDocForApprovalCode());
            WorkflowResponseHandling.CancelAllApprovalRequestsCode():
                WorkflowResponseHandling.AddResponsePredecessor(WorkflowResponseHandling.CancelAllApprovalRequestsCode(), RunWorkflowOnCancelBudgetApprovalRequestCode());
            WorkflowResponseHandling.OpenDocumentCode():
                WorkflowResponseHandling.AddResponsePredecessor(WorkflowResponseHandling.OpenDocumentCode(), RunWorkflowOnCancelBudgetApprovalRequestCode());
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Request Page Handling", 'OnAfterAssignEntitiesToWorkflowEvents', '', false, false)]
    local procedure AssignBudgetEntityToWorkflow()
    var
        WorkflowRequestPageHandling: Codeunit "Workflow Request Page Handling";
    begin
        WorkflowRequestPageHandling.AssignEntityToWorkflowEvent(Database::"E3 Budget Header", BudgetDocumentCodeTxt);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Request Page Handling", 'OnAfterInsertRequestPageEntities', '', false, false)]
    local procedure BudgetAfterInsertRequestPageEntities()
    var
        WorkflowRequestPageHandling: Codeunit "Workflow Request Page Handling";
        BudgetDocumentDescTxt: Label 'Budget Document';
    begin
        WorkflowRequestPageHandling.InsertReqPageEntity(BudgetDocumentCodeTxt, BudgetDocumentDescTxt, Database::"E3 Budget Header", Database::"E3 Budget Line");
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Request Page Handling", 'OnAfterInsertRequestPageFields', '', false, false)]
    local procedure BudgetOnAfterInsertRequestPageFields()
    begin
        InsertBudgetDetailReqPageFields();
        InsertBudgetLineReqPageFields();
    end;

    local procedure InsertBudgetApprovalWorkflowTemplate()
    var
        Workflow: Record Workflow;
        WorkflowSetup: Codeunit "Workflow Setup";
        BudgetApprWorkflowCodeTxt: Label 'BUDGETAPW', Locked = true;
        BudgetApprWorkflowDescTxt: Label 'Budget Approval Workflow';
    begin
        if Workflow.Get(WorkflowSetup.GetWorkflowTemplateCode(BudgetApprWorkflowCodeTxt)) then
            exit;

        InsertBudgetWorkflowTableRelations();
        WorkflowSetup.InsertWorkflowTemplate(Workflow, BudgetApprWorkflowCodeTxt, BudgetApprWorkflowDescTxt, GetBudgetCategoryCode());
        InsertBudgetApprovalWorkflowDetails(Workflow);
        WorkflowSetup.MarkWorkflowAsTemplate(Workflow);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Setup", 'OnAddWorkflowCategoriesToLibrary', '', false, false)]
    local procedure AddBudgetWorkflowCategory()
    var
        WorkflowSetup: Codeunit "Workflow Setup";
        BudgetDocCategoryDescTxt: Label 'Budget Document';
    begin
        WorkflowSetup.InsertWorkflowCategory(GetBudgetCategoryCode(), BudgetDocCategoryDescTxt);
    end;

    local procedure InsertBudgetWorkflowTableRelations()
    var
        ApprovalEntry: Record "Approval Entry";
        BudgetHeader: Record "E3 Budget Header";
        BudgetLine: Record "E3 Budget Line";
        WorkflowSetup: Codeunit "Workflow Setup";
    begin
        WorkflowSetup.InsertTableRelation(Database::"E3 Budget Header", 0, Database::"Approval Entry", ApprovalEntry.FieldNo("Record ID to Approve"));
        WorkflowSetup.InsertTableRelation(Database::"E3 Budget Header", BudgetHeader.FieldNo("Document No."), Database::"E3 Budget Line", BudgetLine.FieldNo("Document No."));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Workflow Setup", 'OnAfterInitWorkflowTemplates', '', false, false)]
    local procedure RegisterBudgetWorkflowTemplate()
    begin
        InsertBudgetApprovalWorkflowTemplate();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnSetStatusToPendingApproval', '', false, false)]
    local procedure BudgetApprovalToPendingApproval(RecRef: RecordRef; var IsHandled: Boolean; var Variant: Variant)
    var
        E3BudgetHeader: Record "E3 Budget Header";
    begin
        case RecRef.Number of
            Database::"E3 Budget Header":
                begin
                    RecRef.SetTable(E3BudgetHeader);
                    E3BudgetHeader.Validate(Status, E3BudgetHeader.Status::"Pending Approval");
                    E3BudgetHeader.Modify(true);
                    Variant := E3BudgetHeader;
                    IsHandled := true;
                end;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Approvals Mgmt.", 'OnPopulateApprovalEntryArgument', '', false, false)]
    local procedure PopulateBudgetEntryArgument(var ApprovalEntryArgument: Record "Approval Entry"; var RecRef: RecordRef; WorkflowStepInstance: Record "Workflow Step Instance")
    var
        E3BudgetHeader: Record "E3 Budget Header";
    begin
        case RecRef.Number of
            Database::"E3 Budget Header":
                begin
                    RecRef.SetTable(E3BudgetHeader);
                    ApprovalEntryArgument."Document No." := E3BudgetHeader."Document No.";
                    E3BudgetHeader.CalcFields("Total Budget");
                    ApprovalEntryArgument.Amount := E3BudgetHeader."Total Budget";
                    ApprovalEntryArgument."Amount (LCY)" := E3BudgetHeader."Total Budget";
                end;
        end;
    end;

    procedure SendApprovalRequest(var BudgetHeader: Record "E3 Budget Header")
    var
        BudgetLine: Record "E3 Budget Line";
        NoWorkflowErr: Label 'Enable a Budget Approval Workflow for this budget before sending it for approval.';
        NoLinesErr: Label 'Add at least one budget line before sending the budget for approval.';
    begin
        BudgetHeader.LockTable();
        BudgetHeader.Get(BudgetHeader."Entry No.");
        if not IsBudgetApprovalsWorkflowEnabled(BudgetHeader) then
            Error(NoWorkflowErr);

        BudgetLine.SetRange("Document No.", BudgetHeader."Document No.");
        if BudgetLine.IsEmpty() then
            Error(NoLinesErr);

        OnSendBudgetDocForApproval(BudgetHeader);
    end;

    procedure CancelApprovalRequest(var BudgetHeader: Record "E3 Budget Header")
    var
        NoCancelWorkflowErr: Label 'No enabled Budget workflow can cancel this approval request.';
    begin
        BudgetHeader.LockTable();
        BudgetHeader.Get(BudgetHeader."Entry No.");
        BudgetHeader.TestField(Status, BudgetHeader.Status::"Pending Approval");

        OnCancelBudgetApprovalRequest(BudgetHeader);
        BudgetHeader.Get(BudgetHeader."Entry No.");
        if not IsDraft(BudgetHeader) then
            Error(NoCancelWorkflowErr);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Page Management", 'OnAfterGetPageID', '', false, false)]
    local procedure ResolveBudgetPage(var RecordRef: RecordRef; var PageID: Integer; ForceListPage: Boolean)
    begin
        if RecordRef.Number <> Database::"E3 Budget Header" then
            exit;

        if ForceListPage then
            PageID := Page::"E3 Budget List"
        else
            PageID := Page::"E3 Budget Card";
    end;

    procedure IsDraft(BudgetHeader: Record "E3 Budget Header"): Boolean
    begin
        exit(BudgetHeader.Status in [BudgetHeader.Status::Created, BudgetHeader.Status::Open]);
    end;

    var
        BudgetDocumentCodeTxt: Label 'BUDGETDOC', Locked = true;
}
