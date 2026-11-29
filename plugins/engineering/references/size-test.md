# Size test

An issue fits one session when all four are true:

1. It delivers one behaviour that you can demo or test alone.
2. One verify command proves it, and that command fails before the work.
3. After a short read of the code, the agent can name every file it changes.
4. It has no open design question for the user.

The test needs scenarios and settled questions, so it runs only after the questions are answered.

- **Pass:** all four are true.
- **Fail:** one or more is false.
- **Verdict:** give each criterion pass or fail, with one line of reason.
- **Partial verify:** if the command proves only part of a scenario, for example not its failure case, criterion 2 can still pass. Its verdict then names the part that the command leaves out, so the user can accept the gap or change the command.
- **No verify command:** when every scenario is wording that a test could only match as text, no-test reason 1 of `scenario-tests.md`, criterion 2 passes with no command, and its verdict names that reason. One scenario that a command can prove still needs the command, which fails before the work.
