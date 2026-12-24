/// Where the review step is.
enum CheckoutPhase {
  holding, // asking the server to keep the times
  held, // kept; the quote may be showing
  partial, // some were taken: back to the schedule with them marked
  taken, // all were taken (409)
  expired, // the hold ran out: “Your times were released”
  notSold, // 422: the plan is not sold in this market
  tooMany, // 429
  needsConsent, // 403: the child has no approved consent
  failed, // anything else (retry)
}
