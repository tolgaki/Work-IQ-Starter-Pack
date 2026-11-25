# Content Creation Instructions
## Version 2: Generate Documents and Connected Dynamics Data

Use this prompt to produce three coordinated deliverables:
1. Demo documents, meeting transcripts and agendas, email threads (including shared mailbox threads), and Teams conversations (channel threads, one-on-one chats, group chats, and meeting companion chats) under `Content/Documents/<DemoName>/`.
2. `Content/content.json`, containing the matching `Sites` configuration for those artifacts.
3. `Content/contentDynamics.json`, containing the connected Dynamics 365 Sales and Customer Service (D365 Sales & CS) demo records, together with the existing data consumed by Dynamics 365 Finance and Operations (D365 F&O).

All paths in these instructions are relative to the repository root. Read the current `Content/contentDynamics.json` before generating anything. It is both the concrete schema reference and the authoritative demo-data baseline. Do not generate a second unrelated set of Dynamics records, overwrite the baseline with an empty template, or change existing IDs simply to regenerate content. Do not write tenant-specific selections into either source JSON file; `Content/content.custom.json` is installer-generated output.

Preserve the original prompt's document-generation requirements and all four demos. The Dynamics requirements below extend Demo 4, Unified Business Data. Generate Leads, Opportunities, Quotes, Orders, Invoices, and Cases using the actual examples already in `Content/contentDynamics.json`, including their related Accounts, Contacts, Products, Units, Unit Groups, Price Lists, Emails, and Field Engagements. The repeated mention of Quotes does not mean creating a duplicate collection.

For Demo 4 customer transactions, the current Dynamics file's Product names and Product Numbers take precedence over the supplier-focused Product restrictions later in this prompt. Keep the supplier and regulatory rules for the procurement demos. Do not rename existing customer Products merely to force them into a supplier-service name, or invent additional Products for the existing sales transactions.


Use these product names for reference. Do not use any other names for products other than the ones listed here. 
ALLER-10 EU carton / ALLER-20 EU carton (HelioPack, sup-003)
ALLER stability and release testing program (Crescent GMP Labs, sup-005)
ALLER Phase II clinical supply kits (Orchid Clinical Supply, sup-007)
ALLER commercial and clinical temperature-controlled shipments (Valence Cold Chain, sup-008)
BP-ALLER biologic drug substance program (BluePeak Biologics, sup-009)
ALLER device and packaging sterilization lots (LumaSterile, sup-011)
ALLER process development and validation program (Pioneer, sup-012)
ALLER excipient and specialty ingredient supply (Evergreen Excipients, sup-013)
Regional OTC bundles (Atlas Regional Manufacturing, sup-014)
ALLER global regulatory support program (Signal Ridge, sup-015)

Use these names for suppliers and raw materials. Do not use any other names for suppliers or raw materials other than listed here.

| ID | Supplier | Type | Region | Products / Materials | Raw Materials | Active |
|---|---|---|---|---|---|---|
| sup-001 | Aster Ridge Biomanufacturing | Contract manufacturer | North America | ALLER-10 tablets, ALLER-20 tablets | — | true |
| sup-002 | Northstar Fill Finish | Contract manufacturer | North America | ALLER-INJ prefilled syringe program | — | true |
| sup-003 | HelioPack Pharma Services | Packaging partner | Europe | ALLER-10 EU carton, ALLER-20 EU carton | — | true |
| sup-004 | Meridian API Works | API supplier | Asia Pacific | AUR-API-7 active pharmaceutical ingredient | AUR-API-7 (active pharmaceutical ingredient), RM-72 (raw material precursor) | true |
| sup-005 | Crescent GMP Labs | Quality lab | North America | ALLER stability and release testing program | — | true |
| sup-006 | Summit Dose Manufacturing | Contract manufacturer | Europe | ALLER-CAP 25 mg, ALLER-CAP 50 mg | — | true |
| sup-007 | Orchid Clinical Supply | Clinical supply partner | North America | ALLER Phase II clinical supply kits | — | true |
| sup-008 | Valence Cold Chain Logistics | Logistics partner | Global | ALLER commercial and clinical temperature-controlled shipments | — | true |
| sup-009 | BluePeak Biologics | Contract manufacturer | North America | BP-ALLER biologic drug substance program | — | true |
| sup-010 | Keystone Device Assembly | Combination device partner | North America | ALLER auto-injector assembly | — | true |
| sup-011 | LumaSterile Services | Sterilization partner | Europe | ALLER device and packaging sterilization lots | — | true |
| sup-012 | Pioneer Process Development | Process development partner | North America | ALLER process development and validation program | — | true |
| sup-013 | Evergreen Excipients | Materials supplier | North America | ALLER excipient and specialty ingredient supply | Regulated excipient — lot EX-1026-A, Regulated excipient — lot EX-1026-B | true |
| sup-014 | Atlas Regional Manufacturing | Contract manufacturer | Latin America | ALLER-10 tablets, ALLER-20 tablets, regional OTC bundles | — | true |
| sup-015 | Signal Ridge Regulatory Services | Regulatory services partner | Global | ALLER global regulatory support program | — | true |

For financial investigation use the following table. Only use this data.
| Item | Type | Supplier | Product | Raw Materials | Source Reference |
|---|---|---|---|---|---|
| Deviation investigation | Invoice category / risk example | Northstar Fill Finish (sup-002) | ALLER-INJ prefilled syringe program | — | suppliers.json — invoice_categories, risk_examples ("deviation investigation billed without approval") |
| Contamination investigation | Invoice line (actual billed, disputed) | BluePeak Biologics (sup-009) | BP-ALLER biologic drug substance program | — | Invoice INV-SUP-009-2026-Q4-L004, ref DEV-BP-1026-SUPPLIER; scenario scn-sup-009-supplier-caused-investigation; issue_category: quality_deviation_charge; expected_decision_state: escalated |
| Rejected batch rework / investigation / restart charges | Policy clause (cross-supplier) | Applies broadly to contract manufacturers: Aster Ridge (sup-001), Northstar Fill Finish (sup-002), Summit Dose Manufacturing (sup-006), BluePeak Biologics (sup-009), Atlas Regional Manufacturing (sup-014) | ALLER-10/ALLER-20 tablets, ALLER-INJ, ALLER-CAP 25/50 mg, BP-ALLER, regional OTC bundles | — | policies/source-markdown/quality-release-billability-policy.md, Section 4 ("Rejected batches") |
| Fraud prevention | Narrative/industry framing (not a feature or supplier-specific) | N/A | N/A | N/A | modules/corpus/docs/waypoint-narrative-grounding.md ("fraud prevention" cited as a generic procure-to-pay business outcome) |

#### Regulatory agency naming
This demo may be provisioned for tenants in different geographic locations, so content must not name a specific real-world regulatory body (e.g. FDA, EMA, MHRA). Refer to it generically instead — "the regulatory authority" / "regulators" — everywhere a reviewing agency is mentioned (regulatory submission status, dosing claim language approval, etc.). Signal Ridge (the named regulatory support supplier above) is the only proper name to use in this context.

#### Timeline
Author the storyline on a consistent internal calendar (documents, meetings, emails, and chats should all reference the same dates and cross-reference the same events/decisions). The most recent event (typically the executive checkpoint) must not be dated later than "today" — every event needs to convert to a negative day-offset (see below), so nothing in the story can be scheduled in the future relative to whenever this gets installed.

Chat, channel, meeting chat, and email messages are checked one by one: the installer rejects any message dated later than the moment it runs. Do not use offset `0` (install day) for anything; date the last message of the storyline at offset `-1` or earlier. A message can talk about a future date ("the kits arrive on October 9") as long as the message itself is in the past.

## Content Configuration
Running this prompt should produce three coordinated outputs: the content files under `Content/Documents/<DemoName>/`, matching entries in `Content/content.json`, and the connected demo dataset in `Content/contentDynamics.json` as specified in the Dynamics configuration section below. `content.json` has one top-level `Sites` array, with one object per demo:

#### Clean up before generating
Before generating content for a demo, check whether `Content/Documents/<DemoName>/` already contains files from a previous run. If it does, delete the existing content in that folder first, so the newly generated documents aren't mixed with stale ones.

```json
{
  "Sites": [
    {
      "Title": "Market Research Team",       // SharePoint site name
      "URL": "MarketResearchTeam",           // SharePoint site URL slug
      "Description": "...",
      "EnableMicrosoftTeams": true,
      "IsPublic": false,
      "DynamicsContent": false,
      "Owners": ["<user email>", ...],       // from settings.json's Users
      "Members": ["<user email>", ...],
      "Channels": [                          // Teams channels; the first one gets chats without a Channel and the transcript links
        { "Title": "Launch Readiness", "Description": "..." },
        { "Title": "Regulatory", "Description": "..." }
      ],
      "Content": {
        "Documents": [ /* SharePoint documents */ ],
        "Meetings": [ /* Past Teams meetings: transcript, attendees, agenda, companion chat */ ],
        "EmailThreads": [ /* Email discussions, including shared mailbox threads */ ],
        "Chats": [ /* Teams conversations: channel threads, one-on-one chats, group chats */ ],
        "SharedMailboxes": [ /* Shared mailboxes used by the email threads */ ],
        "Lists": [ /* Lists */ ],
        "Libraries": [ /* Libraries */ ]
      }
    }
  ]
}
```

`Documents` and `EmailThreads` share the same file-entry shape (they're just files uploaded into the site's document library):

```jsonc
{
  "Title": "Clinical Formulation Overview",
  "Path": "Content/Documents/Demo1/SharePoint_Documents/Clinical Formulation Overview.pdf",
  "CreatedOffset": -102,                     // days before install day (always negative)
  "CreatedBy": "charlotte.waltson@<TENANTPREFIX>.onmicrosoft.com",
  "ModifiedOffset": -102,
  "ModifiedBy": "charlotte.waltson@<TENANTPREFIX>.onmicrosoft.com"
}
```

- `Path` is repo-relative (from the repository root, including the `Content/` prefix) and must point at a real file under `Content/Documents/<DemoName>/<Category>/`, where `<Category>` is the folder for that content type (see **Content folders** below).
- `CreatedBy`/`ModifiedBy` are demo user emails from `Configuration/settings.json`'s `Users` list.
- For a single-session document, `CreatedOffset` and `ModifiedOffset` are the same. For an email thread, use the date of the first message as `Created`/`CreatedBy` and the date of the last message as `Modified`/`ModifiedBy`. For a shared mailbox thread, `CreatedBy`/`ModifiedBy` is the internal address that sent or received that message: a demo user's email, or the shared mailbox's `Email` when the message was sent as the mailbox or came from an external sender.

##### Content folders

| Content | Folder under `Content/Documents/<DemoName>/` | Format |
|---|---|---|
| SharePoint documents | `SharePoint_Documents/` | `.docx` or `.pdf` |
| Meeting transcripts | `Meeting_Transcripts/<Meeting Title>.docx` | Word |
| Meeting agendas | `Meeting_Agendas/<Meeting Title>.md` | Markdown |
| Meeting companion chats | `Meeting_Chats/<Meeting Title>.md` | Markdown |
| Email threads between employees | `Email_Threads/<Title>.md` | Markdown |
| Shared mailbox email threads | `Shared_Mailbox_Threads/<alias>/<Title>.md` | Markdown |
| Channel threads (original topics, no `Type`) | `Teams_Chats/<Title>.md` | Markdown |
| Channel threads in a named channel | `Channel_Threads/<Channel>/<Title>.md` | Markdown |
| One-on-one chats | `Chats_OneOnOne/<Title>.md` | Markdown |
| Group chats | `Chats_Group/<Title>.md` | Markdown |

File names are the title text without characters that are illegal on Windows (`\ / : * ? " < > |`).

`Meetings` entries describe a past Teams meeting. The installer creates it as a past Teams meeting on the organizer's calendar, inviting the attendees and the team, so it also shows on their calendars. It uploads the transcript Word document (`.docx`) to the channel's `Meeting Transcripts` folder and posts a message in the team's first channel linking to it. The invitation carries the agenda, the attendee list, and links to the transcript and the companion chat:

```jsonc
{
  "Title": "Launch Readiness Review",
  "StartOffset": -15,                       // days before install day (always negative, so the meeting is in the past)
  "StartTime": "11:00:08",                  // HH:mm:ss (UTC) - the first [HH:MM:SS] timestamp in the transcript
  "DurationMinutes": 6,                     // from the first to the last transcript timestamp, plus a minute (minimum 5)
  "Organizer": "charlotte.waltson@<TENANTPREFIX>.onmicrosoft.com",
  "TranscriptPath": "Content/Documents/Demo1/Meeting_Transcripts/Launch Readiness Review.docx",
  "Attendees": [                            // invitees' emails, NOT including the organizer
    "serena.ribeiro@<TENANTPREFIX>.onmicrosoft.com",
    "babak.shammas@<TENANTPREFIX>.onmicrosoft.com"
  ],
  "Agenda": "Content/Documents/Demo1/Meeting_Agendas/Launch Readiness Review.md",
  "Chat": {                                 // companion chat; members are the organizer + Attendees (not stored)
    "Path": "Content/Documents/Demo1/Meeting_Chats/Launch Readiness Review.md",
    "Messages": [
      { "Offset": -15, "Time": "10:20:00", "Sender": "Charlotte Waltson", "Message": "Short one today, just a status pass before I finalize the Product Launch Readiness Assessment. The draft is on the team site if you want a look first." }
    ]
  }
}
```

- `TranscriptPath` follows the same repo-relative rules as `Path` above and must be a `.docx` file in `Meeting_Transcripts`.
- `Attendees` lists the invited demo users' emails and excludes the organizer. If it is missing, the installer falls back to the transcript's `Attendees:` paragraph. Either way, every transcript speaker must be the organizer or in `Attendees`, and the transcript's `Attendees:` paragraph lists every attendee as `Full Name (Job Title)`, using demo users from `settings.json`'s `Users` list.
- `Agenda` (optional) is the repo-relative path of the meeting's agenda in `Meeting_Agendas` (see **Meeting agenda format** below).
- `Chat` (optional) is the meeting's companion chat (see **Meeting companion chats** below). Its `Messages` use the same shape as `Chats` messages.
- `StartOffset` must be consistent with the other dates for the site (documents, emails, chats), and never in the future.

`Chats` entries are Teams conversations. Each one is derived directly from its markdown file, so the JSON and the file stay in sync: `Title`, `Type`, `Channel` (channel threads only), `Path`, `Members` (full names), and `Messages` (`Offset`, `Time`, `Sender`, `Message`). `Offset` is the message date minus install day in days, and `Time` is `HH:MM:00`. Times within a conversation strictly increase.

```jsonc
{
  "Title": "Payer Collateral Compliance Check",
  "Type": "OneOnOne",                       // Channel (default when omitted) | OneOnOne | Group
  "Path": "Content/Documents/Demo1/Chats_OneOnOne/Payer Collateral Compliance Check.md",
  "Members": ["Serena Ribeiro", "Cassandra Dunn"],
  "Messages": [
    { "Offset": -14, "Time": "09:05:00", "Sender": "Serena Ribeiro", "Message": "Morning Cassandra. ..." }
  ]
}
```

A channel thread also has `"Type": "Channel"` and `"Channel": "Regulatory"`, which must match a `Title` in the site's `Channels`. The original chat topics have no `Type` (so they are channel threads in the site's first channel) and no `Path`; leave them as they are.

##### @mentions in chat messages
A message may @mention another member of that same conversation by writing `@FirstName LastName` inline (must exactly match one of that conversation's `Members` entries; in a meeting companion chat, the organizer or an attendee) — this renders as a real, notifying Teams mention when installed. The installer rejects a mention of a demo user who isn't a member. Use it naturally, only where a real person would actually tag someone (looping someone in, a direct question, flagging urgency) — not in every message. A chat that's all mentions reads unnaturally.

#### Teams conversations, meetings, and shared mailboxes
Besides the documents, each demo has conversations on every surface Copilot can search, so each surface needs its own reason to exist:

| Surface | `Type` / where | Purpose | Size | Who can see it |
|---|---|---|---|---|
| Channel thread | `Channel`, in `Teams_Chats/` or `Channel_Threads/<Channel>/` | Team-wide post (announcement, decision, escalation) with replies | First post plus 2-6 replies; `Members` = everyone who posts | Every member of the team |
| One-on-one chat | `OneOnOne`, in `Chats_OneOnOne/` | The frank, private side of a public decision: what someone really thinks, a number they kept out of the deck, a promise between two people | 4-10 messages; exactly 2 members | Those 2 people |
| Group chat | `Group`, in `Chats_Group/` | A small cross-team huddle that settles a working detail | 5-12 messages; 3-4 members | Those people |
| Meeting companion chat | `Chat` on a `Meetings` entry, in `Meeting_Chats/` | Logistics and side remarks before, during, and after a meeting | 2-4 messages before, 1-3 during, 2-4 after | Organizer and attendees |
| Shared mailbox thread | `EmailThreads` entry, in `Shared_Mailbox_Threads/<alias>/` | External or queue mail handled by a team mailbox | 3-6 messages, at least one reply sent as the mailbox | People with Full Access, plus any user it was addressed to |

Rules for all of them:
- Read **all** of the demo's existing documents, email threads, chats, and transcripts first, and reuse their exact product, supplier, customer, case, and number names. For Demo 4 also read `Content/contentDynamics.json` and keep accounts, cases, orders, invoices, and amounts consistent with it.
- New conversations add private context and follow-through. They must never contradict a decision or fact stated elsewhere.
- The only internal people are the five demo users, written by full name in `Members`, `Sender`, `From`, `To`, and @mentions. Do not invent other Caldova employees.
- External people (suppliers, customers, agencies) appear **only in shared mailbox threads**, written as `Full Name <first.last@company.example>` with the `.example` domain.
- Every `Sender` must be one of the conversation's members. A one-on-one chat has exactly 2 members and a group chat 3 or more.
- One-on-one chats are unique per pair of people: two one-on-one conversations between the same pair land in the same Teams chat. Give each pair at most one one-on-one conversation per demo.
- Natural tone, no emoji.

##### Only-here facts
Copilot is useful when it finds something a person would otherwise miss. Give each new conversation at least one **only-here fact**: a concrete, plausible detail (a number, reference, date, owner, or reason) that appears in that conversation and nowhere else, and that one of the personas would realistically ask about. For example, the compliance reference `MLR-ALL-0412` exists only in the one-on-one chat "Payer Collateral Compliance Check", so "What compliance reference did Cassandra give the ALLER payer deck?" can only be answered from that chat. An only-here fact may add detail to a shipped decision, but never change it. For each one, note the persona who would ask, and a sample question, so the labs can use it.

##### Teams conversation markdown format
One file per conversation, in the folder for its type. The original channel topics in `Teams_Chats/` keep the same format without the `**Type:**` line.

```
# Teams Chat: <Title>

**Type:** OneOnOne | Group | Channel | MeetingChat
**Channel:** <channel name>            (Channel only)
**Meeting:** <meeting title>           (MeetingChat only)
**Members:** Full Name, Full Name

---

**Full Name** — 2026-09-18 08:12
Message text.

**Full Name** — 2026-09-18 08:14
Message text.
```

Each message is a bold sender name, an em dash, the date and time (`YYYY-MM-DD HH:MM`), then the text on the next line. The markdown uses absolute dates; the JSON uses offsets from install day.

##### Meeting agenda format
One file per meeting in `Meeting_Agendas/`, named after the meeting title:

```
# Agenda: <Meeting Title>

**Organizer:** Full Name
**Attendees:** Full Name, Full Name

1. Item
2. Item

**Pre-read:** <title(s) of documents from the demo, if any>
```

The attendees are the meeting's `Attendees` (without the organizer). Keep the items in the order the transcript covers them, and name only documents that exist in the demo.

##### Meeting companion chats
Microsoft Graph cannot import messages into a real Teams meeting chat, so the installer creates a group chat called "Meeting chat: <title>" with the organizer and attendees and imports the `Chat` messages there. The real meeting chat stays empty.
- Members are the organizer plus `Attendees`; they are not stored in the JSON, but list them on the markdown file's `**Members:**` line. Every sender must be one of them.
- Write 2-4 messages before the meeting (same day, up to 60 minutes before the start), 1-3 during it (between the start and the end), and 2-4 after it (from the end up to two days later).
- Do **not** write a message that links the transcript: the installer posts one from the organizer just after the meeting ends.
- The markdown file uses `**Type:** MeetingChat` and `**Meeting:** <meeting title>`.

New meetings need a transcript as well (see **Transcript Word document structure**), with 12-25 spoken lines covering 6-10 minutes. The first timestamp equals `StartTime`, and the last falls before `StartTime` plus `DurationMinutes`.

##### Shared mailboxes
A site's `Content.SharedMailboxes` defines the team mailboxes. The installer creates them with Exchange Online, gives `FullAccess` users access (the mailbox appears in their Outlook automatically), and lets `SendAs` users send as the mailbox:

```jsonc
"SharedMailboxes": [
  {
    "Alias": "launch-office",
    "DisplayName": "Caldova Launch Office",
    "Email": "launch-office@<TENANTPREFIX>.onmicrosoft.com",
    "FullAccess": ["serena.ribeiro@<TENANTPREFIX>.onmicrosoft.com", "charlotte.waltson@<TENANTPREFIX>.onmicrosoft.com", "david.power@<TENANTPREFIX>.onmicrosoft.com"],
    "SendAs": ["serena.ribeiro@<TENANTPREFIX>.onmicrosoft.com", "charlotte.waltson@<TENANTPREFIX>.onmicrosoft.com"]
  }
]
```

- One shared mailbox per demo, with these fixed names: Demo 1 "Caldova Launch Office" (`launch-office`), Demo 2 "Caldova Accounts Payable" (`finance-ap`), Demo 3 "Caldova Procurement Desk" (`procurement-desk`), Demo 4 "Caldova Sales Support" (`sales-support`). Display names must be unique across all demos.
- `FullAccess` is the 2-3 demo users who work the queue; `SendAs` is a subset of `FullAccess`.
- Shared mailbox threads are `EmailThreads` entries whose `Path` is in `Shared_Mailbox_Threads/<alias>/`.

Shared mailbox threads use the same markdown format as the other email threads:

```
# Email Thread: <Title>

---

**From:** Caldova Procurement Desk
**To:** Charlotte Waltson, Priya Nandakumar <priya.nandakumar@asterridgebio.example>
**Subject:** RE: ...
**Date:** 2026-09-22 11:20

Body

---
```

- `From` and `To` hold a shared mailbox display name, a demo user's full name, or an external person as `Full Name <first.last@company.example>`. Only internal addresses (users and shared mailboxes) receive a copy; the sender also gets a copy in Sent Items.
- Every message has at least one internal recipient. Replies keep `RE:` subjects.
- At least one message per thread is sent **from the shared mailbox** itself: a persona answering on behalf of the team, signing with their first name and, on the next line, the mailbox name.

##### Coverage checklist
Every demo has all of the following. Counts are the minimum; the titles in each demo's section below are the shipped topics.

| Demo | One-on-one chats | Group chats | New channel and threads | Meeting companion chats | Shared mailbox and threads |
|---|---|---|---|---|---|
| Demo 1 | 3 | 2 | "Regulatory", 2 threads | 5, one per existing meeting | Caldova Launch Office, 2 threads |
| Demo 2 | 3 | 2 | "Supplier Payments", 2 threads | 2 new meetings, each with transcript, agenda, and chat | Caldova Accounts Payable, 3 threads |
| Demo 3 | 3 | 2 | "Supplier Escalations", 2 threads | 3, one per existing meeting | Caldova Procurement Desk, 3 threads |
| Demo 4 | 2 | 1 | "Key Accounts", 2 threads | 2 new meetings, each with transcript, agenda, and chat | Caldova Sales Support, 2 threads |

Every meeting, existing or new, also has an agenda and `Attendees`.

#### Conversation, meeting, and mailbox checks
Before delivering, check:
1. Every `Path`, `TranscriptPath`, `Agenda`, and `Chat.Path` points at a real file, and each JSON conversation matches its markdown file message for message (sender, date, time, text).
2. No message is dated in the future or on install day (offset `0`); times within a conversation strictly increase.
3. One-on-one chats have exactly 2 members, group chats 3 or more, and no pair of people has two one-on-one conversations.
4. Every sender and @mention is a member of that conversation; companion chat senders are the meeting's organizer or attendees.
5. Every channel thread's `Channel` is in the site's `Channels`.
6. `Attendees` excludes the organizer, every transcript speaker is the organizer or an attendee, and the agenda lists the same people.
7. Companion chats have 2-4 messages before, 1-3 during, and 2-4 after the meeting, and no transcript-link message.
8. Each shared mailbox has the fixed display name and alias for its demo, `SendAs` is within `FullAccess`, every thread has at least one message sent as the mailbox, and external people appear only in shared mailbox threads with `.example` addresses.
9. Each demo meets the coverage checklist, and every new conversation has an only-here fact that doesn't contradict any other content.

#### Lists and content types
Every entry in `Lists` and `Libraries` must define a content type using the same `ContentTypes` syntax. Columns belong inside the content type (`ContentTypes[].Columns`), not directly on the list/library.

Content types and site columns each carry two names:
- **Content type**: `InternalName` is the list/library `Title` with spaces removed and camel-cased (e.g. "Supplier Directory" → `supplierDirectory`, "Procurement Exception" → `procurementException`); `DisplayName` is the list/library `Title` exactly (e.g. "Supplier Directory"). The provisioner creates the content type in SharePoint under its `DisplayName`.
- **Site column**: `DisplayName` is the human-readable label (e.g. "Supplier ID"); `InternalName` is that label with spaces removed and camel-cased, with only the first letter of each word capitalised, so "ID" becomes "Id" (e.g. "Supplier ID" → `supplierId`, "Products Materials" → `productsMaterials`). `InternalName` becomes the SharePoint internal name. Every column must have both.
- Everywhere else in `content.json` that refers to a column — keys in `Items`, `FieldRef Name='...'` in view `Query`, and view `Fields` — use the column's `InternalName` (e.g. `supplierId`), never the `DisplayName`.

```jsonc
{
  "Title": "Supplier Directory",
  "Template": "GenericList",
  "ContentTypes": [
    {
      "InternalName": "supplierDirectory",
      "DisplayName": "Supplier Directory",
      "Columns": [
        { "InternalName": "supplierId", "DisplayName": "Supplier ID", "Type": "Text" },
        { "InternalName": "region", "DisplayName": "Region", "Type": "Choice", "Choices": ["North America", "Europe"] },
        { "InternalName": "active", "DisplayName": "Active", "Type": "Boolean" }
      ]
    }
  ],
  "Views": [ /* ... */ ],
  "Items": [ /* ... */ ]
}
```

#### Transcript Word document structure
Meeting transcripts are `.docx` files (so they open in Teams). The installer reads and rewrites them, so keep this exact structure:
- A Heading 1 paragraph: `Meeting Transcript: <Title>`.
- One paragraph: a bold run `Attendees:` followed by a plain run `Full Name (Job Title), Full Name (Job Title), ...`.
- A horizontal rule (paragraph bottom border) separating the header from the dialogue.
- One paragraph per spoken line: a bold run `[HH:MM:SS] Full Name:` followed by a plain run with the spoken text.
- Names appear as unbroken text within a single run (never split a name across runs or formatting changes), because the installer swaps the demo personas' names for the provisioned users' names inside the document.
- No tables, text boxes, headers or footers, and no date line.

#### No metadata duplication in file bodies
`content.json` is the only place `Title`/`Created*`/`Modified*` lives. Don't also restate it inside the file itself:
- **SharePoint documents**: no "Prepared by" / "Date prepared" / "Last updated" header line, and no "Update Log" section restating those dates. Start straight into the content after the title (a short "Product:" / "Classification:" line is fine — that's not tracked in `content.json`).
- **Meeting transcripts**: no "Date:" line. Keep "Attendees:" (not tracked elsewhere). Every spoken line must be its own paragraph in the form `[HH:MM:SS] Full Name: text` with timestamps that only increase - the start time and duration are derived from them. See "Transcript Word document structure" below. The meeting's date and time live only in its `content.json` `Meetings` entry.
- **Email threads** (including shared mailbox threads), **Teams conversations** (including meeting companion chats), and **meeting agendas** are exempt from this rule — the per-message `From`/`Date` (emails), `Sender`/timestamp (chats), and the agenda's `Organizer`/`Attendees` lines are the actual content, not a redundant summary block, and `content.json`'s entries for them are derived from that content rather than duplicating it.

## Dynamics Content Configuration and Record Generation

### Authoritative schema and baseline

Write one JSON object at `Content/contentDynamics.json`, with the collections listed below. Preserve exact property names and casing. In particular, Cases are stored under `Incidents`, not `Cases`; Orders are stored under `Orders`, not `SalesOrders`. Use display names in prose and existing property names in JSON.

The field inventory below is extracted from the union of fields across every current record, not just the first record. A field present in some examples is not automatically required on every record: retain the existing optional/null behavior and status-specific fields. Preserve current scalar types, nested structures, and accepted values. If the live source has evolved, inspect it and the corresponding provisioning functions before extending this inventory. Do not invent fields that the installer does not consume.
| Collection / Display Name | Baseline Records | Existing Fields |
|---|---:|---|
| `Accounts` / Accounts | 6 | `AccountNumber`, `City`, `Country`, `CreatedOffset`, `Description`, `Id`, `Industry`, `Name`, `Owner`, `Phone`, `PrimaryContactId`, `State`, `Website` |
| `Contacts` / Contacts | 8 | `AccountId`, `CreatedOffset`, `Description`, `Email`, `FirstName`, `Id`, `JobTitle`, `LastName`, `Owner`, `Phone` |
| `Leads` / Leads | 5 | `CompanyName`, `CreatedOffset`, `Description`, `Email`, `FirstName`, `Id`, `LastName`, `LeadSource`, `Owner`, `Rating`, `Status`, `Subject` |
| `UnitGroups` / Unit Groups | 1 | `BaseUnitName`, `Id`, `Name` |
| `Units` / Units | 2 | `Id`, `Name`, `Quantity`, `UnitGroupId` |
| `PriceLists` / Price Lists | 1 | `Description`, `Id`, `Name` |
| `Products` / Products | 10 | `CreatedOffset`, `Description`, `Id`, `Name`, `PriceListId`, `PriceListItemId`, `ProductNumber`, `Status`, `UnitGroupId`, `UnitId`, `UnitPrice` |
| `Opportunities` / Opportunities | 11 | `AccountId`, `ActualCloseOffset`, `ActualRevenue`, `ContactId`, `CreatedOffset`, `Description`, `EstimatedCloseOffset`, `EstimatedRevenue`, `Id`, `Lines`, `Name`, `Owner`, `PriceListId`, `Probability`, `Status` |
| `Quotes` / Quotes | 8 | `AccountId`, `ContactId`, `CreatedOffset`, `Description`, `Id`, `Lines`, `Name`, `OpportunityId`, `Owner`, `PriceListId`, `QuoteNumber`, `Status`, `TotalAmount`, `ValidUntilOffset` |
| `Orders` / Orders | 7 | `AccountId`, `CanceledOffset`, `ContactId`, `CreatedOffset`, `Description`, `FulfilledOffset`, `Id`, `Lines`, `Name`, `OpportunityId`, `OrderNumber`, `Owner`, `PriceListId`, `QuoteId`, `RequestedDeliveryOffset`, `Status`, `TotalAmount` |
| `Invoices` / Invoices | 6 | `AccountId`, `ContactId`, `CreatedOffset`, `Description`, `DueOffset`, `Id`, `InvoiceNumber`, `Lines`, `Name`, `OrderId`, `Owner`, `PriceListId`, `Status`, `StatusReason`, `TotalAmount` |
| `Incidents` / Cases | 6 | `AccountId`, `ContactId`, `CreatedOffset`, `Description`, `Id`, `InvoiceId`, `OrderId`, `Origin`, `Owner`, `Priority`, `ProductId`, `Resolution`, `ResolvedOffset`, `Status`, `TicketNumber`, `Title` |
| `FieldEngagements` / Field Engagements | 8 | `AccountId`, `ContactId`, `CreatedOffset`, `CurrentStatus`, `Description`, `Id`, `Name`, `Priority`, `Type` |
| `Emails` / Emails | 8 | `AccountId`, `Body`, `Cc`, `CreatedOffset`, `Date`, `Direction`, `From`, `Id`, `Owner`, `RegardingId`, `RegardingTable`, `SentOffset`, `Status`, `Subject`, `To` |

### Field types and nested structures

- Every top-level record in every collection has an `Id` that is a nonempty GUID string. Preserve existing GUIDs; allocate a new GUID only for a genuinely new record. Keep IDs stable across reruns and globally unique across entity records and transaction Lines.
- Every `Lines[]` item is also a record with its own unique GUID `Id`. Its current shape is `Id`, `ProductId`, `UnitId`, `Quantity`, `UnitPrice`, and `Amount`. Use numeric quantities and monetary values, not formatted currency strings. Do not reuse a line ID between an Opportunity, Quote, Order, and Invoice.
- `Products[].PriceListItemId` is a separate stable GUID identifying the associated Price List Item; it is not the Product ID. Keep it unique and retain the Product/Price List/Unit relationship.
- `CreatedOffset` and other offset fields are integers in days relative to installation. Preserve negative historical event offsets. Future deadlines such as `DueOffset`, `ValidUntilOffset`, or a requested delivery date may be positive when the baseline supports that scenario. This is an exception to the original prompt's past-event rule for documents and meetings; it does not allow future completed transactions or future sent Emails.
- `Owner` and internal Email participants use the demo identities in `Configuration/settings.json`, preserving `<TENANTPREFIX>`. Do not substitute the generator's personal UPN or a previously selected installation user's UPN. External Contact Email addresses remain the baseline customer addresses.
- Preserve the existing `Emails` structure: `From` is a string or a participant object if already supported, `To` and `Cc` are arrays of participant objects, and the current demo participants use `Email`. These embedded participant values are not standalone entity records and do not require invented IDs. If a participant uses an existing supported `ContactId`, it must resolve to `Contacts[].Id`.
- Preserve `Emails[].Date` as the existing `yyyy-MM-dd HH:mm` string format and keep it consistent with the corresponding story and offsets. Preserve string statuses and numeric custom-app choices; do not convert one into the other.
- Preserve current numeric choice values in `FieldEngagements` (`Priority`, `Type`, `CurrentStatus`) and existing human-readable statuses in the other collections. Derive allowed values from the complete baseline and the installer, not from one sample row.

### Required relationships and ID integrity

Build an ID registry before writing records. Resolve every nonempty lookup against the correct target collection. The IDs of different records must be distinct; it is the lookup value that matches the related record's ID.

| Source lookup | Required target / consistency rule |
|---|---|
| `Accounts[].PrimaryContactId` | `Contacts[].Id`; that Contact's `AccountId` must equal this Account's `Id`. |
| `Contacts[].AccountId` | `Accounts[].Id`. |
| `Units[].UnitGroupId` | `UnitGroups[].Id`. |
| `Products[].UnitGroupId` | `UnitGroups[].Id`. |
| `Products[].UnitId` | `Units[].Id`; the Unit must belong to the Product's Unit Group. |
| `Products[].PriceListId` | `PriceLists[].Id`. |
| `Opportunities[].AccountId`, `Quotes[].AccountId`, `Orders[].AccountId`, `Invoices[].AccountId` | The same `Accounts[].Id` throughout a connected commercial chain. |
| Transaction `ContactId` | `Contacts[].Id`; its `AccountId` must match the transaction Account. Preserve a chain's selected Contact consistently. |
| `Quotes[].OpportunityId` | `Opportunities[].Id`; Account, Contact, and Price List must agree. |
| `Orders[].OpportunityId` | `Opportunities[].Id`, matching the Opportunity referenced by its Quote. |
| `Orders[].QuoteId` | `Quotes[].Id`; Account, Contact, Opportunity, and Price List must agree. |
| `Invoices[].OrderId` | `Orders[].Id`; follow that Order's Quote and Opportunity to recover the same chain. Do not add unsupported `QuoteId` or `OpportunityId` fields to Invoices. |
| Transaction `PriceListId` | `PriceLists[].Id`, consistently across the connected chain. |
| Every `Lines[].ProductId` | `Products[].Id`. |
| Every `Lines[].UnitId` | `Units[].Id`, matching the referenced Product's `UnitId`. |
| `Incidents[].AccountId`, `ContactId`, `ProductId` | Existing Account, Contact, and Product; the Contact belongs to that Account. |
| Nonempty `Incidents[].OrderId`, `InvoiceId` | Existing Order/Invoice for that same Account; if both are supplied, the Invoice's `OrderId` matches the Case's `OrderId`. |
| `FieldEngagements[].AccountId`, `ContactId` | Existing Account and its Contact. |
| `Emails[].AccountId` | Existing Account associated with the discussion. |
| `Emails[].RegardingTable` + `RegardingId` | Resolve the pair together; preserve supported values `Accounts` or `Incidents`, and point to the corresponding record in that collection. Its Account must agree with the Email's `AccountId`. |

The current Lead schema has no `AccountId`, `ContactId`, or `OpportunityId`. Do not invent those properties to imply a relationship the installer does not create. Ground Leads in the existing Account/Contact storyline through `CompanyName`, names, Email, Subject, and Description. Explain the connection narratively where a Lead relates to an existing customer.

Nested Lines inherit their parent relationship from their containing record; do not invent a generic parent-ID field. Corresponding Lines across the commercial chain reference the same Products and Units and use consistent quantities/prices for an unchanged deal, but retain their own distinct line IDs.

### Generate the existing demo story, not disconnected records

Use the actual records in the live baseline as the starting content for each requested category:

- **Accounts and Contacts:** retain Meridian Health Alliance, Lakeshore Regional Health, Northbridge Medical Network, Cedar Valley Healthcare, Harborview Clinical Group, and Pinecrest Community Health, together with their existing Contacts and Primary Contact links.
- **Leads:** preserve the five existing ALLER expansion-interest Leads and their customer/persona details. Do not turn them into duplicate Quotes or silently convert their state.
- **Opportunities:** preserve initial-supply and expansion deals as well as the existing Open and Lost examples. A Lost Opportunity must not acquire a successful downstream fulfillment chain just to fill every collection.
- **Quotes:** preserve the accepted `CAL-QUO-001` through `CAL-QUO-007` Quotes and the Draft `CAL-QUO-008` example. Keep their actual Opportunity references, Lines, statuses, and values.
- **Orders:** preserve `CAL-ORD-001` through `CAL-ORD-007`, including the canceled Harborview Order `CAL-ORD-005`. Keep the Quote and Opportunity references intact.
- **Invoices:** preserve `CAL-INV-001`, `002`, `003`, `004`, `006`, and `007`, their current payment/status reasons, and their real Order links. Do not manufacture `CAL-INV-005` for the canceled Order.
- **Cases:** generate under `Incidents` using the six existing Cases: the cold-chain shipment delay, education-session request, prefilled-syringe delivery clarification, capsule-packaging documentation request, cancellation confirmation, and follow-up. Preserve each Case's actual customer and transaction references, including legitimate absent lookups. A resolved Case keeps its resolution details and resolved offset.
- **Emails and Field Engagements:** retain the existing follow-ups and associations; their subjects, participants, and descriptions must agree with the related customer and Case storyline and the Demo 4 documents.
- **D365 F&O:** retain Account Numbers, Product Numbers, Order Numbers, and Order Lines from this same file. These are source business keys, not replacements for GUIDs. D365 F&O can assign its own Sales Order Number; do not fabricate a Dataverse GUID relationship to that generated number.

Keep the complete live baseline, including examples not listed in the compact chain below. Counts in the schema inventory describe today's baseline, not a mandate to discard records if the source has gained additional examples. Expand narratives only where requested; maintain the original facts, codes, identities, quantities, statuses, and relationships.

### Concrete reference chain from the existing demo

The following IDs are copied from the Meridian initial-supply chain. Use them as cross-reference examples, not as IDs to assign to unrelated new records. `A`, `C`, `O`, `Q`, `S`, and `I` below denote different records:

- Account `A`: `2f4d1a5c-c6e5-42df-b612-128f460d129b` (Meridian Health Alliance).
- Contact `C`: `054e2d30-73ba-4052-9bfb-818263115c77` (Amelia Brooks), with `AccountId = A`; Account `A` has `PrimaryContactId = C`.
- Opportunity `O`: `22fa01ec-4ccd-4ed4-b628-d5b9f7f4723a`, with `AccountId = A` and `ContactId = C`.
- Quote `Q`: `3a596797-5b63-440c-b4e5-b4df76971ec1` (`CAL-QUO-001`), with `OpportunityId = O`, `AccountId = A`, and `ContactId = C`.
- Order `S`: `a44c26f5-b76b-4cb5-99c5-0f7753c548fd` (`CAL-ORD-001`), with `QuoteId = Q`, `OpportunityId = O`, `AccountId = A`, and `ContactId = C`.
- Invoice `I`: `81a52479-358c-47f9-bd0c-f359cce04b2f` (`CAL-INV-001`), with `OrderId = S`, `AccountId = A`, and `ContactId = C`.
- Case: `1a3a7b40-7be9-45fc-bafa-ca271a2be949` (`CAL-CASE-001`), linked to Account `A`, Contact `C`, Order `S`, and Invoice `I`.
- Price List: `e284508a-1e37-4a00-b65a-b4dee4ffd049`, shared by these commercial records.
- The baseline chain has two Lines totaling 2,850: 20 ALLER-10 tablets at 45 and 30 ALLER-20 tablets at 65. Copy the actual Product IDs, Unit IDs, and distinct line IDs from each corresponding baseline record.

### Demo 4: Account-Specific SharePoint Documents

These requirements apply only to **Demo 4 - Unified Business Data**. In addition to its shared documents, generate two documents for every Account in `Content/contentDynamics.json`, preserving the existing directory structure and filename pattern:

```text
Content/Documents/Demo4/SharePoint_Documents/
  Customer Engagement Summary.pdf
  Healthcare Account Strategy.docx
  Accounts/
    <Accounts[].Id>/
      <Accounts[].Name> Engagement Summary.pdf
      <Accounts[].Name> Strategy.docx
```

- Inspect the existing `Accounts/` folder before generating. Each child folder is the exact Account GUID from `Accounts[].Id`, not its name, Account Number, or a newly generated ID. Preserve existing GUID folder names and existing filenames. Include every Account, including Pinecrest Community Health.
- For example, Meridian Health Alliance uses `Accounts/2f4d1a5c-c6e5-42df-b612-128f460d129b/Meridian Health Alliance Engagement Summary.pdf` and `Accounts/2f4d1a5c-c6e5-42df-b612-128f460d129b/Meridian Health Alliance Strategy.docx`.
- Read `Content/Documents/Demo4/SharePoint_Documents/Customer Engagement Summary.pdf` as the content and structure reference for each `<Account Name> Engagement Summary.pdf`.
- Read `Content/Documents/Demo4/SharePoint_Documents/Healthcare Account Strategy.docx` as the content and structure reference for each `<Account Name> Strategy.docx`. Use this exact existing spelling of Healthcare in the reference filename.
- Adapt the references' sections, level of detail, and presentation to the individual company. Do not simply copy the shared multi-customer document or replace only its title. Produce a real PDF and a real Word document in their respective formats.
- **Each generated document must contain only the data and storyline belonging to that Account.** Use its actual name, Account Number, description, location, Contacts, and the Opportunities, Quotes, Orders, Invoices, Cases, Emails, and Field Engagements linked to its Account ID. Trace transaction and Product relationships through the IDs defined above. Mention an internal employee only in their role for this Account; include suppliers or Products only when supported by this Account's connected records.
- Exclude other Accounts' names, Contacts, transactions, figures, Cases, and engagement histories. Do not include portfolio-wide tables, cross-company comparisons, or unrelated customer examples carried over from the reference documents. A Lead may be included only when its CompanyName and Contact details unambiguously match this Account; Leads do not have an AccountId in the current schema.
- Keep amounts, transaction numbers, statuses, dates, decisions, and Contact details consistent with this Account's actual records. If the Account has no record for a section, omit the section or state that no activity is recorded; do not invent company-specific facts or borrow them from another Account.
- The earlier document-folder cleanup instruction must not remove these two shared reference documents before they have been read. Preserve them, the `Accounts/` hierarchy, GUID folder names, and filenames while regenerating each Account's two documents. Do not delete unrelated Demo 4 files or modify source IDs as part of this step.
- Validate that every Account has exactly the two required generated documents in its GUID folder, that both files open in the correct format, and that each document's content contains no unrelated Account data. Preserve any existing repository-relative document references; do not add unsupported document properties to the Dynamics JSON schema. The Account folders are used by the Dynamics SharePoint integration service.

### Validation before delivery

Parse both JSON files and validate the Dynamics dataset before declaring generation complete:

1. Confirm all 14 baseline collections and the `Sites` configuration are present and well-formed. No comments, placeholders masquerading as GUIDs, or trailing commas in generated JSON.
2. Validate every entity `Id`, every Line `Id`, and every Product `PriceListItemId` as a GUID; reject duplicates. Check every nonempty lookup against the correct collection.
3. Check every Contact/Account pairing and every Opportunity -> Quote -> Order -> Invoice chain for consistent customer, Contact, Price List, Product, and Unit relationships. Equal business relationships do not mean equal entity IDs.
4. Check `Amount = Quantity * UnitPrice` and transaction totals against their Lines, subject to any explicit adjustments already supported by the live schema. Preserve the baseline's zero-tax/zero-shipping assumptions; do not silently invent adjustments.
5. Check status transitions and event chronology. Preserve legitimately incomplete pipelines, Draft Quotes, Open/Lost Opportunities, canceled Orders, and the absence of Invoices for canceled Orders. Creation, fulfillment, sent, resolved, and close offsets must agree with the story.
6. Check every referenced document path in `Content/content.json` exists, and align Demo 4 documents/Emails/chats with the same customer names, transaction numbers, Products, Cases, and decisions in `Content/contentDynamics.json`.
7. Do not delete `Content/contentDynamics.json` or regenerate IDs as part of document-folder cleanup. Keep this file's existing demo records available as the baseline throughout generation.
8. Run the **Conversation, meeting, and mailbox checks** from the Content Configuration section for every demo.
9. Report both JSON output paths, record counts by collection, and the results of ID, relationship, amount, status, timeline, and artifact checks. If the baseline contains an inconsistency, report the exact record and reference; do not silently rewrite business facts or claim validation passed.

## Demo information

### Demo 1 - Navigating Organisational Intelligence
This demo should be provisioned in the Market Research Team site

#### SharePoint documents
Documents should be a mix of DOCX and PDF files.
- Product launch readiness assessment
- Next-generation product launch strategy
- Market access strategy
- Regulatory submission briefing
- Clinical formulation overview
- Product forecasting report
- Launch steering committee meeting notes
- Product risk register
- Commercialisation timeline

#### Teams meetings
Create a transcript for the teams meeting. Each of these meeting transcripts should be saved as a Word document (`.docx`), and each needs a `Meetings` entry in `content.json` (start offset, start time and duration) so the installer can create it as a past Teams meeting in the channel.

- Launch readiness review
- Regulatory strategy review
- Market access planning
- Cross-functional launch alignment
- Executive launch checkpoint

For every meeting also write an agenda in `Meeting_Agendas/` and a companion chat in `Meeting_Chats/`, and add `Attendees`, `Agenda`, and `Chat` to its `Meetings` entry.

#### Email discussion
Create sample email discussions from the participants. The email threads should mimic the interaction between Caldova's employees. Save the data as markdown files

- Regulatory approval concerns
- Pricing strategy debate
- Market access planning
- Manufacturing readiness issues
- Product launch acceleration request

#### Teams chats
The Teams chats should mimic interaction between Caldova's employees discussing the topics suggested below. Data should be saved as a markdown file.

- Launch War Room
- Regulatory Team
- Marketing & Product Alignment
- Executive Launch Coordination

These are channel threads, saved in `Teams_Chats/`.

#### One-on-one and group chats
Save in `Chats_OneOnOne/` and `Chats_Group/`.
- One-on-one: Payer Collateral Compliance Check (Serena Ribeiro, Cassandra Dunn)
- One-on-one: Meridian Formulary Prep (Serena Ribeiro, David Power)
- One-on-one: Forecast Downside Scenario (Serena Ribeiro, Babak Shammas)
- Group: ALLER Pricing and Forecast Sync (Serena Ribeiro, Babak Shammas, David Power)
- Group: Launch Supply and Compliance Huddle (Serena Ribeiro, Charlotte Waltson, Cassandra Dunn)

#### Channel threads
Add the channel **Regulatory** to the site's `Channels` and save its threads in `Channel_Threads/Regulatory/`.
- Written Acceptance of ALLER-20 Dosing Language
- Post-Launch Safety Reporting Readiness

#### Shared mailbox
**Caldova Launch Office** (`launch-office`). Full Access: Serena Ribeiro, Charlotte Waltson, David Power. Send As: Serena Ribeiro, Charlotte Waltson. Save threads in `Shared_Mailbox_Threads/launch-office/`.
- Field Kit Print and Delivery Schedule (with the print agency)
- Medical Information Line Go-Live (with the medical information service)

Users
These are the demo users that should be used when creating the scenarios
- Serena Ribeiro 
- Babak Shammas 
- Cassandra Dunn
- Charlotte Waltson
- David Power 

### Demo 2 - Intelligent Investigation
This demo should be provisioned in the Finance Team

#### SharePoint documents
Documents should be a mix of DOCX and PDF files.
- Supplier master agreement
- Contract manufacturing agreement
- Suppliers spend policy
- Invoice approval policy
- Procurement delegation matrix
- Audit procedures
- Investigation playbook
- Vendor due diligence file

#### Lists
Each list gets a content type per the "Lists and content types" rules.
- Supplier Directory List with view of approved supplies
- Financial Investigation Case list
- Procurement Exception list

#### Libraries
- Contract library with a content type (named per the "Lists and content types" rules) with a managed metadata site column for supplier name

#### Email discussion
Create sample email discussions from the participants. The email threads should mimic the interaction between Caldova's employees. Save the data as markdown files

- Supplier invoice clarification
- Procurement approval discussion
- Escalation to compliance
- Request for contract amendment

#### Teams chats
The Teams chats should mimic interaction between Caldova's employees discussing the topics suggested below. Data should be saved as a markdown file.

- Finance Operations
- Procurement Leadership
- Compliance Review

These are channel threads, saved in `Teams_Chats/`.

#### One-on-one and group chats
Save in `Chats_OneOnOne/` and `Chats_Group/`.
- One-on-one: Babak Shammas - Cassandra Dunn
- One-on-one: Babak Shammas - David Power
- One-on-one: Cassandra Dunn - Charlotte Waltson
- Group: Round-Value Line Check (Babak Shammas, Cassandra Dunn, Serena Ribeiro)
- Group: Atlas Bank Detail Change (Babak Shammas, Cassandra Dunn, Charlotte Waltson)

#### Channel threads
Add the channel **Supplier Payments** to the site's `Channels` and save its threads in `Channel_Threads/Supplier Payments/`.
- Weekly Supplier Payment Run
- Holds for the 1 October Payment Run

#### Teams meetings
Create a transcript (`.docx`), an agenda, and a companion chat for each meeting, and a `Meetings` entry with `Attendees`, `Agenda`, and `Chat`.
- CASE-002 Case Review (organizer Cassandra Dunn; Babak Shammas, Charlotte Waltson)
- Supplier Payment Hold Review (organizer Babak Shammas; Cassandra Dunn, Charlotte Waltson)

#### Shared mailbox
**Caldova Accounts Payable** (`finance-ap`). Full Access and Send As: Babak Shammas, Cassandra Dunn. Save threads in `Shared_Mailbox_Threads/finance-ap/`.
- HelioPack Pharma Services September Invoice
- Crescent GMP Labs Payment Status
- Summit Dose Manufacturing Disputed Rework Charge

Users
These are the demo users that should be used when creating the scenarios
- Serena Ribeiro 
- Babak Shammas 
- Cassandra Dunn
- Charlotte Waltson
- David Power 

### Demo 3 - Copilot Cowork / Supplier Capacity Expansion
This demo should be provisioned in the Procurement team

#### SharePoint documents
- Documents should be a mix of DOCX and PDF files.
- Current supplier scorecard
- Supplier performance reviews
- Capacity planning report
- Raw material demand forecast
- Supplier expansion proposal
- RFP package
- Supplier evaluation criteria
- Supplier onboarding checklist

#### Teams meetings
Create a transcript for the teams meeting. Each of these meeting transcripts should be saved as a Word document (`.docx`), and each needs a `Meetings` entry in `content.json` (start offset, start time and duration) so the installer can create it as a past Teams meeting in the channel.

- Supplier Quarterly Review
- Emergency Capacity Review
- Procurement Steering Committee

For every meeting also write an agenda in `Meeting_Agendas/` and a companion chat in `Meeting_Chats/`, and add `Attendees`, `Agenda`, and `Chat` to its `Meetings` entry.

#### Lists
Each list gets a content type per the "Lists and content types" rules.
- Supplier Directory List with view of approved supplies
- Supplier Capacity Tracker list
- RFPs list with metadata for active RFPs

#### Email discussion
Create sample email discussions from the participants. The email threads should mimic the interaction between Caldova's employees. Save the data as markdown files

- Capacity shortfall alert
- Supplier expansion proposal
- RFP clarification
- Supplier review preparation

#### Teams chats
The Teams chats should mimic interaction between Caldova's employees discussing the topics suggested below. Data should be saved as a markdown file.

- Procurement Operations
- Supply Chain Response Team
- Supplier Review Working Group

These are channel threads, saved in `Teams_Chats/`.

#### One-on-one and group chats
Save in `Chats_OneOnOne/` and `Chats_Group/`.
- One-on-one: Charlotte Waltson and Babak Shammas
- One-on-one: Charlotte Waltson and David Power
- One-on-one: Charlotte Waltson and Serena Ribeiro
- Group: RFP Evaluation Panel (Charlotte Waltson, Babak Shammas, Cassandra Dunn)
- Group: ALLER-20 Supply Outlook (Charlotte Waltson, David Power, Serena Ribeiro)

#### Channel threads
Add the channel **Supplier Escalations** to the site's `Channels` and save its threads in `Channel_Threads/Supplier Escalations/`.
- RM-72 Lead Time Extension
- Aster Ridge Lot Release Recovery

#### Shared mailbox
**Caldova Procurement Desk** (`procurement-desk`). Full Access: Charlotte Waltson, Babak Shammas, Cassandra Dunn. Send As: Charlotte Waltson, Babak Shammas. Save threads in `Shared_Mailbox_Threads/procurement-desk/`.
- Aster Ridge Line 2 Maintenance Notice
- ALLER Tablet RFP Bidder Questions
- RM-72 Lead Time Change

Users
These are the demo users that should be used when creating the scenarios
- Serena Ribeiro 
- Babak Shammas 
- Cassandra Dunn
- Charlotte Waltson
- David Power 

### Demo 4 - Unified Business Data
The site collections and teams related to this demo should be created in the Sales divi-sion. The Dynamics 365 records should be created in a dedicated environment.

#### Dynamics Sales

##### Entity
- Leads
- Opportunities
- Quotes
- Orders
- Invoices

#### Dynamics 365 Customer Service

#### Entity
- Account
- Contact
- Case (Incident)
- Activity

#### Finance and Operations

##### Entity
- Customers
- Products
- Sales Orders

#### Dataverse custom app
There should be a very simple custom Model Driven App to keep track of field-engagement records. Just one form to read/write data into a Dataverse table with a pre-defined navigation and usage pattern for demo purposes only.

##### Entity
Field-engagement records

#### SharePoint documents
Documents should be a mix of DOCX and PDF files.
- Healthcare account strategy
- Customer engagement summary
- Territory review
- Renewal strategy

Also generate the two Account-specific documents under `SharePoint_Documents/Accounts/<AccountId>/` for every Account, following **Demo 4: Account-Specific SharePoint Documents** above.

#### Email discussion
Create sample email discussions from the participants. The email threads should mimic the interaction between Caldova's employees. Save the data as markdown files

- Customer escalation
- Renewal discussion
- Product adoption review

#### Teams chats
The Teams chats should mimic interaction between Caldova's employees discussing the topics suggested below. Data should be saved as a markdown file.

- Account Team
- Customer Success

These are channel threads, saved in `Teams_Chats/`.

#### One-on-one and group chats
Save in `Chats_OneOnOne/` and `Chats_Group/`. Keep customers, cases, orders, invoices, and amounts consistent with `Content/contentDynamics.json`.
- One-on-one: Cassandra Dunn - David Power
- One-on-one: David Power - Serena Ribeiro
- Group: Meridian Billing and Delivery (David Power, Babak Shammas, Charlotte Waltson)

#### Channel threads
Add the channel **Key Accounts** to the site's `Channels` and save its threads in `Channel_Threads/Key Accounts/`.
- Q4 key account priorities
- Harborview order cancellation closed out

#### Teams meetings
Create a transcript (`.docx`), an agenda, and a companion chat for each meeting, and a `Meetings` entry with `Attendees`, `Agenda`, and `Chat`.
- Meridian Health Alliance Account Review (organizer David Power; Serena Ribeiro, Charlotte Waltson, Babak Shammas)
- Q4 Pipeline and Renewal Review (organizer David Power; Serena Ribeiro, Babak Shammas, Charlotte Waltson)

#### Shared mailbox
**Caldova Sales Support** (`sales-support`). Full Access: David Power, Serena Ribeiro, Babak Shammas. Send As: David Power, Serena Ribeiro. Save threads in `Shared_Mailbox_Threads/sales-support/`. The external customer contacts must be the Contacts in `Content/contentDynamics.json`, with `.example` email addresses.
- Northbridge ALLER-INJ delivery confirmation
- Cedar Valley ALLER-CAP 25 mg packaging documentation

Users
These are the demo users that should be used when creating the scenarios
- Serena Ribeiro 
- Babak Shammas 
- Cassandra Dunn
- Charlotte Waltson
- David Power
