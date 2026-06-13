# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Is

A Microsoft Dynamics 365 Business Central AL extension that implements an AI agent for processing inventory check requests from email. It is a demo/playground app targeting BC platform 27.0.0.0, runtime 16.0, Cloud only.

## Development Setup

This is an AL Language project. Development requires:
- VS Code with the [AL Language extension](https://marketplace.visualstudio.com/items?itemName=ms-dynamics-smb.al)
- Access to a Business Central sandbox environment

**Download symbols:** `Ctrl+Shift+P` → `AL: Download Symbols`
**Publish to BC:** `Ctrl+F5` (publishes without debugging) or `F5` (with debugging)

The `.alpackages/` and `.snapshots/` directories are gitignored and hold downloaded symbols — never commit them.

## Architecture

The extension implements the BC Agent framework by registering a new `Agent Metadata Provider` enum value (`ICA Inventory Check Agent`) that wires up three interfaces: `IAgentMetadata`, `IAgentFactory`, and `IAgentTaskExecution`. This is the mandatory entry point for any BC agent.

### Email → Agent Task Pipeline

```
Email Inbox → ICA Retrieve Emails → Agent Task (+ Agent Task Message)
                                          ↓
                                    AI Agent processes
                                          ↓
Agent Task Message (Output, Reviewed) → ICA Send Replies → Email reply sent
```

- **`ICA Retrieve Emails` (Codeunit 50100):** Reads unread emails via `Email.RetrieveEmails()`, stores them in `ICA Email`, and creates `Agent Task` records using `AgentTaskBuilder`. Email threads map to a single Agent Task via `Conversation Id` as the external ID — subsequent emails in the same thread are added as new messages to the existing task.
- **`ICA Send Replies` (Codeunit 50101):** Scans for `Agent Task Message` records with `Status = Reviewed` and `Type = Output`, then sends them as email replies using `Email.ReplyAll()`. Sent messages are recorded in `ICA Sent Message` to prevent duplicate sends.
- **`ICA Job Queue Handler` (Codeunit 50105):** Runs both codeunits above every minute via a recurring Job Queue Entry. Enabled/disabled automatically when `ICA Setup."Email Monitoring Enabled"` or `State` changes.

### Agent Instructions

The AI prompt lives in `Resources/InventoryCheckAgentPrompt.txt` and is loaded as a BC resource via `NavApp.GetResourceAsText()` in `ICA Agent Setup.GetInstructions()`. The instructions are pushed to the agent user via `Agent.SetInstructions()` on install (`ICA Install`) and on upgrade (`ICA Upgrade`). **Changing the prompt file requires publishing a new version** — the upgrade codeunit propagates it automatically.

### Setup & Lifecycle

- `ICA Install` (subtype Install): Registers the `Copilot Capability` enum value and sets agent instructions.
- `ICA Upgrade` (subtype Upgrade): Re-pushes agent instructions to all existing setups on version upgrade.
- `ICA Setup` table is `DataPerCompany = false` — configuration applies cross-company. Keyed by `User Security ID` (the agent user's GUID).
- The agent user is created programmatically via `ICAInstall.CreateInventoryCheckAgent()` using username `INVENTORY_AGENT`. Currently assigns `SUPER (DATA)` permissions — there is a TODO to replace this with scoped permission sets.

### Object ID Range

All custom objects use IDs 50100–50199. Currently used: Tables 50100–50102, Pages 50100–50105, Codeunits 50100–50108, PermissionSet 50100.

## Key Conventions

- **Namespace:** All files use `namespace Demo.Agent.InventoryCheckAgent;`
- **Feature flag:** `"NoImplicitWith"` is enabled in `app.json` — always use explicit `Rec.` or variable prefix.
- **Access:** All objects are `Access = Internal` with `InherentEntitlements = X` and `InherentPermissions = X`.
- **Email deduplication:** `ICA Email` prevents reprocessing inbound emails; `ICA Sent Message.IsMessageAlreadySent()` prevents duplicate outbound sends.
- **Agent task message content:** Formatted as `<b>Subject:</b> %1<br/><b>Body:</b> %2` before being passed to the agent.
- **Email replies:** Always HTML format (`true`), sent as Reply All to the original message's `External ID`.
