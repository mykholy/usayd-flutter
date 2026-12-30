# Password recovery and help (USYD-763)

Recovery (UX-AUTH-004): `/auth/recover`, behind `account_recovery_v1`, off in
production where "Forgot password?" keeps opening the web. Proposed
operations USYD-477 and USYD-478; production reports `NOT_INTEGRATED`. No
step says whether an account exists. The sample code in dev is 123456.
