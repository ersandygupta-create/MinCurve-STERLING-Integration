pageextension 50087 "E3 Indent Workflows" extends Workflows
{
    actions
    {
        addlast(Process)
        {
            action(AddBudgetTemplate)
            {
                ApplicationArea = All;
                Caption = 'Add Budget Template';
                Image = Import;
                ToolTip = 'Registers the Budget Approval Workflow template.';

                trigger OnAction()
                var
                    WorkflowSetup: Codeunit "Workflow Setup";
                begin
                    WorkflowSetup.InitWorkflow();
                end;
            }
            action(AddIndentTemplate)
            {
                ApplicationArea = All;
                Caption = 'Add Indent Template';
                Image = Import;
                ToolTip = 'Add Indent Workflow Template.';
                Visible = ReqTemplateVisible;

                trigger OnAction()
                var
                    E3ApprovalMgmt: Codeunit "E3 Indent Approval Mgmt.";
                    WorkflowSetup: Codeunit "Workflow Setup";
                begin
                    if E3ApprovalMgmt.IndentApprovalWorkflowTemplateExists() then
                        exit;

                    WorkflowSetup.InitWorkflow();
                    E3ApprovalMgmt.InsertIndentApprovalWorkflowTemplate();
                    ReqTemplateVisible := not E3ApprovalMgmt.IndentApprovalWorkflowTemplateExists();
                    CurrPage.Update(false);
                end;

            }
        }
        addlast(Category_Process)
        {
            actionref(AddIndentTemplate_Promoted; AddIndentTemplate)
            {
            }
        }
    }
    trigger OnOpenPage()
    var
        E3ApprovalMgmt: Codeunit "E3 Indent Approval Mgmt.";
    begin
        ReqTemplateVisible := not E3ApprovalMgmt.IndentApprovalWorkflowTemplateExists();
    end;

    var
        ReqTemplateVisible: Boolean;

}
