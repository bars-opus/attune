# Send location: picker, live location, request location

Owner approved 2026-12-11 ("Yes build it"). Built on main, uncommitted; the
owner pushes migrations and deploys functions.

## Why

The chat's "Share where you are" sheet sends only a label you type. Couples
want the familiar flow: a map, search, nearby places, send a precise place
with a note or photo. And in an emergency someone must be able to share
where they are, live, fast.

The owner's ruling (2026-12-11): leaving live location or requests out does
not stop a controlling partner (they move to another app) and it removes a
real emergency tool. So build them, designed so Attune is never the
instrument of control, and say so in the product.

## Phases

1. **Picker** — replaces SharePlaceSheet as the Attach > Location flow.
2. **Live location** — sender-started, time-limited, no history.
3. **Request location** — a soft ask, rate-limited, with the first-use note
   and a private frequent-request check.

Not in Dating chat (own composer; the server refuses it too).

## Phase 1 — the picker

A tall bottom sheet over the chat (the chat stays in view at the top):

- Header: Cancel, title "Send location", refresh (re-read my position).
- "Search or enter an address" (SearchFormField; the app's existing location
  search `LocationService.getLocationSuggestions`, place mode).
- A Mapbox map (the app already ships `mapbox_maps_flutter` with telemetry
  off; reuse the couple map's setup). A fixed centre pin: drag the map to
  choose a point. Buttons on the map: recentre on me; an info button that
  explains what is shared.
- Bottom list (a draggable panel like the screenshot):
  - "Share live location" (phase 2; hidden until it exists)
  - "Request location" (phase 3; hidden until it exists)
  - "Nearby places" header; first row "Send your current location ·
    Accurate to N m" (from the fix's accuracy); then nearby places
    (cafés, shops…) around the pin; while searching, the search results.
    Nearby places need a POI-around-a-point search; use Mapbox (Search Box
    API category/reverse or geocoding with types=poi) with the existing
    token if the current search can't do it. "No nearby places found" when
    empty.
  - When the map is dragged off my position, the first row becomes "Send
    this location" (the pin).
- Choosing a row opens the **caption step**: the existing
  `showChatCardCaptionSheet` pattern (keyboard up, send with or without a
  note, the card's close dismisses) with a place card preview and an
  "Add a photo" button. The photo goes through the ordinary image pipeline
  (EXIF strip), as SharePlaceSheet does today.
- The message: the existing 'place' media type and `place_updates` row
  (label = the place name or "My location", note, lat, lng, city,
  country). Check `post_place_update` and extend it only if needed (e.g. a
  precise flag or accuracy). Sending is always the sender's explicit act.
- The bubble (`place_update_bubble.dart`): a small static map picture with
  the pin (Mapbox Static Images API, cached; no live map per bubble), the
  name, the note; tap opens Apple/Google Maps at the point.
- Location permission: "While using the app". Denied → the sheet still
  works through search (no "my location" row) with a plain sentence and a
  Settings link.

## Phase 2 — live location

- Start from the picker: choose 15 minutes, 1 hour or 8 hours. Never
  indefinite.
- A live message card in the chat: "Ama is sharing live location · until
  9:40", a live map picture updating; ends as "Live location ended".
- Sender sees a banner in the chat while sharing: "You're sharing your
  location until 9:40 · Stop". Stop at any time from the banner or the card.
- Auto-stops: time up; quick exit; chat pause / relationship pause or end;
  sign-out; the user turns location off. Server enforces expiry too (a
  share past its end is ended and its point deleted by the server, e.g. a
  cron or on read).
- No history: one row per live share holding only the latest point; the
  point is deleted when the share ends. The partner never sees a trail.
- Exact location (emergency use).
- Updates: about every 15–30 s or on ~25 m movement; background updates
  while sharing. iOS: "While using" authorization with
  allowsBackgroundLocationUpdates + the blue indicator (UIBackgroundModes
  location); no "Always". Android: a foreground service notification while
  sharing ("Sharing your location with <chat name> until 9:40 · Stop").
  Write the store-review wording into the report.
- Realtime to the partner through the existing chat realtime path or a
  table subscription with RLS (members of the relationship only).
- Push: "Ama started sharing live location" (no place, no coordinates).
- Download my data: live shares appear as started/ended times only, no
  points.

## Phase 3 — request location

- "Request location" in the picker sends a request card: "Kofi would like
  to know where you are" with **Share my location** (opens the picker
  for the recipient, where they choose one place or live for a set time).
- No declined/ignored/seen state for requests, no reminders. Not answering
  looks the same as not seeing it.
- Server rate limit: one request per sender per relationship per hour.
- First-use note (once per user, shown before the first live share and
  before the first request): "Share your location only because you want
  to. No one, including your partner, should pressure you into it. If you
  feel pressured or unsafe, help is here." with a link to the app's
  existing safety resources, and "In an emergency, call your local
  emergency number." Attune is not an emergency service.
- Private frequent-request check: when a user receives 3 or more requests
  in 24 hours, they alone see a gentle note in the chat (not a push):
  "Being asked often where you are? You never have to share." with the
  resources link. Rule-based, never AI; the sender never knows (permanent
  constraint 3: safety notices go to the at-risk user only).
- Push for a request stays neutral ("New message"), following the push
  preview rules (`previewBody`); no location detail in any push, ever.

## Privacy and safety (all phases)

- Never automatic: every share is the sender's tap.
- No location in push, search text or AI analysis (place/live/request
  messages are set aside from message analysis like contacts).
- Quick exit, pause, end and deletion clear live shares and their points.
- Export: places as sent; live shares as times only; requests as a line.

## Left to the builder

Exact layout with the app's universal widgets (CircleAppBar/BottomSheetHeader,
SearchFormField, CardInkWell, InfoRowWidget…), Mapbox endpoints within the
existing token, the background-location package configuration, wording per
the fluid-wording rule.
