codeunit 50103 "ICA Agent Metadata" implements IAgentMetadata
{
    Access = Internal;

    procedure GetDisplayName(): Text[80]
    begin
        exit(ICAAgentSetup.GetDisplayName());
    end;

    procedure GetInitials(AgentUserId: Guid): Text[4]
    begin
        exit(ICAAgentSetup.GetInitials());
    end;

    procedure GetSetupPageId(AgentUserId: Guid): Integer
    begin
        exit(ICAAgentSetup.GetSetupPageId());
    end;

    procedure GetSummaryPageId(AgentUserId: Guid): Integer
    begin
        exit(ICAAgentSetup.GetSummaryPageId());
    end;

    procedure GetAgentTaskMessagePageId(AgentUserId: Guid): Integer
    begin
        exit(Page::"Agent Task Message Card");
    end;

    procedure GetAgentAnnotations(AgentUserId: Guid; var Annotations: Record "Agent Annotation")
    begin
        Clear(Annotations);
    end;

    procedure GetAgentTaskMessagePageId(AgentUserId: Guid; MessageId: Guid): Integer
    begin
        exit(Page::"Agent Task Message Card");
    end;

    var
        ICAAgentSetup: Codeunit "ICA Agent Setup";
}
