# JCL Module 07: exercises and self-checks

Try each learning task before reading the self-check. These are lesson exercises; interview preparation is reserved for Module 18.

## 1. Read the SPACE positions

Interpret SPACE=(CYL,(5,2)), SPACE=(TRK,(2,1),RLSE) and SPACE=(TRK,(3,,6)). State the primary, secondary and directory request for each.

**Self-check**

The first requests five cylinders and two cylinders per secondary. The second requests two tracks and one track per secondary with partial release. The third requests three tracks and six PDS directory blocks, with secondary omitted.

## 2. Compare data, allocation and volume capacity

A scratch data set has 6 tracks assigned and currently uses 2. The volume reports 20 free tracks. Identify the unused allocated tracks and explain why this says little about an unrelated job's ability to find a large contiguous extent.

**Self-check**

Four tracks are allocated to the scratch data set beyond the two used. Twenty tracks are available on the volume subject to placement rules and fragmentation. Their contiguity, eligibility and the unrelated request determine whether allocation succeeds.

## 3. Trace growth in extents

For SPACE=(TRK,(8,4)), assume the primary and each secondary each get one extent. Calculate total tracks and extents after three secondaries. Explain why the extent count can differ on a fragmented volume.

**Self-check**

The data set has 20 tracks across four extents under the assumption. A request can be split over multiple free areas, increasing the number of extents for the same track total.

## 4. Scale two record requests

Assuming SMS is active, compute the record quantities and nominal bytes for SPACE=(128,(3,2)),AVGREC=K. Recode the same request using AVGREC=U.

**Self-check**

The quantities are 3,072 and 2,048 records. The nominal sizes are 393,216 and 262,144 bytes. SPACE=(128,(3072,2048)),AVGREC=U is the equivalent record request.

## 5. Separate blocking from sizing

In J07C01, calculate the nominal primary and secondary member-storage estimates and work out the number of FB80 records in a full DCB block.

**Self-check**

The estimates are 800 x 60 = 48,000 bytes and 800 x 20 = 16,000 bytes. A full 800-byte block contains ten 80-byte records. The one directory block is requested separately.

## 6. Compare library directory allocation

Explain how a PDS directory is accounted for under TRK and under average block allocation. A PDS has empty space for members but cannot add another directory entry. Assess a larger secondary as a remedy.

**Self-check**

TRK primary includes the directory. Average-block sizing adds directory space to the member-area request. The fixed directory must fit in the first extent. A larger secondary extends only the member area. A fresh PDS with a larger directory or a compatible PDSE is a candidate.

## 7. Interpret RLSE evidence

A successful READTRK shows three records. Explain what this confirms about MAKETRK output, and name two conditions that can prevent the requested partial release.

**Self-check**

The output is readable and contains the expected visible rows. Readback establishes no retained-track count. An abnormal termination and a TYPE=T close are two examples that bypass the RLSE request.

## 8. Place a scratch allocation

For the fragment UNIT=SYSDA,VOL=SER=TRN001, identify the two meanings and explain what an ordinary new SMS-managed DASD allocation does with the serial when Guaranteed Space is absent.

**Self-check**

SYSDA requests a site-defined device group and TRN001 specifies a volume. For ordinary new SMS-managed DASD, SMS ignores that serial without Guaranteed Space. Both shown values require site knowledge.

## 9. Work through ACS selection

Match a record and space template, a service objective and a retention policy to the corresponding class keywords. Name the mechanism that can replace the class you request.

**Self-check**

DATACLAS can supply the record and space template, STORCLAS expresses the service objective, and MGMTCLAS supplies lifecycle policy. Site ACS routines can select different classes.

## 10. Resolve a data class override

A sequential scratch class gives five primary tracks and two secondary tracks. An output DD says SPACE=(TRK,(1)). Compare the ordinary precedence case and a class with OVERRIDE SPACE=YES.

**Self-check**

Ordinary precedence can use one track and omit a secondary, replacing the class SPACE family. When the assigned class overrides space, its five-track primary and two-track secondary can apply.

## 11. Size a stream

Estimate blocks and tracks for 18,350 FB80 records with BLKSIZE=8,000 and a worksheet assumption of six blocks per track. Compute the logical data bytes before blocking and device overhead.

**Self-check**

18,350 x 80 = 1,468,000 logical bytes. At 100 records per block the estimate is 184 blocks, including a 50-record final block. At six blocks per track the worksheet needs 31 tracks before margin.

## 12. Choose the diagnostic branch

For a paper case, match IEC030I B37-04, IEC031I D37-04 and IEC032I E37-04 to the first facts you would check. Include the possibility that the last target is a PDS.

**Self-check**

For B37-04 read the end-of-volume case and check the eligible volume and extent evidence. For D37-04 check primary exhaustion and the effective absence of secondary. For E37-04 check whether more usable space or another volume was available, including whether a PDS reached its extent limit.

## 13. Recover the scratch workflow

A producer writes a few records and then fails. Explain why the IF gate matters, identify the evidence to retain, and choose where a later scratch rerun begins.

**Self-check**

The corresponding reader depends on the producer's RC of zero. Retain the actual job ID, step result, first applicable IEC message, reason, DD, DSN and volume when available. Correct the diagnosed issue and rerun from the producer in a fresh whole-job submission so the temporary work is recreated.

## 14. Verify the three jobs and draft a capacity note

For each job, predict the reader name, visible record count and effective allocation details to request from the host. Compare actual payload when a host is available. Draft a capacity note for one later banking stage using its input width and a measured or explicitly assumed count.

**Self-check**

READTRK and READAVG each expect three records, and READPLAN expects four. Retain actual messages where available and label paper predictions. A staging estimate documents width, count, record format, block size, estimated tracks or record units, growth margin and the verification gate.
