# Notifications (USYD-760)

The inbox behind the header bell. `notifications_v1` (`FeatureFlags.notificationsV1`)
is off in production and on in the dev design preview, on sample data.

## Contract (PROPOSED, not approved)

| Operation | Task | Note |
|---|---|---|
| `GET /api/v1/me/notifications` | USYD-481 | cursor pages |
| `POST /api/v1/me/notifications/read` | USYD-482 | the request body is not specified; the app sends ids, or "all" |
| `DELETE /api/v1/me/notifications/{id}` | none | swipe to dismiss needs it |
| `GET` / `PUT /api/v1/me/notification-preferences` | none | topics, reminder lead, push, quiet hours |

The item fields (category, title, body, time, read, target kind and id, money)
are the app's proposal. A target is a kind and an id, never a route or URL.
Production binds `PendingNotificationsRemoteDataSource` (NOT_INTEGRATED).

## Rules

* A child (Kids profile or limited mode) sees nothing about money. Kids mode
  has no message notifications (USYD-31). The server must enforce both.
* "Today" is the calendar day in the user's time zone.
* Preferences are saved only on Save; a retry reuses the idempotency key and
  a changed choice gets a new one.
* Kids mode offers no teacher-message topic, and a child no product news.

## Open owner decisions

* Default topics and the reminder times offered (the app's are samples).
* Whether a lesson reminder may break quiet hours.
* Channels besides push.

## Permissions and privacy

Behind `privacy_settings_v1` (off in production).

* `DevicePermissions` only reads states and opens the system settings. No
  permission package is added: production reports "cannot be checked". A
  package needs review first.
* Data and deletion requests are **requests only**
  (`GET`/`POST /api/v1/me/data-requests`, PROPOSED, no backend task). The app
  never signs out or says anything was deleted.
* A child cannot send a request; the guardian rule is an owner decision (O-04).
* The privacy policy link is an owner content slot (`legal.privacy_policy`,
  not yet in the content register).

A minor also sees where the guardian's consent stands on /settings/privacy, read
from the proposed invitation read (G15) and only while `guardian_consent_v1` is
on. A decline shows no reason.
