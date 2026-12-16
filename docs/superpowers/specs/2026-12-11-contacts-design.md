# Contacts: chat cards, Planning block, table column, to-do contact

Owner approved 2026-12-11 ("yes go ahead build all 4 phases"). Built on main,
uncommitted; the owner pushes migrations.

## Why

Couples pass each other numbers all the time (plumber, babysitter, caterer,
the hotel). Today that is copy-paste of raw text. Plans (events, trips, baby,
family, home) also need "who to call" next to the plan itself.

## Goals

- Share a contact in the couple chat as a card.
- Keep contacts inside plans: a Contacts block, a Contact table column, a
  contact on a to-do / checklist item.
- Seed contacts into the templates where they belong.

## Non-goals / anti-goals

- No Contacts permission, ever. Never read the phone's contact list. The
  native picker hands over only the one person picked.
- No sync with the phone's contact (a plan keeps a copy; the partner's phone
  does not have the source).
- Not in Dating chat (own composer; the server refuses it too). Moving a
  match onto a phone number early is the classic scam/safety pattern.
- No "Add to a plan" from a chat card (later, if asked).
- Phone numbers never in push, never sent to AI, never in search text.

## The shared contact (one shape everywhere)

```json
{"name": "Kofi Mensah", "role": "Caterer",
 "phones": ["+233 24 123 4567"], "emails": ["kofi@example.com"]}
```

- `name` required, trimmed 1–80 chars, no control characters.
- `role` optional, 1–40 chars.
- `phones` optional array 0–3; each 3–32 chars of `[0-9+() .\-]` with at
  least 3 digits.
- `emails` optional array 0–2; each 3–254 chars, a simple `x@y` shape.
- At least one phone or one email.
- No other keys. One SQL function `public.contact_card_ok(jsonb) returns
  boolean` (IMMUTABLE) is the single check; every place below calls it.
- Dart: one `ContactCard` value type (fromJson/toJson/displayRole/initials)
  in `lib/core/` (core must not import features), used by chat and Planning.

## Adding a contact

1. **From your phone:** native picker via a picker-only package (no
   READ_CONTACTS / NSContactsUsageDescription needed). If the picker cannot
   return several numbers or emails, keep what it gives and let the person
   edit the rest.
2. **Typed in:** a form sheet (name, role, phones, emails) — the same sheet
   also edits a picked contact before saving. Shared widget, used by chat,
   the block, the table cell and item details.

## Actions on a contact (one shared sheet/row widget)

Call (`tel:`), Message (`sms:`), WhatsApp (`https://wa.me/<digits>`),
Email (`mailto:`), Copy, Save to my contacts (a `.vcf` vCard shared through
the share sheet, so no permission), and — from a plan — Send in chat.

## Where it appears

| Place | Server | App |
|---|---|---|
| Chat | `messages.media_type` gains `contact`; `messages.contact_card jsonb`; trigger validates with `contact_card_ok`, flag `chat_contact_sharing`, sets `content` to the name, nulls media_url; other types carry no card; delete clears it; export kind `contact` (name, role, phones, emails — it is the user's own message); grants INSERT/SELECT on `contact_card`; refused in Dating if Dating writes to `messages`. Push: "Shared a contact". | Attach → "Contact" (after Plans); card in the bubble with actions; chat list "Contact: Kofi Mensah"; reply kind `contact`. |
| Contacts block | new block type `contacts` (payload: title only); each contact is a block item with `contact` in its fields, validated by `contact_card_ok`; plain_text/search = name + role only. | block view (list, add, edit, remove, reorder, partner live sync like checklist); entry in the block picker. |
| Table column | column type `contact`; a cell value is a contact (validated). | cell shows the name chip; tap opens actions; edit opens picker/form. |
| To-do / checklist item | item details gain `contact` (one, validated). | Item details "Contact" row; the to-do row shows a call button when a phone exists. |

## Templates (new plans only; bump template versions)

- Events → contacts block **Suppliers**
- Trips → **Trip contacts**
- Baby → **Midwife & hospital**
- Family → **Who to call**
- Home & bills → **Useful numbers**

Template guides ("Read more") gain one line each; the user manual gets the
Contacts block topic. Not in Date nights, Goals, Diet, Next visit, Notes
templates (Notes can add the block from the picker).

## Privacy

Third-party data: included in Download my data, cleared with plan / account
deletion (existing purges cover block items and messages), never in push,
never to AI, search covers name and role only.

## Phases

1. Shared contact + chat sharing.
2. Contacts block.
3. Table column + item contact.
4. Templates + guides + manual.

## Left to the builder

Package choice within the constraints; exact layout using the existing
universal widgets (CardInkWell, BottomSheetHeader, SearchFormField, etc.);
wording follows the fluid-wording rule.
