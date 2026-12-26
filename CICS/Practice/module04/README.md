# CICS Module 04 · BMS Screens and Map Builds

[Open the lesson](../../modules/module-04-bms-screens.html) for the line-by-line explanations.

## Prepare and run

Use the Module 02 libraries, the site's map and COBOL procedures, and a private 24x80 terminal in an authorized development region. Build both forms of the map before compiling its consumer.

[Banking data and host guide](../banking/README.md)

- Complete Module 03. Prepare the private SOURCE, COPYLIB, JCL and LOAD libraries and a site-approved 24×80 session.
- Request the site's DFHMAPS procedure and integrated COBOL procedure, actual CICS copy library, approved region and resource owner.
- Reserve a private B04SET and BNKD04 with free program and transaction names. Coordinate any renaming before compiling.
- Assemble B04SET and check the DSECT copy and physical runtime member together.
- Compile BNKQ04 with the approved symbolic output and BKSEED. Inspect both listings and binder output in SDSF.
- Promote the accepted pair, install the reviewed group and compare BQ04 with the delivered panel. Retain this revision for BQ05 and BQ06.

## Assemble the banking map twice

Convert the map definition into a runnable physical member and a COBOL copybook. Trace an editable key and a protected balance from the macro source into both outputs.

[Build the executable map set and COBOL copybook](../../labs/module04/C04L01_MAP.jcl) · [Bank inquiry map source](../../labs/module04/B04SET.bms) · [Expected result](expected-maps.txt)

Find the physical map and generated input and output names from the same revision. Record the actual assembly and binder results on the host.

- Use the private SOURCE, COPYLIB and LOAD libraries prepared in Module 02. Reserve B04SET for the map set and B04MAP for its only map.
- Transfer B04SET.bms as FB 80 member SOURCE(B04SET). Preserve the X in column 72 and the continuation operand in column 16. Turn off automatic numbering and case conversion.
- Read the site's expanded DFHMAPS first. Adapt JOB, MAPLIB, DSCTLIB and input DD to its actual procedure. Use an assigned private area for both outputs.
- Open the generated copybook and point to KEYINL, KEYINI and BALO. Check the map prefix and field sizes in your installation's generated layout.
- Verify every step including the physical link-edit. An older B04SET visible in a library can survive a failed build.
- Check the two artifacts separately and record the source revision. Keep them together for the following compiles.

## Compile a preview that displays the first account

Use the generated layout and the original bank seed to create BNKQ04. Compare a fixed-record value with its edited screen field before requesting installation.

[Host compile and binder job](../../labs/module04/C04L02_BUILD.jcl) · [Shared 34-byte banking fixture for Modules 04–06](../../labs/module04/BKSEED.cpy) · [Display-only COBOL screen driver](../../labs/module04/BNKQ04.cbl) · [Expected result](expected-preview-build.txt)

The listings identify both local copybooks and the newly bound program BNKQ04. The preview logic selects the first seed row.

- Use the two accepted products from Lab 1. Transfer BKSEED.cpy to COPYLIB(BKSEED) and BNKQ04.cbl to SOURCE(BNKQ04) as FB 80 members.
- Compare the seed's three account literals byte for byte with the original file. The blank padding is part of the name.
- Check the site cataloged procedure, SYSLIB order and the CICS release library. Submit the job after you review the two inputs.
- Record the resolved copy members and look for the map's B04MAPO layout in the compiler listing. Verify the site-required CICS, RENT and NODYNAM options.
- Check the target program-object library and the binder NAME. Use the job's actual step return codes and site acceptance policy.
- Capture the distinct map set and program revisions before authorized promotion.

## Install the map set and run BQ04

Install the map set, program and four-character transaction in the authorized training region. Compare the 3270 result with a known opening account and inspect the input boundary.

[Region-owner commands and 3270 smoke test](../../labs/module04/C04L03_INSTALL.txt) · [Expected result](expected-panel.txt)

BQ04 paints the protected details for 10001, unlocks the keyboard and ends the task. Brackets mark the input boundary in this reference view.

- Agree on unused names and the target development region. The region owner promotes B04SET and BNKQ04 to the correct runtime search path.
- The command sheet uses CSD-managed definitions in a fresh group. Use an approved resource package or owner-operated installation where required. NOTE records are instructions for the operator.
- Use a 24x80 display. Clear the screen between utility sessions. Re-entry after a failed or partial installation requires checking existing definitions.
- Use the actual 3270 to check protected fields and cursor location. The reference omits attribute bytes, invisible padding and host panel messages.
- Type at the cursor to inspect the input width. The displayed result remains the preview. Module 05 will process the key.
- For a wrong caption, check the loaded physical map set. For shifted dynamic values, compare the symbolic layout used by the program with that map revision. Retain the last accepted pair.

## Practice

[Fourteen exercises and self-checks](practice-exercises.md) · [Run evidence worksheet](run-evidence-template.md)

## Banking connection

These three opening records preserve the five-byte banking key, the 20-byte holder and the amount in cents. BQ04 previews the first record. BQ05 and BQ06 reuse the panel for repeated inquiry and diagnostics before Module 07 connects a private KSDS.

## Technical references

- Compare the bank layout with IBM's BMS example. [IBM · Basic mapping support example](https://www.ibm.com/docs/en/cics-ts/6.x?topic=reference-basic-mapping-support-example)
- Check complete output, erase behavior, keyboard release, field tags and exception conditions. [IBM · EXEC CICS SEND MAP](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-send-map)
- Place and continue the three kinds of BMS definition in assembler records. [IBM · Writing BMS macros](https://www.ibm.com/docs/en/cics-ts/6.x?topic=map-writing-bms-macros)
- Locate the attribute byte, decide which fields are editable and specify the width. [IBM · Defining map fields with DFHMDF](https://www.ibm.com/docs/en/cics-ts/6.x?topic=map-defining-fields)
- Follow physical assembly, symbolic generation and the supplied map procedure. [IBM · Assembling the map](https://www.ibm.com/docs/en/cics-ts/6.x?topic=map-assembling)
- Check the generation and runtime installation of the physical BMS object. [IBM · Installing physical map sets](https://www.ibm.com/docs/en/cics-ts/6.x?topic=sets-installing-physical-map)
- Check mapped input, field length and the MAPFAIL condition. [IBM · EXEC CICS RECEIVE MAP](https://www.ibm.com/docs/en/cics-ts/6.x?topic=summary-receive-map)
- Match the integrated CICS compiler procedure, source override and binder controls to the local job. [IBM · Sample JCL to install COBOL application programs](https://www.ibm.com/docs/en/cics-ts/6.x?topic=programs-sample-jcl-install-cobol-application)
- Connect the accepted executable, active CICS region and program definition. [IBM · Installing application programs](https://www.ibm.com/docs/en/cics-ts/6.x?topic=applications-installing-application-programs)
- Review the map set resource used by the region. [IBM · MAPSET resource definitions](https://www.ibm.com/docs/en/cics-ts/6.x?topic=attributes-mapset-resource-definitions)
- Compare owner-operated resource management, CSD groups and bundle-based deployment. [IBM · How you can define CICS resources](https://www.ibm.com/docs/en/cics-ts/6.x?topic=resources-how-you-can-define-cics)
- Check which definitions become active on a group install. [IBM · The CEDA INSTALL command](https://www.ibm.com/docs/en/cics-ts/6.x?topic=commands-install)
