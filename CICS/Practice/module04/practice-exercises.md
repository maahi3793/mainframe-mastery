# CICS Module 04 · BMS Screens and Map Builds

Attempt each exercise before reading its self-check.

## 1. Two B04SET members

A colleague hands you a LOAD member and a COPYLIB member named B04SET. Determine where each goes and how to establish that they pair.

**Self-check**

The compiler consumes the generated symbolic copy. Runtime BMS uses the physical executable. Compare both assemblies with the same source revision and check which copy the COBOL listing actually expanded.

## 2. Five terminal bytes

Draw the attribute, five data bytes and stopper for the ID field starting at position (3,14).

**Self-check**

The attribute is at column 14. Data fits columns 15 through 19. Column 20 contains the next protected attribute. The initial cursor belongs at column 15.

## 3. Boundary defect

A tester can type beyond the five designated positions. Which two pieces of evidence would you inspect?

**Self-check**

Check the protected stopper in the macro at row 3 column 20 and verify that this exact physical map was promoted and loaded. The generated input picture establishes application capacity while the live attribute bounds terminal editing.

## 4. Fix a continuation

A transferred source has an X in column 71 and the following operand starts in column 12. Describe your correction.

**Self-check**

Put the continuation in column 72, then start the next operand at column 16. Browse both records with COLS and reassemble. Investigate the first assembler diagnostic before any downstream errors.

## 5. Validate the attribute design

Choose attributes for the ID, the amount and the title. Leave the malformed-input case available.

**Self-check**

Use UNPROT and IC for the alphanumeric input, ASKIP and BRT for the amount and heading. A letter can reach COBOL for the later five-digit test. Confirm protection on the terminal as part of the acceptance record.

## 6. Restore a damaged literal

An editor compressed two spaces in Alan Turing's name padding. Determine which positions must be restored and explain the risk.

**Self-check**

Restore the 20-byte padded name in bytes 6 to 25 so that the nine digits begin at 26. Shortening a quoted literal moves the digits left and places padding at the end of the record. Compare all 34 positions with the account source.

## 7. Edit the three amounts

Convert the three opening amount strings to cents, then show how ZZZ9.99 renders the values.

**Self-check**

The opening amounts are 100000, 50000 and 0 cents. They display as 1000.00, 500.00 and 0.00. The units 9 forces a visible zero when the entire amount is zero.

## 8. Investigate a missing COPY

The physical assembly succeeded but the compiler reports B04SET missing. Name two independent checks before rerunning.

**Self-check**

Verify the symbolic assembly and its DSCTLIB member. Then check the expanded COBOL SYSLIB and the private library order. A physical map alone supplies no COBOL data definitions.

## 9. Plan the first display

A teammate proposes a DATAONLY first send to save bytes. Predict the risk on a clear terminal and choose an initial send.

**Self-check**

A clear terminal lacks the matching field attributes and constants. Use a full SEND MAP with ERASE, the approved output group and FREEKB. Inspect both the fixed title and the supplied bank values.

## 10. Trace the generated names

Identify the result ID item, the editable request bytes and the length used for validation later.

**Self-check**

BIDO is the returned key, KEYINI contains terminal data after a successful receive and KEYINL carries its received length. BQ04 populates BIDO from Grace's seed entry.

## 11. Spot a library mismatch

The program binds successfully but the old title persists in one region. Choose a starting point and sequence of checks.

**Self-check**

Trace the accepted physical map member into the region's actual load path. Compare the target region, promotion ticket and active map resource with the build listing. Ask the owner to refresh only the approved, identified release.

## 12. Widen the account name

Review a change from 20 to 24 screen positions. Name the artifacts and tests to include.

**Self-check**

Regenerate the physical and symbolic forms together. Review offsets and the source move from the still-20-byte fixture. Recompile affected consumers and test input and protected output on the target screen. Retain the matched old artifacts.

## 13. Resolve a duplicate definition

The installer finds an existing group containing another learner's transaction. Decide how to proceed.

**Self-check**

Stop before installation. Obtain distinct region-approved identifiers and retarget source, definitions, job controls and smoke-test expectations together. Verify that your assigned group contains only the expected resources.

## 14. Prepare the handover

Write a compact acceptance record that would let another developer begin Module 05 from this release.

**Self-check**

Include both map outputs and their revision, compiler and binder evidence, active region and resource route, and a 3270 observation showing 10001, Grace Hopper and 1000.00. Add the five-position boundary test, Clear behavior and approved restore version.
