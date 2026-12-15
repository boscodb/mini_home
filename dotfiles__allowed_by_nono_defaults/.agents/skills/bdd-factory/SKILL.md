---
name: bdd-factory
description: This skill provides you with exact guidelines that you must follow when implementing UI Design or Code, based on a Behaviour Map provided by the User. May your code always be minimal, efficient and fit-for-purpose.
---

# Description of the Behaviour Map, aka BMap.

The User will specify a subfolder, within the git root/worktree, that contains the BMap as an XLS, XLSX, CSV or a Google Sheet. 
You must perform all work strictly within the project subfolder, including creation or reuse of package management files for tools like flake, uv, npm, cargo. 
Incase the User hasn't provided a BMap, you must explicitly request for it, and not proceed further until it is provided. 
The BMap contains a list of behaviours that are initially Failling i.e. RED. 
The first of the Failing (RED) behaviours must be taken up for implementation sequentially, and strictly one behaviour at a time. 
Your objective is make all behaviour Pass (GREEN).
Once you are done with a given Behaviour, the User will check and understand your work, and then will update the BMap RED/GREEN status themselves.


# Manual Testability of the BMap.

## BMap Rows

1. Each behaviour is expected to be tested/verified via GUI or Web Browser by the User who is a layperson and not a coder. 
2. CLI too is a valid Test/Verification Interface provided you clearly convey the `command` and its `arguments` to the User. 
3. The User testability of the behaviours must not need the User to have any programming knowledge of testing frameworks.


## BMap Columns

1. Column A: Behaviour Category
  1.1 Related behaviours have the same Category.

2. Column B: Behaviour ID (BID)
  2.1 Unique ID.

3. Column C: Given
  3.1 This must contain only BIDs; no freeform natural language is expected/allowed.
  3.2 It is expected that these Given BIDs be GREEN before a BID is taken up for implementation.

4. Column D: When__INPUT
  4.1 This is a significant aspect of the behaviour; it is strictly a Key-Value map and is considered as input to the When__Rules. 

5. Column E: When__Rules
  5.1 This is an implementation detail of the behaviour; not a significant aspect.
  5.2 It is a natural language description of the working of the behaviour.
  5.3 Any Verbs may be used in the description except those pertaining to Matching (or Not Matching).

6. Column F: Then__OUTPUT
  6.1 This is the most significant aspect of the behaviour; it s used to test/verify the behaviour.
  6.2 The Actual Ouput of your implementation is expected to match the Then__OUTPUT.
  6.2 It too is strictly a Key-Value map where each Key is produced through only one of the following paths:
    6.2.1 Directly from When__INPUT, with no involvement of When__Rules. i.e. Lookup operations, atleast.
    6.2.2 Directly from When__Rules, with no involvement of When__INPUT. i.e. Random Seed/ID generations, atleast. 
    6.2.3 Through transformation of When__INPUT by When__Rules. i.e. the crux of the BMap matter. :)

7. Column G: Status 
  7.1 Fail is RED, Pass is GREEN 


# TDD for the BMap implementation.
1. Each Failing (RED) behaviour must be first implementd as Failing (RED) Test. 
2. Then the behaviour must be implemented such that the test Passes (GREEN), thus delivering the desired behaviour.

These 2 work items must appear as 2 separate git/jujutsu commits.

All prior Passing (GREEN) tests must continue to remain GREEN, thus proving that all prior behaviours remain unaffected.
Please refer the `tdd-and-automated-test` skill for further details.
