<!-- summary: Option Explicit everywhere; compile when a change is complete; code in English; rules of thumb for clean code.
     applies: writing or changing VBA code -->
# VBA

- `Option Explicit` in every module.
- Compile when a change is complete, before running tests and before you finish; the project
  must compile without errors.
- Code, identifiers and comments in English.
- One responsibility per procedure and per module or class.
- Choose the simplest solution that works; build only what is needed.
- Don't repeat code; extract what is shared.
- Keep general-purpose helpers in their own modules, apart from project code.
- Use clear names and named constants; comments explain why.
- Don't hide errors: handle them or pass them on.
