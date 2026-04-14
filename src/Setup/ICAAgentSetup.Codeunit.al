codeunit 50106 "ICA Agent Setup"
{
    Access = Internal;
    InherentEntitlements = X;
    InherentPermissions = X;

    procedure GetInitials(): Text[4]
    begin
        exit(AgentInitialsLbl);
    end;

    procedure GetDisplayName(): Text[80]
    begin
        exit(AgentDisplayNameLbl);
    end;

    procedure GetSetupPageId(): Integer
    begin
        exit(Page::"ICA Setup Dialog");
    end;

    procedure GetSummaryPageId(): Integer
    begin
        exit(Page::"ICA KPI");
    end;

    [NonDebuggable]
    procedure GetInstructions(): SecretText
    var
        Instructions: Text;
    begin
        Instructions := NavApp.GetResourceAsText('InventoryCheckAgentPrompt.txt', TextEncoding::UTF8);
        exit(Instructions);
    end;

    procedure GetDefaultProfile(var TempAllProfile: Record "All Profile" temporary)
    var
        CurrentModuleInfo: ModuleInfo;
    begin
        NavApp.GetCurrentModuleInfo(CurrentModuleInfo);
        Agent.PopulateDefaultProfile(DefaultProfileTok, CurrentModuleInfo.Id, TempAllProfile);
    end;

    procedure GetDefaultAccessControls(var TempAccessControlBuffer: Record "Access Control Buffer" temporary)
    var
        CurrentModuleInfo: ModuleInfo;
    begin
        NavApp.GetCurrentModuleInfo(CurrentModuleInfo);
        Clear(TempAccessControlBuffer);
        // TODO: Replace SUPER (DATA) with scoped permission sets (e.g. D365 READ + ICA Full Access)
        TempAccessControlBuffer."Company Name" := CopyStr(CompanyName(), 1, MaxStrLen(TempAccessControlBuffer."Company Name"));
        TempAccessControlBuffer.Scope := TempAccessControlBuffer.Scope::System;
        TempAccessControlBuffer."App ID" := CurrentModuleInfo.Id;
        TempAccessControlBuffer."Role ID" := DefaultPermissionSetTok;
        TempAccessControlBuffer.Insert();
    end;

    procedure EnsureSetupExists(UserSecurityID: Guid)
    var
        ICASetup: Record "ICA Setup";
    begin
        ICASetup.GetOrCreate(UserSecurityID);
    end;

    var
        Agent: Codeunit Agent;
        DefaultProfileTok: Label 'ICA Inventory Check Agent', Locked = true;
        DefaultPermissionSetTok: Label 'SUPER (DATA)', Locked = true;
        AgentInitialsLbl: Label 'ICA', MaxLength = 4;
        AgentDisplayNameLbl: Label 'Inventory Check Agent';
}
