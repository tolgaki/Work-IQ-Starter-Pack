# Changelog

## Unreleased

### Added
- **One-on-one and group chats.** `Content.Chats` entries take a `Type` (`Channel`, `OneOnOne`, `Group`). One-on-one and group chats are created with `Chat.Create` and their backdated history is imported with the Microsoft Graph beta chat migration API (`ChatService.ps1`).
- **Channel threads in any channel.** Channel conversations take an optional `Channel`; each demo has a new channel with its own threads.
- **Meetings on personal calendars.** Meetings are created on the organizer's calendar (`Calendars.ReadWrite`) inviting the attendees and the team, with a Teams join link, an optional `Agenda`, and explicit `Attendees`.
- **Meeting companion chats.** Meetings with a `Chat` get a "Meeting chat: <title>" group chat with backdated before/during/after discussion and the transcript link, because Graph cannot import into real meeting chats.
- **Shared mailboxes.** `Content.SharedMailboxes` are created with Exchange Online PowerShell (`SharedMailboxService.ps1`) with Full Access and Send As; email threads can be sent to and from them, and to and from external `Name <address>` correspondents.
- **Sent Items.** Every imported email from an internal sender is also written to the sender's Sent Items.
- **Content validation.** `Test-StarterPackContent` checks chat types, members, senders, mentions, channels, meeting people, shared mailboxes, file paths and dates before provisioning.
- **New demo content** for all four demos: 11 one-on-one chats, 7 group chats, 4 new channels with 8 threads, 4 new meetings with transcripts, agendas for all meetings, 12 meeting companion chats, and 4 shared mailboxes with 10 email threads.
- New settings `ProvisionUserChatsAndMeetings` and `ProvisionSharedMailboxes`, and a prompt for chats and meetings when using your own users.
- New application permissions `Chat.Create`, `Calendars.ReadWrite` and `Chat.ManageDeletion.All`; new dependency on the `ExchangeOnlineManagement` module.

- **macOS and Linux support.** `setup.sh` checks for PowerShell 7.4+, offers to install it (Homebrew, Microsoft's Linux package repository, or snap), and runs the install, cleanup or TAP script. Browser sign-in opens the browser with `open`/`xdg-open`/`wslview` and prints the URL (with an SSH port-forwarding hint) when no browser is available.

### Changed
- Dataverse user synchronization calls the Power Platform admin API (`addUser`) directly instead of the Windows-only `Microsoft.PowerApps.Administration.PowerShell` module.
- Cleanup deletes the imported chats, organizer meetings and shared mailboxes.
- The installer records every imported channel conversation (not only meeting posts), so new threads can be added to an already-imported channel on a re-run.
