# VSAM Module 04 · VSAM Refresher

Attempt each exercise before reading its self-check.

## 1. Match an access need to a file organization

Choose a VSAM organization for each job. Find an account by its five-byte ID, replay events in arrival order, access fixed 34-byte slots by number, access numbered records of varying length, and store subsystem-managed pages.

**Self-check**

Choose KSDS for the account lookup, ESDS for arrival order, fixed RRDS for fixed slots, variable RRDS for numbered variable records, and LDS for the subsystem-managed pages.

## 2. Read the three private catalog entries

Use Lab 1's expected catalog result or its actual output. Find `.EVENTS`, `.SLOTS` and `.PAGES`. State which two definitions use a 34-byte record layout and which data set exposes bytes without a logical record boundary.

**Self-check**

`.EVENTS` is `NONINDEXED` (ESDS) with 34-byte records. `.SLOTS` is `NUMBERED` (fixed RRDS) with 34-byte records. `.PAGES` is `LINEAR` (LDS). The catalog read identifies the definitions for empty clusters.

## 3. Distinguish RBA, RRN and account ID

Suppose an application appends account `20002` to an ESDS and writes the same row to slot 2 of an RRDS. Name the identifier used to retrieve the record directly in each file, then name the identifier used in the original KSDS.

**Self-check**

For the ESDS, use the actual relative byte address obtained through a supported interface. For the RRDS, use RRN 2. For the banking KSDS, use the complete primary key `20002`. Neither the account number nor the slot number gives the ESDS byte address.

## 4. Recognize an unoccupied relative slot

Draw fixed RRDS slots 1–4 after writing account `10001` at 1 and `30003` at 3. Identify the empty slots. Explain what remains the same for an application when its storage design changes to a variable RRDS.

**Self-check**

Slots 2 and 4 are unoccupied. The application still identifies records by RRN when using a variable RRDS. The storage layout and allowed record lengths change.

## 5. Browse a short prefix and stop at its boundary

On the three opening keys, predict the result of an exact lookup on `20002`. Then predict the matching keys in an interface that supports a generic browse with prefix `20`, and identify where the browse must stop collecting matches.

**Self-check**

The exact read returns Alan Turing at key `20002`. The generic browse includes `20002` alone. If browsing continues to `30003`, its full key lies outside `20`, so omit it and stop collecting matches.

## 6. Derive the alternate key from the record layout

Mark the three ranges in a 34-byte banking record. Derive the two arguments for `KEYS` on the name AIX and check that the primary definition stays the same.

**Self-check**

ID is positions 1–5, name is 6–25 and cents is 26–34. The indexed name is length 20 and starts after the first five bytes, giving `KEYS(20 5)`. The primary key is still `KEYS(5 0)`.

## 7. Compare base order with path order

Write the account keys and cents in original base order. Now predict the order of the same three records through `.NAMEPATH` and compare with Lab 2's expected output.

**Self-check**

Base order is `10001`/`000100000`, `20002`/`000050000`, `30003`/`000000000`. The path returns `30003`/`000000000`, `20002`/`000050000`, `10001`/`000100000` because Ada precedes Alan and Grace. The same three original balances sum to 1500.00 in both orders.

## 8. Account for a duplicate alternate key

On paper, add a fourth account with a distinct ID and exactly the same padded name field as Grace Hopper. Explain how a nonunique AIX can represent the shared name and what the design needs to budget for.

**Self-check**

The padded name is one alternate key pointing to two different base primary keys. `NONUNIQUEKEY` allows it, while `UNIQUEKEY` requires distinct alternate values. AIX record sizing must allow enough primary-key references per name. The exercise imposes no order within the tie.

## 9. Trace the base, AIX and path handoffs

Draw the three cataloged objects used by Lab 2. Place `BLDINDEX` and `UPGRADE` where they act. State which name the supplied `PRINT` targets.

**Self-check**

The account records are in `.ACCTS`, `.NAMEX` relates to that base, and `.NAMEPATH` refers to `.NAMEX`. `BLDINDEX` builds initial alternate entries from the loaded base, while `UPGRADE` places the AIX in the base's automatic maintenance set for eligible opens. `PRINT` names `.NAMEPATH` to reach base records in alternate order.

## 10. Interpret two split counters

Sketch a data CI that cannot fit a new key in the middle of the range. Sketch the difference between an available free CI in its CA and a CA with no available CI. Underline the `FREESPACE(10 5)` value associated with each scale.

**Self-check**

A CI split can redistribute records into a free CI. When there is no free CI in the target CA, a CA split can redistribute data across CAs. In this definition 10 applies within data CIs and 5 applies to CIs left free within a CA. Compare split changes during equivalent runs before treating the counters as a performance signal.

## 11. Identify the evidence for ongoing shared access

A batch reader and an updater both request `DISP=SHR` for the same cluster. List the catalog and runtime details to collect before concluding that the two can run concurrently.

**Self-check**

Record the cataloged cross-region and cross-system `SHAREOPTIONS`, the actual input and update open modes, which clients use RLS, and the site serialization rules. `DISP=SHR` gives the allocation request. In a configured sysplex, RLS can provide record-level serialization and cross-system caching.

## 12. Pick a buffer measurement for two workloads

Describe what you would record before evaluating buffering for a nightly full account scan and a service that repeatedly reads individual keys. Identify which buffers `BUFND` and `BUFNI` refer to.

**Self-check**

Capture the access pattern, current open and buffering mode, elapsed time and I/O for each workload. `BUFND` refers to data buffers and `BUFNI` to index buffers. Compare the same workload before and after one change and account for eligible system-managed buffering.

## 13. Separate structural health from account completeness

Compare the healthy Lab 3 result with Module 03's deliberately partial one-row rebuild. Choose the evidence for key attributes, structural integrity and completeness of the intended account snapshot.

**Self-check**

Use `LISTCAT` for catalog attributes and `EXAMINE` for the reported structural checks. Use `PRINT` or a `REPRO` readback with an independent comparison to establish the expected row count and values. A normally closed, structurally healthy file can still contain only one of the three intended accounts.

## 14. Classify interrupted close and backup evidence

Sketch the recovery evidence for two cases. One cluster was improperly closed, and another must be restored from a known backup after damage. Name the utility family or procedure relevant to each and the final account check they share.

**Self-check**

For a confirmed improper close, assess the host's `VERIFY` procedure and the extra requirements for `VERIFY RECOVER` if relevant to interrupted VSAM processing. For damaged data, identify the valid copy and follow the approved logical `REPRO` rebuild or managed restore. Record actual catalog and utility results and check all intended banking records against the verified source.
