# Project notes

- Front end: `Northwind.accdb` in this folder (a trusted location; a git repository).
  Back end: `{{BACKEND_PATH}}`; all 20 tables are linked into the front end.
- Do not change the structure of the back end.
- Microsoft Access (Microsoft 365, 64-bit, version 16.0, current release) on Windows with Austrian
  German regional settings (decimal comma, dates as DD.MM.YYYY). The finished application runs at
  the customer's site with the same current Access version as Runtime and may use all features of
  this version; there an unhandled VBA error ends the application, so none may occur.
- The form `_Design` is the layout template; new forms follow its style.
- The module `modTableDataMacros` is required by the data macros of the back end; keep it.
- VBA: `Option Explicit` in every module; compile after every change.
- Only one Access instance may have the front end open at a time.
- Write automated tests for your logic and run them.
- If a decision is needed that the task does not settle, ask; otherwise decide yourself and note
  the decision.
- Code, identifiers and comments in English.
