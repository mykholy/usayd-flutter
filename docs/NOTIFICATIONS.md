# Notifications (USYD-760)

The inbox behind the header bell. `notifications_v1` (`FeatureFlags.notificationsV1`)
is off in production and on in the dev design preview, on sample data.

## Contract (PROPOSED, not approved)

| Operation | Task | Note |
|---|---|---|
| `GET /api/v1/me/notifications` | USYD-481 | cursor pages |
| `POST /api/v1/me/notifications/read` | USYD-482 | the request body is not specified; the app sends ids, or "all" |
| `DELETE /api/v1/me/notifications/{id}` | none | swipe to dismiss needs it |

The item fields (category, title, body, time, read, target kind and id, money)
are the app's proposal. A target is a kind and an id, never a route or URL.
Production binds `PendingNotificationsRemoteDataSource` (NOT_INTEGRATED).

## Rules

* A child (Kids profile or limited mode) sees nothing about money. Kids mode
  has no message notifications (USYD-31). The server must enforce both.
* "Today" is the calendar day in the user's time zone.
