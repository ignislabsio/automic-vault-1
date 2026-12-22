# 0085: Initiate complete Blessing review on the enrolled iPhone

Status: Proposed (IGN-1996)

## Context

The Mac Blessing review opens a window before requesting authority-change
Approval. A locked console cannot show that window, so an enrolled iPhone never
receives a request. A Launcher Endorsement authorizes use of an existing exact
Blessing; it cannot authorize creating one.

## Decision

When iPhone Approval is enabled, initiate a complete Blessing review directly
through the existing encrypted authority-change request, without opening a Mac
window. Include the full proposed script, full available previous reviewed
script, declaration, capability ceiling, warnings and exact Launcher signing
requirements. Never truncate source. Reviews exceeding the bounded transport
fail closed. No new Secret Value disclosure or automatic grant is introduced.

`av bless --phone` uses a distinct operation so a new CLI cannot accidentally
fall back to an old service's Mac-only review. It requires enabled iPhone
Approval. Default Blessing requests also use the phone when enabled; the local
review remains available when phone Approval is disabled.

Bind the request to caller cancellation. After Approval, recheck the exact
script bytes, declaration, Launcher Endorsements and prior persisted Blessing
before saving. Denial, cancellation, changed review state, unavailable phone
Approval and failed persistence finish the request without granting authority.

## Verification and release boundary

Focused parser and complete-review tests cover compatibility and fail-closed
content bounds. The signed release must additionally prove a locked-console
round trip on an enrolled phone, denial and caller cancellation. Source tests
do not establish that live evidence. No ad-hoc replacement of a signed installed
CLI or app is part of this change.
