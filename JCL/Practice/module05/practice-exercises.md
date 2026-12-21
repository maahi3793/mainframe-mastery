# JCL Module 05: exercises and self-checks

Try each learning task before reading the self-check. These are lesson exercises; interview preparation is reserved for Module 18.

## 1. Classify the resources

Classify one account stream, a JCL library, and one selected JCL member. State which examples use PS and which use PO.

**Self-check**

The account stream is sequential PS; the library is partitioned PO; the selected member is a sequentially readable item within the PO library, not a separately cataloged library.

## 2. Separate name roles

In //SYSUT1 DD DSN=LEARN1.BANK.INPUT,DISP=SHR, identify the DD name and DSN. Explain which can change to select another input without changing IEBGENER.

**Self-check**

SYSUT1 is the required utility input DD name. LEARN1.BANK.INPUT identifies the actual data set. Redirect the DSN while retaining the utility connection name and a compatible input contract.

## 3. Check qualifier syntax

Diagnose LEARN1..BANK, LEARN1.2026.BANK, LEARN1.TRANSACTIONS, and LEARN1.BANK.IN. Also state the complete-name limit.

**Self-check**

The first has an empty qualifier, the second starts a qualifier with a digit, and TRANSACTIONS exceeds eight characters. LEARN1.BANK.IN has valid ordinary syntax. The full data set name including periods is at most 44 characters; site authorization is separate.

## 4. Check member syntax

Compare TRAIN.JCL(BANKFMT) with TRAIN.JCL(BANK-FMT). Count the data set qualifiers and explain the member selector.

**Self-check**

TRAIN.JCL has two qualifiers. BANKFMT is a normal seven-character member name. BANK-FMT contains a hyphen and is not an ordinary valid member name. Parentheses select a member and do not introduce a third qualifier.

## 5. Reject a wildcard assumption

A learner replaces a DD DSN with LEARN1.BANK.* after using a catalog search. Explain why that is not a JCL loop and name a safer next step.

**Self-check**

The catalog or ISPF search language is interface-specific. An ordinary DD DSN does not expand arbitrary patterns. Discover the intended exact name, verify its identity and attributes, then supply that name.

## 6. Trace the FB80 lab

Read J05P01 without running it. Identify the producer, consumer, temporary DSN, data count and the point where record attributes are established.

**Self-check**

MAKEFB produces &&M05FB; SHOWFB consumes it. SYSUT1 supplies three payload records, excluding /*. MAKEFB SYSUT2 declares PS/FB/80 with BLKSIZE=0. SHOWFB inherits those recorded attributes.

## 7. Count hidden padding

A blank-padding text producer writes HELLO into an FB80 record. Calculate its padding and explain why a five-character screen row does not prove a five-byte record.

**Self-check**

It has 75 trailing blank bytes and 80 bytes overall. The screen can hide trailing blanks. FB fixes full record length; the specific blank fill comes from the producer policy.

## 8. Calculate VB capacity

For the nonspanned VB84 contract, calculate maximum payload and minimum block capacity. Then calculate the bytes in a block containing 10-byte and 20-byte payloads.

**Self-check**

Maximum payload is 84-4=80 bytes. A block must fit at least 84+4=88 bytes. The two-record block uses 4+(4+10)+(4+20)=42 bytes, counting one BDW and two RDWs.

## 9. Explain the empty VB experiment

Explain why J05P02 uses IEBGENER rather than a bare IEFBR14 allocation and why it supplies DCB attributes on dummy SYSUT1. State exactly what it does not demonstrate.

**Self-check**

IEBGENER opens and initializes the output stream with zero input records. Dummy input needs explicit format and length to avoid inappropriate defaults. The job demonstrates an empty readable VB contract, not nonempty VB construction or FB-to-VB conversion.

## 10. Distinguish the two block meanings

Compare the directory quantity in SPACE=(TRK,(1,1,1)) with BLKSIZE=0 in J05C01. Explain why neither is a count of BANKFMT records.

**Self-check**

The third SPACE quantity denotes directory records for partitioned allocation; a PDSE directory grows dynamically. BLKSIZE concerns data blocking, and zero requests system determination where supported. BANKFMT receives five payload records.

## 11. Trace controls and member data

Mark which J05C01 records enter BANKFMT and which are utility controls. Explain why GENERATE MAXNAME=1 and MEMBER NAME=BANKFMT do not appear in the member output.

**Self-check**

The five records in SYSUT1 are member payload. The two SYSIN records control IEBGENER; the MEMBER selects one output name, and the final member receives the remaining input. Controls and delimiters are not member data.

## 12. Preserve an existing contract

A colleague proposes adding DCB=(RECFM=FB,LRECL=80) to every existing input DD and replacing VB attributes to make a copy look readable. Describe the review required first.

**Self-check**

Inspect existing recorded attributes, producer contract and consumer/FD expectations. Inherit compatible attributes rather than guessing. Attribute overrides are not a general data conversion and can damage a nonempty output or affect every member in a library.

## 13. Design a transfer check

Describe separate checks for an ASCII display-text fixture and a packed-decimal binary fixture moved to z/OS. Include record boundaries, encoding and an observation that a screen cannot prove.

**Self-check**

Display text needs the approved code-page translation and record construction, with lengths/padding verified. Binary and packed data need the contract-defined byte-preserving route and byte-level checks. A readable text view does not establish packed signs, RDWs or binary integer correctness.

## 14. Write the banking handoff

Write a short target-adapter note preserving the 34-character account and 28-character transaction layouts. Include the future DD names, unresolved adaptations, and the boundary of J05C01.

**Self-check**

Mention intended ACCTIN/TXNIN, matching FDs and assignments, encoding, exact-length validation and transport. The current program is laptop line-sequential; FB34/FB28 require a deliberate target build. BANKFMT is FB80 documentation, and this lab invokes or posts no banking program.
