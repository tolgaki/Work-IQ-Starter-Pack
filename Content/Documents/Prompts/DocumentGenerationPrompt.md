# Content Creation Instructions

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
Running this prompt should produce two things: the content files themselves under `Content/Documents/<DemoName>/` (documents, meeting transcripts and agendas, email threads including shared mailbox threads, and Teams conversations: channel threads, one-on-one chats, group chats, and meeting companion chats), and a matching entry in [content.json](Content/content.json) so the installer can actually provision them. `content.json` has one top-level `Sites` array, with one object per demo:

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

