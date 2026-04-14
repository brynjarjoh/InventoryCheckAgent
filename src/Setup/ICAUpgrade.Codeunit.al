codeunit 50107 "ICA Upgrade"
{
    Subtype = Upgrade;
    Access = Internal;
    InherentEntitlements = X;
    InherentPermissions = X;

    trigger OnUpgradePerDatabase()
    begin
        UpgradeAgentInstructions();
    end;

    local procedure UpgradeAgentInstructions()
    var
        ICASetup: Record "ICA Setup";
        Agent: Codeunit Agent;
        ICAAgentSetup: Codeunit "ICA Agent Setup";
    begin
        if not ICASetup.FindSet() then
            exit;

        repeat
            Agent.SetInstructions(ICASetup."User Security ID", ICAAgentSetup.GetInstructions());
        until ICASetup.Next() = 0;
    end;
}
