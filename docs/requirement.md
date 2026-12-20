Your take-home: Works without signal
------------------------------------

About 60 min

Many of the apps we build are used in the field, where the network comes and goes. This is a small version of that.

A field agent visits small shops all day and logs each visit on their phone. Half the time there's no signal.

Build the app they use: log a visit, see today's visits, and trust that nothing is lost when the network drops.

### The core all we need

*   Two screens: today's visits, and a form to log one (shop name, outcome, a note)
*   Visits are saved on the phone and are still there after the app restarts
*   Each visit shows whether it has synced. Sync to a fake endpoint or a local stub, and retry when it fails

### Stretches optional

*   A photo of the shop front with each visit
*   A test for the sync and retry logic
*   A short screen recording of the app, linked from the README

### Good to know

*   Flutter, React Native, Kotlin or Swift: your choice
*   An emulator or simulator is fine; no store account needed
*   Say in the README how to run it, and what you'd do next
*   The core is all we need. The stretches are optional, and skipping them does not count against you.
*   Use Codex to build it. If you're unsure where to start, ask it to read the brief and propose a plan, then push back on the plan.
*   Aim for about an hour. If you get stuck or run out of time, submit what you have and tell us where you stopped.
*   Put it in a public Git repository, with no secrets or employer code in it.

### A good submission

*   It runs with one command
*   It has a test or two
*   We can follow what you did
*   You tell us one thing you'd change

### What we read for

*   Does it run?
*   Can we follow it?
*   Did you check your own work?
*   Can you tell us what you'd do differently?

Someone on the team reads every submission.