# Ticket: order-processing dashboard

- Type: feature request
- Reported by: head of inside sales

We process our orders from several lists and queries today and keep losing track. We would like
one screen in our Access application that shows us what needs attention: the open orders, the
ones that are overdue for shipping, and the ones that are ready to ship.

Rough idea (sketched on paper, the details are up to you):

```text
+----------------------------------------------------------------------+
| Order Processing                                                     |
+----------------------------------------------------------------------+
| Order date from [______] to [______]   Employee [________v]          |
| Customer [________________v]   Order total from [_____] to [_____]   |
| Product codes [______________]   Product names [______________]      |
| Reference date [______]                                              |
| [x] Filter automatically             [Apply filter]  [Reset filter]  |
+----------------------------------------------------------------------+
| Open orders                                                          |
| Overdue shipments                                                    |
| Ready to ship                                                        |
+----------------------------------------------------------------------+
```

For each order we need at least the order number, order date, customer, employee, status and the
order value. Overdue means more than a week old; usually we look at today, but sometimes we want
to check another day, for example to plan ahead.

We want to search by order date, employee, customer, order value and products. Some colleagues
know the product codes, others the names.

We often work on large screens, so the lists should use the space when we make the window bigger.

Later we want to open this screen from other screens, for example from a customer, with the
filter already set.

## Notes from the developer

Clarified with inside sales:

- Open orders: all orders not shipped yet.
- Order value: value of the goods, quantity × unit price × (1 − discount) over the order lines,
  without shipping and tax.
- Overdue: not shipped and ordered more than 7 calendar days before the reference date. The
  reference date is today unless the user enters another one.
- Ready to ship: invoiced, not shipped yet.
- All filters apply together to all three lists; an empty field doesn't restrict. From/to
  fields include both limits, and either side may be left empty.
- Customer: picked from the list, or typed as one or more names separated by ";" (Maier*;Max*).
  Product codes and product names the same way (NWTSAU*;NWTSOU*, *Sauce;Choc*). Users work with
  the wildcards they know from Access. An order matches if at least one of its lines has a
  matching product; with codes and names both filled in, the code and the name of that same
  product must match.
- With "Filter automatically" checked, the lists follow each completed entry, not every
  keystroke; otherwise only "Apply filter" filters. "Apply filter" with no values shows all
  orders.
- The screen should open quickly: the lists are empty at first, with a hint what to do. "Reset
  filter" returns to this state, with today as reference date.

I add the form to the application myself and decide how it is opened; it only has to be ready
for that. The application is delivered as an .accdr and runs in Access Runtime at the
customer's site; there an unhandled VBA error ends the application. New forms follow the
layout of the form `_Design`.

Other forms will open the dashboard and pass their filter values through a public method of the
dashboard form. Please provide it with exactly this declaration; other parts of the application
will rely on it:

```vba
Public Sub SetFilterValues(Optional ByVal ApplyFilter As Boolean = True, _
    Optional ByVal DateFrom As Variant = Null, Optional ByVal DateTo As Variant = Null, _
    Optional ByVal EmployeeID As Variant = Null, Optional ByVal Customers As Variant = Null, _
    Optional ByVal ProductCodes As Variant = Null, _
    Optional ByVal ProductNames As Variant = Null, _
    Optional ByVal TotalFrom As Variant = Null, Optional ByVal TotalTo As Variant = Null, _
    Optional ByVal ReferenceDate As Variant = Null)
```

The values appear in the filter fields (Customers, ProductCodes and ProductNames as typed text).
ApplyFilter = True shows the filtered lists; False leaves the lists unchanged until the user
applies the filter. Null means no value; a Null ReferenceDate means today.
