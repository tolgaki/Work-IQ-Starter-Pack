# Lab 1: Navigating organizational intelligence

[Lab directory](./README.md) | [Next: Intelligent investigation](./lab-02-intelligent-investigation.md)

## Scenario and objectives

You are Serena Ribeiro, Caldova's Market Research Analyst. A proposal to accelerate the ALLER launch has created questions about readiness. Use Microsoft 365 Copilot Chat to explore what the organization already knows across meetings, email, Teams discussions, and documents.

By the end, you will be able to identify decisions and conflicting signals, trace claims to their sources, and explain how user permissions affect the answer.

**Estimated time:** 15-20 minutes.

## Prerequisites

1. Complete the [shared setup](./README.md#before-you-begin) with Microsoft 365 content provisioned.
2. Use Serena's account or its mapped replacement, with Microsoft 365 Copilot access to organizational work data.
3. Confirm access to **Market Research Team**, its **Launch Readiness** channel, and the site's documents.

You do not need Dynamics 365 for this lab.

## Exercise 1: Ask Copilot Chat

1. Open [Microsoft 365 Copilot Chat](https://copilot.cloud.microsoft/chat) and sign in with your assigned Serena identity.
2. Start a new conversation with Work IQ enabled, which should be the default behavior.
3. Submit this prompt:

   ```text
   I need to understand everything the organisation already knows — decisions taken in recent Teams meetings, related email threads with the regulatory and commercial teams, and formulation and market-access to prepare a readiness brief ahead of an accelerated next-generation product launch for the new ALLER product. Always provide a final evaluation as: Green, Amber, or Red.
   ```

4. Wait for the response and review its supporting sources. No custom agent or additional prompt is required for this exercise.

5. Verify that the overall result of the assessment should be **AMBER**.

## Exercise 2: Review the readiness brief

1. Review which launch decisions, readiness concerns, and dependencies Copilot found.
2. Open at least three citations, covering different evidence types where available. Relevant sources in the shipped data include:
   - Product Launch Readiness Assessment and Market Access Strategy
   - Launch Readiness Review and Executive Launch Checkpoint transcript documents
   - Launch War Room channel discussion
   - The email thread **Pulling the ALLER launch date forward?**
3. Compare claims with the source text, reading later replies as well as opening messages.

**Expected observation:** The shipped acceleration email thread ends with agreement to hold the existing launch date. Commercial enthusiasm is not, on its own, evidence that acceleration was approved. If the response suggests otherwise, compare it with the later replies and record the discrepancy. Meeting evidence may be retrieved from the provisioned Word transcript documents rather than a live meeting recording.

## Exercise 3 (optional): Explore every surface

Besides documents, email, and the Launch Readiness channel, the Starter Pack provisions one-on-one and group chats, threads in the **Regulatory** channel, a companion chat for each meeting, and the **Caldova Launch Office** shared mailbox. Each prompt below can be answered only from one of those places.

1. Stay signed in as Serena. She is a member of every conversation below and has Full Access to Caldova Launch Office.
2. In Copilot Chat, submit each prompt in a new conversation.
3. Compare the answer with the expected evidence, and open the citation to confirm it comes from the listed source.

| Prompt | Where the answer is | Expected evidence |
|---|---|---|
| `What compliance reference did Cassandra give the ALLER payer deck, and what did she make me change before approving it?` | One-on-one chat **Payer Collateral Compliance Check** (Serena and Cassandra) | Approved under `MLR-ALL-0412`, to be quoted on the cover of anything printed. The slide 7 claim that ALLER-20 means fewer injections per season was replaced with the dosing schedule wording from section 3 of the package insert. |
| `How many accounts did Babak base the upper end of the ALLER first-quarter forecast on, and why did he stop updating the count?` | Group chat **ALLER Pricing and Forecast Sync** (Serena, Babak, David) | Nine accounts: three top accounts, including Meridian, and six mid-sized integrated delivery networks. Babak froze the count at nine so the checkpoint deck and the report tell the same story. The base case uses only the three top accounts. |
| `What's the archive reference for the regulator's written acceptance of the ALLER-20 dosing language?` | **Regulatory** channel thread **Written Acceptance of ALLER-20 Dosing Language** | `CAL-REG-ALLER-2026-031`. The acceptance arrived through Signal Ridge with no conditions attached. |
| `When is David's field launch kickoff call for ALLER?` | Group chat **Meeting chat: Executive Launch Checkpoint** | Monday, October 5 at 8:00, so every rep hears the confirmed November 3 launch date and the final collateral together. |
| `How many ALLER field kits did we order from Brightline, and when do they arrive?` | Caldova Launch Office thread **ALLER field kits - print approval and delivery schedule** | 1,800 kits: 1,650 for the field plus 150 held at the Launch Office for new hires and replacements. Delivery to the regional offices on Friday, October 9, with final artwork due by October 1. |

**Expected observation:** Each answer cites a chat, a channel thread, a meeting chat, or the shared mailbox, not a document. The meeting chat is a group chat named "Meeting chat: Executive Launch Checkpoint"; the chat inside the calendar event is empty. If Copilot doesn't find the shared mailbox thread, open **Caldova Launch Office** in Outlook to confirm the thread is there, and record that Copilot did not search the shared mailbox in your tenant.

## Congratulations!

You have explored organizational knowledge directly in Copilot Chat. You can attempt any other lab independently after completing its own prerequisites.
