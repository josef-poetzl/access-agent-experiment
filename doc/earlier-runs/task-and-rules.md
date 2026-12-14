# Task and rules file of the dashboard runs

Task and rules file of two earlier runs in a private experiment, one with Sonnet 5.5 and one with Fable 5.2 (both at medium effort). Both runs got exactly the same files. Both also had a short note pointing to my private knowledge base; it is left out here, and the runs in this repository don't have it either.

The starting points for the runs in this repository are [`tasks/order-dashboard/spec.md`](../../tasks/order-dashboard/spec.md) (same task, without the fixed path) and [`project/AGENTS.md`](../../project/AGENTS.md) (same rules, without fixed paths, ACLib and AccUnit).

Not included: the skills of the MCP servers (aclib-import, accunit; both open source on GitHub) and the agent docs of the msaccess-vcs export.

## Task (prompt)

```text
Our inside sales team needs an order-processing dashboard in the front end
T:\Northwind\Northwind.accdb.

Rough layout:
+----------------------------------------------------------------------+
| Order Processing                                                     |
+----------------------------------------------------------------------+
| From [______] To [______]   Employee [________v]                     |
| Customer [________________v]   Order total from [_____] to [_____]   |
| Product codes [______________]   Product names [______________]      |
| Reference date [______]                                              |
| [x] Filter automatically             [Apply filter]  [Reset filter]  |
+----------------------------------------------------------------------+
| Open orders                                                          |
| +------------------------------------------------------------------+ |
| +------------------------------------------------------------------+ |
| Overdue shipments                                                    |
| +------------------------------------------------------------------+ |
| +------------------------------------------------------------------+ |
| Ready to ship                                                        |
| +------------------------------------------------------------------+ |
| +------------------------------------------------------------------+ |
+----------------------------------------------------------------------+

The three lists:
- Open orders: orders that have not been shipped yet.
- Overdue shipments: open orders placed more than 7 days (calendar days) before the
  reference date. The reference date is today unless the user enters another one.
- Ready to ship: invoiced orders that have not been shipped yet.
Each list shows at least order ID, order date, customer, employee, status and order total
(quantity x unit price x (1 - discount) over the order lines, without shipping fee and tax).
The lists use the extra space when the window is enlarged.

Filtering (the same filter applies to all three lists; only filled-in fields restrict):
- Order date from/to and order total from/to include both limits; either may be left empty.
- Employee: picked from a list.
- Customer: picked from a list, or typed as one or more names separated by ";"
  (for example Maier*;Max*).
- Product codes and product names: one or more entries separated by ";"
  (for example NWTSAU*;NWTSOU* or *Sauce;Choc*); an order matches if at least one of its
  lines has a matching product.
- In customer, product code and product name entries the users work with the wildcards
  they know from Access (for example Müller*, NWTS[AO]U*).
- With "Filter automatically" checked, the lists follow each completed entry (not every
  keystroke); otherwise only "Apply filter" filters. "Apply filter" with no filter values
  shows all orders.
- When the dashboard opens, the lists are empty and a hint tells the user what to do, so
  it opens quickly. "Reset filter" returns to this state, with today as reference date.

Other forms will open the dashboard and pass their filter values through a public method
of the dashboard form. Its declaration is fixed, other parts of the application rely on it:
  Public Sub SetFilterValues(Optional ByVal ApplyFilter As Boolean = True, _
      Optional ByVal DateFrom As Variant = Null, Optional ByVal DateTo As Variant = Null, _
      Optional ByVal EmployeeID As Variant = Null, Optional ByVal Customers As Variant = Null, _
      Optional ByVal ProductCodes As Variant = Null, _
      Optional ByVal ProductNames As Variant = Null, _
      Optional ByVal TotalFrom As Variant = Null, Optional ByVal TotalTo As Variant = Null, _
      Optional ByVal ReferenceDate As Variant = Null)
The values appear in the filter fields (Customers, ProductCodes and ProductNames as typed
text). ApplyFilter = True shows the filtered lists; False leaves the lists unchanged until
the user applies the filter. Null means no value; a Null ReferenceDate means today.
```

## AGENTS.md (rules file in the project folder)

```text
# Project notes

- Front end: `T:\Northwind\Northwind.accdb` (this folder, a trusted location; a git repository).
  Back end: `S:\Northwind\Northwind_BE.accdb`; all 20 tables are linked into the front end.
- Do not change the structure of the back end `S:\Northwind\Northwind_BE.accdb`.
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
- The Access Code Library (ACLib) is available through the MCP servers `aclib-import` and `accunit`.
```
