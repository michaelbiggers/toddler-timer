# Remember verified collection access across launches

Families should be able to start a timer immediately with their saved artwork, even after weeks offline. Persist the last verified collection access independently of RevenueCat’s cache and load it before resolving artwork. Accept delayed detection of refunds or lost Family Sharing access in exchange for one explicit background refresh per cold launch and no polling.

Apply purchases and restores immediately. A fresh, successful, authoritative RevenueCat response showing an entitlement is no longer active is sufficient to remove that collection without diagnosing the cause. Missing configuration, failed requests, stale data and responses older than a verified purchase or restore cannot revoke access.
