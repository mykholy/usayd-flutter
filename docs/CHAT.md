# Learner–teacher chat (USYD-756)

Status: **design preview only**. The inbox runs on sample data in dev builds
and tests, behind the `chatV1` flag. Production has no chat: the flag is
off, the routes are not registered, and the data sources fail with
`NOT_INTEGRATED`.

| Sub-task | Scope | State |
|---|---|---|
| USYD-765 | Foundation + inbox, in three stacked PRs: 1 · domain, data, sample peer, view model; 2 · inbox screen and routes; 3 · messages button, search, filters, swipe and quick actions | in review |
| USYD-766 | Conversation thread, in stacked PRs: 1 · contract, thread rules and sample threads; 2 · view model and outbox; 3 · shared chat widgets, strings and paging retry; 4 · thread screen; 5 · composer and motion | in progress |
| USYD-767 | Interactions, in stacked PRs: 1 · contract and message rules; 2 · view-model actions and sample data; 3 · quotes, reactions, edited and deleted lines in the bubble; 4 · long-press menu, the reply/edit bar, action notes; 5 · swipe to reply, jump to the quoted message, teacher quick replies | in progress |
| USYD-768 | Rich messages, in stacked PRs: 1 · message bodies, the `video` kind, large emoji, samples and the proposed upload contract; 2 · voice notes and recitations play in place (player port, waveform, speed, the teacher's grade); 3 · homework (marked done by the learner), Qur'an passage and lesson summary cards; 4 · photo, video and file cards, and large emoji; 5 · the emoji panel in the composer; 6 · attaching a photo, a video or a file (picker port, proposed upload, outbox); 7 · recording a voice note (recorder port, recording bar; hold to record, slide to cancel, lock) | in progress |
| USYD-757 | Backend: REST + Socket.IO `/chat` | PROPOSED, not approved |

## What the inbox does

- Opens from the messages button in the learner Today header and the
  teacher Today header. The button shows the unread count, without muted
  conversations.
- Pinned conversations come first, in their own card. The rest are ordered
  by last activity.
- Each row shows:
  - initials on a tone that stays the same for each person, and a dot when
    they are online;
  - the name and role;
  - the last message, with an icon for its kind (voice, recitation,
    homework…), or the words “typing…” with animated dots;
  - for my own messages, delivery ticks: sending, sent, delivered, read,
    failed;
  - the time: the hour today, “Yesterday”, the weekday within a week,
    otherwise the date;
  - an unread badge, which is grey when the conversation is muted.
- Swipe in the reading direction to mark a conversation read or unread.
  Swipe the other way to pin or unpin it. A long press opens a sheet with
  pin, mute and read.
- Screen readers hear one label per row and get the same three actions as
  custom actions.
- Search ignores case, Arabic diacritics and letter variants (أ إ آ → ا,
  ة → ه, ى → ي). Filters: All · Unread · Pinned.
- Pin, mute and read show at once. If the server refuses, the change is
  rolled back.

## Thread rules (USYD-766)

- History comes in pages of 30, oldest first. Scrolling up loads the page
  before the oldest message loaded.
- Messages are ordered by `seq`. My messages that the server has not
  confirmed yet come last, in the order I sent them. A message is matched
  by its id, or by its client id once confirmed, so the echo of my own
  message never shows twice.
- Delivery ticks only move forward: sent, then delivered, then read. A late
  “delivered” never undoes “read”, and a receipt covers my earlier messages
  too. Only a message that is still sending can fail; Retry sends it again.
- A run is consecutive messages from the same sender, on the same day, less
  than 5 minutes apart. The last message of a run carries the tail.
- A day line sits above the first message of each day, and “New messages”
  above the first message that was unread when the thread opened. System
  events (a lesson booked or moved) show as centred pills.
- Each message reads in its own direction, from its first strong letter:
  Arabic right to left, Latin left to right. A message without letters
  follows the app.

## Sending and reading (USYD-766)

- My message shows at once, with a clock. The outbox sends it over the live
  connection. While the connection is down the message waits, and messages
  go out in order as soon as it is back, even if I have left the thread. A
  message the server refuses shows “Not sent” with Retry.
- The thread sends the read receipt when it opens with unread messages, and
  for each message that arrives while it is open. Opening a conversation
  clears its badge in the inbox at once; `conversation:read` keeps my other
  screens in step.
- “Typing” goes out with the first letter. It stops after 4 s without a
  change, when the text is cleared, or when I send.
- An older page that fails is asked for again when I scroll to the top,
  and not sooner than 3 s after the failure, so a dead server is not
  hammered.
- In dev builds the sample socket goes down with the app connection (dev
  menu “Server down”, or airplane mode), so the outbox can be tried.

## The thread screen (USYD-766)

- **Header.** Night surface with back, the other person's avatar and
  presence dot, their name, then “typing…” in lamp gold, “Online” with a
  green dot, or “Last seen …”, followed by their role. The more menu pins,
  mutes, or opens Help & support. A parchment lip rounds the top of the
  conversation, so older messages slide under it.
- **Next lesson.** When the conversation has a booked lesson that has not
  ended, a chip under the header shows its time and title. Inside the join
  window it lights up with Join: the learner goes to the classroom; the
  teacher goes to the teacher classroom on the web. The chip switches by
  itself when the window opens or closes.
- **Bubbles.** Mine at the end in the night brand with a soft lamp glow
  (a lighter teal in dark mode); theirs at the start on the raised surface.
  Bubbles of one run join with small corners, and the last one has a tail.
  Time and delivery ticks sit inside the bubble, after the text when it
  fits. A failed message says “Not sent. Tap to try again.”
- **Homework, passages and lesson summaries (USYD-768).** Homework shows
  the task and when it is due (“Due today”, “Due tomorrow”, the weekday,
  else the date; “Overdue” in the error tone; “Done” in the success
  tone). The learner taps Mark as done; tapped again, it takes it back. It
  shows at once and goes back if the server refuses. The teacher sees the
  learner's progress, without the button. A Qur'an passage shows the
  server's label, the surah and ayat, and Open passage: a sheet of ayah
  slots, never the text (O-06, `quran_source_v1`). A lesson summary sits
  under its kind with a side rule. Screen readers hear the status or the
  ayat, and get Mark as done (or not done) and Open passage as actions.
- **Photos, videos and files (USYD-768).** A photo shows in its own shape
  (between portrait 3:4 and wide 19:10, at most 300 pt tall) with its
  caption under it; until the picture arrives, a soft tile with the photo
  icon keeps its place. A video shows its first frame, a round play button
  and its length. A file shows a badge with its type, its name and its
  size (“240 KB · PDF”, Arabic «٢٤٠ ك.ب»). Opening any of them waits for
  the media integration (signed URLs, USYD-757), so a tap says so. Screen
  readers hear a file's name and size and get View photo, Play video or
  Open file.
- **Large emoji (USYD-768).** A text of one to three emoji and nothing
  else shows large, without a bubble, with the time and tick in the
  page's colours.
- **Voice notes and recitations (USYD-768).** They play in place: a round
  play button (lamp gold on mine, the brand on theirs), the waveform that
  fills as it plays (a tap jumps there, from the reading start), the time,
  and a speed chip that goes 1× → 1.5× → 2×. One note plays at a time;
  closing the thread stops it. A recitation names its passage and shows
  the teacher's grade with the tajweed points as chips; mine waits for the
  grade. Screen readers hear the progress and get Play or Pause and Speed
  as actions. The player is the `ChatPlayback` port: dev builds simulate
  the clock (no sound); production has no player until the audio package
  and signed media URLs are approved, so a tap says playback is coming.
- **Markers.** Day pills (“Today”, “Yesterday”, the weekday within a week,
  else the date); “N new messages” above the first unread message at
  opening; notices such as “A lesson was booked” as centred pills; the
  other person's typing as a bubble with three dots.
- **Scrolling.** Newest at the bottom. Near the top, the older page loads
  without moving what is on screen. Further than a screen from the bottom, a
  round button goes back to the latest message and counts what arrived
  meanwhile; my own message always scrolls to the bottom.
- **Composer.** A rounded field that grows to five lines and takes the
  direction of what is typed (Arabic right to left, Latin left to right).
  While it is empty the round button is the mic; with the first letter it
  turns into a lamp-gold Send with a quick turn. Send gives a light haptic,
  clears the field and stops “typing”. The mic records a voice note (see
  below). Offline, a note
  above the field says the messages go out when the connection is back.
  Dragging the conversation hides the keyboard.
- **Emoji (USYD-768).** The smile key at the start of the field swaps the
  keyboard for the emoji panel (and the keyboard key swaps it back; a tap
  in the field or Back does too). Five tabs — smileys, hands, hearts,
  nature, study — hold a short, curated set; no emoji package. A tap types
  the emoji where the cursor is; Delete takes away one whole emoji, even
  one made of several code points, and points the way the language reads.
  The panel stays open after Send; one to three emoji alone arrive large.
- **Attaching (USYD-768).** The paperclip at the end of the field (not
  while editing) opens a sheet: Camera (a photo taken now), Photo, Video,
  File. What is picked goes
  out at once, as a reply while replying: it shows with a clock, uploads
  (`post__api_v1_chat_uploads`), then goes out with `uploadId` like text,
  and waits in the outbox while offline. A failed upload or send turns the
  message failed; Retry sends it again, without uploading a file that is
  already up. The picker is the `ChatMediaPicker` port: dev builds pick
  sample files; production has none until the media packages are
  approved, so the paperclip says attaching is coming.
- **Recording a voice note (USYD-768).** A tap on the mic starts
  recording, with a firm haptic. The field gives way to the recording bar:
  Delete, a red dot that breathes (still under reduced motion), the time,
  and the live levels with the newest at the end edge (the left in
  Arabic). The round button turns into a lamp-gold Send, and the keyboard
  and the emoji panel close. Send puts the voice note in the thread at
  once, with its waveform; it uploads and goes out like a photo, as a
  reply while replying. Delete, Back or leaving the thread throws the
  recording away (“Recording deleted.”). Holding the mic records too: the
  held mic grows lamp-gold, “‹ Slide to cancel” stands in for Delete and
  the levels, and a lock floats above the mic. Sliding toward the start
  edge (the right in Arabic) throws it away; sliding up locks it, and it
  then works as after a tap (“Recording locked”); letting go sends it.
  The hold is hidden from screen readers, which use the tap. Under a
  second is not sent, and a note says so. At 5:00 (provisional) it is sent as it is, and a note
  says so. Screen readers hear “Recording a voice message” when it starts;
  the bar reads that with the time, and the keys are “Delete recording”
  and “Send voice message”. The recorder is the `ChatRecorder` port: dev
  builds simulate one without the microphone (nothing is heard or kept);
  production has none, so the mic says voice messages are coming (also as
  its screen-reader hint).
- **Motion.** A message that arrives while the thread is open, mine or
  theirs, rises in from its sender's side (lift, fade, slight scale), and so
  does the typing bubble. Messages already there and older pages stay
  still. Under reduced motion nothing moves.
- **States.** Loading shows bubble-shaped placeholders and a quiet header;
  an error offers Retry; an empty thread says “No messages yet. Start with
  a salam.”
- **Screen readers.** A bubble reads sender, text, time and, for mine,
  delivery; a failed one adds the retry hint and a tap action. The header
  reads as one heading; day pills are headings; the latest button is
  announced only while it shows.

## Message actions (USYD-767)

`MessageRules` decides what each message allows; the view model's
`ThreadActions` carry them out.

| Action | Allowed on | Notes |
|---|---|---|
| Reply | Confirmed messages, not deleted, not a system notice | The quote shows above the composer and travels with my message. Tapping a quote loads older pages (up to 10) until the original shows. |
| React | The same | One reaction per person, from 👍 ❤️ 🤲 🌟 ✅. The same one again takes it back; another replaces it. |
| Copy | Anything with text | Even before the server confirms it. |
| Edit | My text messages, within 15 minutes | Send saves it; the bubble is marked edited. |
| Delete for everyone | My messages, within 15 minutes | Leaves a “This message was deleted” line, without text or reactions. |
| Delete for me | Anything but a system notice | Of my unconfirmed messages, only a failed one: it just leaves the outbox. One still sending may be on the wire already. |
| Report | The other side's messages | Recorded for review. |

- Every action shows at once and is rolled back if the server refuses. The
  result tells the screen whether to say it failed.
- A change made elsewhere (my other device, or the other side) arrives as
  `message:updated` and replaces the message by id. A reply to, or an edit
  of, a message that gets deleted ends.
- The 15-minute windows come from the USYD-767 scope, and the server
  enforces them too. Both wait for the owner's confirmation (see below).

### In the thread

- **Long-press** on a bubble (medium haptic) opens a sheet: the message in
  a quiet card, the five reactions in large round buttons that pop in one
  after another (mine is ringed in lamp gold), then the actions the rules
  allow for it. Deleting and reporting ask first, in the destructive
  confirm dialog.
- **Reactions** sit as small pills under the bubble, overlapping its edge;
  the count shows from two. Tapping a pill reacts with it, or takes mine
  back.
- **A reply** carries a quote on top of the bubble: an accent bar, the
  sender and two lines of the original, as the server's `replyTo` gives
  it.
- **Swipe to reply.** Dragging a bubble toward the reading end (right in
  English, left in Arabic) uncovers a reply mark behind it. Past 64 px the
  mark lights up with a haptic tick, and letting go starts the reply. The
  bubble springs back either way, at once under reduced motion.
- **A tap on a quote** goes to the original. Older pages load (up to 10),
  the list climbs to it and centres it, and it glows in lamp gold for a
  moment. If it is not there (deleted for me, or further back), a note
  says the original isn't available.
- **Edited and deleted.** “Edited” sits in italics before the time. A
  deleted message keeps one italic line with a ban icon, and no quote,
  kind or reactions.
- **The reply/edit bar** above the field shows who I reply to, or that I
  am editing, with the message's summary and a cross that drops it.
  Editing fills the field with the text and turns Send into a lamp-gold
  check; Save marks the message edited and clears the field.
- **Quick replies (teacher).** While the field is empty, the teacher sees
  four short phrases above it (praise, revise, homework, next lesson). A
  tap puts one in the field, to send as it is or finish first. The copy is
  pending.
- **Results** (copied, reported, failed) show for three seconds as a quiet
  note above the field, announced to screen readers. They move to the app
  toast once USYD-758 is in.
- **Screen readers.** A bubble also reads who it replies to, “Edited” and
  its reactions. Long-press is its action. Reply is a custom action, and
  on a reply so is “Show the original message”, which announces the
  original once it is on screen. Because a bubble takes a long-press, it
  is never under 44 px tall.

## Code map

```
lib/features/chat/
  domain/entities/chat_entities.dart     ChatMessage, ChatEvent… (+ conversation.dart,
                                         message_extras.dart: reactions, quotes)
  domain/message_rules.dart              what each message allows (USYD-767)
  domain/inbox_rules.dart                order, filters, search, events, badge
  domain/thread_rules.dart               merge, receipts, runs, separators, direction
  domain/entities/chat_thread.dart       ThreadPage, ChatThread
  domain/chat_outbox.dart                my messages on their way out
  domain/repositories/chat_repository.dart
  data/datasources/chat_remote_data_source.dart
                                         REST port + ChatRealtime (socket) port,
                                         Pending… / Unavailable… production bindings
  data/repositories/chat_repository_impl.dart
  presentation/inbox_screen.dart         UX-CHAT-001 (+ items/ parts)
  presentation/chat_thread_screen.dart   UX-CHAT-002 (+ items/ parts: header, list,
                                         bubble, markers, menu, message sheet,
                                         swipe, jump, quick replies)
  presentation/view_models/inbox_view_model.dart
                                         InboxViewModel + ChatUnreadBadge
  presentation/view_models/thread_view_model.dart
                                         + thread_actions.dart: reply, edit, react,
                                         delete, report, reveal
  presentation/widgets/messages_button.dart
  presentation/widgets/chat_avatar.dart, typing_dots.dart, message_summary.dart
                                         shared by the inbox and the thread
  presentation/widgets/chat_bubble_border.dart
                                         bubble shape: joined runs, tail on the last
  presentation/widgets/next_lesson_chip.dart
                                         next lesson together, Join inside the window
lib/dev/fixtures/fixture_chat_*.dart     sample conversations and threads, simulated
                                         peer, sample message actions
```

`ChatRealtime` is the seam for Socket.IO. The inbox listens to
`ChatRepository.events` while it is open and cancels when it closes.
Listening connects the socket and cancelling the last listener disconnects
it. The Socket.IO client package is added with the adapter, once USYD-757
is approved. Until then nothing in the app opens a socket.

In dev builds the sample peer follows a short, finite script while the inbox
or a thread is open. It starts typing after 3 s, sends a message, comes
online, then reads my last message. If both close, the script stops and
continues from the same step next time. When I send a message, the peer
receives it after 1 s, reads it after 2.5 s, starts typing, and answers
after 5.5 s.
Every sample thread has older history, so paging can be tried.

## Proposed contract (USYD-757: not approved)

This is the shape the app is built against. The backend owner must approve
it before any of it is integrated. Every call stays behind
`proposed_api_v1`.

### REST

| Operation | Request | Response |
|---|---|---|
| `get__api_v1_conversations` | `GET /api/v1/conversations` | `{ "data": [Conversation] }` |
| `get__api_v1_conversations_id` | `GET /api/v1/conversations/{id}` | `{ "data": Conversation }` |
| `get__api_v1_conversations_id_messages` | `GET /api/v1/conversations/{id}/messages?before={seq}&limit=30` | `{ "data": [Message], "hasMore": bool }`, oldest first |
| `patch__api_v1_conversations_id` | `PATCH /api/v1/conversations/{id}` with `{ "pinned"?, "muted"?, "markedUnread"? }` | `204` |
| `patch__api_v1_conversations_id_messages_mid` | `PATCH /api/v1/conversations/{id}/messages/{messageId}` with `{ "text" }` | `{ "data": Message }` with `editedAt`; `409` after the edit window |
| `delete__api_v1_conversations_id_messages_mid` | `DELETE /api/v1/conversations/{id}/messages/{messageId}?scope=me\|everyone` | `204`; `409` for everyone after the window or on someone else's message |
| `put__api_v1_conversations_id_messages_mid_reaction` | `PUT /api/v1/conversations/{id}/messages/{messageId}/reaction` with `{ "reaction": "thumbsUp \| heart \| dua \| star \| check" \| null }` | `{ "data": Message }` |
| `post__api_v1_conversations_id_messages_mid_report` | `POST /api/v1/conversations/{id}/messages/{messageId}/report` | `202`; `409` on my own message |
| `post__api_v1_chat_uploads` | `POST /api/v1/chat/uploads` with `{ conversationId, kind: "image \| video \| file \| voice \| recitation", name, bytes, mime }` (USYD-768) | `{ "data": { "uploadId", "uploadUrl", "expiresAt" } }`: a presigned `PUT`. `413` over the size limit, `415` for a type that is not allowed, `403` when the conversation may not receive media |
| `patch__api_v1_conversations_id_messages_mid_homework` | `PATCH /api/v1/conversations/{id}/messages/{messageId}/homework` with `{ "done": bool }` (USYD-768) | `{ "data": Message }`; learners only |

Pinned, muted and marked-unread apply to the calling user only.
`clientId` is set on my own messages: the server keeps it and drops a second
send with the same `clientId`. `nextLesson` is the next booked lesson
between the two people, or `null`.

```json
{
  "id": "c-123",
  "peer": { "id": "u-9", "name": "…", "role": { "ar": "…", "en": "…" } },
  "lastMessage": {
    "id": "m-77", "seq": 42, "senderId": "u-9", "clientId": null,
    "kind": "text | voice | image | video | file | recitation | homework | quran | lesson | system",
    "text": "…", "durationMs": 84000, "sentAt": "2026-12-05T09:40:00Z",
    "body": { "waveform": [0.2, 0.7], "grade": { "label": "…", "notes": ["…"] } },
    "status": "sending | sent | delivered | read | failed",
    "replyTo": { "messageId": "m-70", "senderId": "u-1", "kind": "text", "text": "…", "durationMs": null },
    "reactions": { "heart": 2, "dua": 1 }, "myReaction": "heart",
    "editedAt": null, "deleted": false
  },
  "unread": 2, "markedUnread": false, "pinned": true, "muted": false,
  "presence": { "online": true, "lastSeenAt": null },
  "nextLesson": {
    "bookingId": "b1", "lessonId": "lesson-b1",
    "startAt": "2026-12-05T16:00:00Z", "endAt": "2026-12-05T16:45:00Z",
    "title": { "ar": "…", "en": "…" }
  }
}
```

`body` depends on `kind` (USYD-768), and the app ignores one that does not
match:

| Kind | `body` |
|---|---|
| `voice`, `recitation` | `{ "waveform": [0–1, …], "grade"?: { "label", "notes": [] } }`; the grade is the teacher's, in the curriculum's words |
| `image`, `video`, `file` | `{ "name", "bytes", "mime", "aspect"?, "url", "thumbnailUrl"? }`; `url` is short-lived and signed; a video's length is `durationMs` |
| `homework` | `{ "due"?: ISO time, "done": bool }` |
| `quran` | `{ "surah", "fromAyah", "toAyah" }`; `text` is the label. No ayah text: it comes from the approved source (O-06) |
| `lesson` | `{ "lessonId" }` |

Homework is also set in lesson reports (`homeworkTasks` in
`post__lessons__lessonId__report`). If those tasks get their own done
state, the chat card should point at the task (`taskId`) instead of
`patch__…_homework`. The owner chooses one source of truth.

Sending media: upload to the presigned URL first, then `chat:send` with
`uploadId`. Size and type limits, and the longest video, are the server's,
and the app shows the server's refusal.

### Socket.IO namespace `/chat`

- **Connecting:** the client connects with
  `auth: { token: <access token> }`, and the server rejects expired tokens.
  The client reconnects with backoff.
- **Missed messages:** after a reconnect, the thread reloads its latest page
  over REST and merges it by id.

| Direction | Event | Payload |
|---|---|---|
| server → client | `chat:message` | `Message` |
| server → client | `chat:delivered` | `{ conversationId, messageId }` |
| server → client | `chat:read` | `{ conversationId, messageId }` |
| server → client | `chat:typing` | `{ conversationId, typing }` |
| server → client | `presence:update` | `{ conversationId, online, lastSeenAt }` |
| server → client | `conversation:read` | `{ conversationId, seq }`: I read up to `seq`, on this device or another |
| server → client | `message:updated` | `Message`, after an edit, a delete for everyone or a reaction; `myReaction` is the receiver's own |
| client → server | `chat:send` | `{ conversationId, clientId, kind, text, replyToId?, uploadId?, durationMs? }`, acknowledged with `{ ok: true, message }` or `{ ok: false, error }` |
| client → server | `chat:read` | `{ conversationId, seq }` |
| client → server | `chat:typing` | `{ conversationId, typing }` (thread only) |

## Decisions still open

- **Safeguarding for minors (USYD-31).** Kids mode has no messages button,
  and the route guard sends Kids mode away from `/messages`. Whether minors
  may chat, and with what oversight, is the owner's decision. The owner also
  decides whether a guardian can see the messages.
- **The `chatV1` flag** is not in `10_roadmap/FEATURE_FLAGS.csv` yet. The
  owner adds it along with the safeguarding policy.
- **Copy:** every chat string is marked `COPY-PENDING (USYD-765)` or
  `(USYD-767)` in the ARB files.
- **Edit and delete windows (USYD-767):** 15 minutes each, from the
  ticket's scope. The owner confirms them with the backend contract.
- **Reports (USYD-767):** who reviews a reported message, what the reporter
  is told, and whether reports from minors' conversations go to a guardian.
  The owner decides, together with USYD-31.
- **Quotes of a deleted message (USYD-767):** the app shows the `replyTo`
  the server sends. Whether a reply keeps the quoted text after the
  original is deleted for everyone is a privacy decision for the owner,
  enforced by the server.
- **Media from minors (USYD-768 against USYD-31):** the request is that a
  learner can send photos, files, voice notes and short videos. The
  proposed safeguarding policy says no media from minors. The owner
  decides before production. The server enforces it with `403` on upload.
- **Upload limits (USYD-768):** sizes, types and the longest video belong
  to the upload contract (USYD-757), not the app.
- **Voice and recitation (O-05, `recording_v1`):** they play on sample
  data. Real playback needs an audio package and signed media URLs
  (USYD-757). Recording (USYD-768) is built against the `ChatRecorder`
  port: a real recorder needs the audio package, the microphone permission
  text and O-05 consent, and is bound only with `recording_v1` on.
  Recordings from minors follow the media decision (USYD-31).
- **Longest voice note (USYD-768):** the app stops at 5:00 and sends. That
  is provisional; the upload contract (USYD-757) sets the real limit.
- **Homework done (USYD-768):** marking from the chat uses the proposed
  `patch__…_homework`. If lesson reports' `homeworkTasks` get their own
  done state, the owner picks one source of truth and the card follows it.
  The teacher seeing the learner's tick is part of the same decision.
- **Lesson summary destination (USYD-768):** there is no learner screen
  for a lesson's report, so the card does not open anything yet. The
  owner decides where it leads (a report screen, or the lesson in the
  schedule).
- **Opening media (USYD-768):** the in-app photo viewer, the video player
  and opening files need the media package and signed URLs; they are
  listed for review with the audio player, not added.
- **Picking media (USYD-768):** the device picker (photos, videos, files,
  and the camera for a photo; a video from the camera can come with it)
  needs a package and the platform permissions text (camera, photos); a caption
  and a preview before sending can come with it. Size and type limits
  stay the server's (413/415), and media from minors waits for USYD-31
  (403).
- **Copy (USYD-768):** the new strings are `COPY-PENDING (USYD-768)`.
