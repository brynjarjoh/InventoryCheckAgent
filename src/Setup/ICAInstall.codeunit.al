codeunit 50102 "ICA Install"
{
    Subtype = Install;
    Access = Internal;
    InherentEntitlements = X;
    InherentPermissions = X;

    trigger OnInstallAppPerDatabase()
    var
        ICASetup: Record "ICA Setup";
    begin
        RegisterCapability();

        if not ICASetup.FindSet() then
            exit;

        repeat
            InstallAgentInstructions(ICASetup);
        until ICASetup.Next() = 0;
    end;

    local procedure InstallAgentInstructions(var ICASetup: Record "ICA Setup")
    var
        Agent: Codeunit Agent;
        ICAAgentSetup: Codeunit "ICA Agent Setup";
    begin
        Agent.SetInstructions(ICASetup."User Security ID", ICAAgentSetup.GetInstructions());
    end;

    local procedure RegisterCapability()
    var
        CopilotCapability: Codeunit "Copilot Capability";
        LearnMoreUrlTxt: Label 'https://go.microsoft.com/fwlink/?linkid=2281481', Locked = true;
    begin
        if not CopilotCapability.IsCapabilityRegistered(Enum::"Copilot Capability"::"Inventory Check Agent") then
            CopilotCapability.RegisterCapability(
                Enum::"Copilot Capability"::"Inventory Check Agent",
                Enum::"Copilot Availability"::"Early Preview",
                "Copilot Billing Type"::"Microsoft Billed",
                LearnMoreUrlTxt);
    end;

    procedure CreateInventoryCheckAgent()
    var
        Agent: Codeunit Agent;
        ICAAgentSetup: Codeunit "ICA Agent Setup";
        ICASetup: Record "ICA Setup";
        TempAgentAccessControl: Record "Agent Access Control" temporary;
        AgentUserSecurityID: Guid;
        UserName: Code[50];
    begin
        UserName := 'INVENTORY_AGENT';

        if ICASetup.FindFirst() then
            if not IsNullGuid(ICASetup."User Security ID") then begin
                Agent.SetInstructions(ICASetup."User Security ID", ICAAgentSetup.GetInstructions());
                exit;
            end;

        TempAgentAccessControl.Init();
        TempAgentAccessControl."User Security ID" := UserSecurityId();
        TempAgentAccessControl."Can Configure Agent" := true;
        TempAgentAccessControl."Company Name" := CompanyName();
        TempAgentAccessControl.Insert();

        AgentUserSecurityID := Agent.Create(
            Enum::"Agent Metadata Provider"::"ICA Inventory Check Agent",
            UserName,
            'Inventory Check Agent',
            TempAgentAccessControl);

        Agent.SetInstructions(AgentUserSecurityID, ICAAgentSetup.GetInstructions());
        AssignAgentProfile(AgentUserSecurityID);

        ICASetup.DeleteAll();
        ICASetup.Init();
        ICASetup."User Security ID" := AgentUserSecurityID;
        ICASetup.Insert(true);
    end;

    local procedure AssignAgentProfile(AgentUserSecurityID: Guid)
    var
        Agent: Codeunit Agent;
        AllProfile: Record "All Profile";
    begin
        AllProfile.SetRange("Profile ID", 'ICA Inventory Check Agent');
        if not AllProfile.FindFirst() then
            exit;

        Agent.SetProfile(AgentUserSecurityID, AllProfile."Profile ID", AllProfile."App ID");
    end;
}
