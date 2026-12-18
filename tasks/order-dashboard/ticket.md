# Ticket: order-processing dashboard

- Type: feature request
- Reported by: head of inside sales

We process our orders from several lists and queries today and keep losing track. We would like
one screen in our Access application that shows us what needs attention.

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

What we need to see:
- Open orders: everything that hasn't been shipped yet.
- Overdue shipments: open orders that are more than a week old. Usually we look at today, but
  sometimes we want to check another day, for example to plan ahead.
- Ready to ship: orders that are invoiced but not shipped yet.

For each order we need at least the order number, order date, customer, employee, status and the
order value. By order value we mean the value of the goods, without shipping and tax.
We often work on large screens, so the lists should use the space when we make the window bigger.

How we want to search:
- By order date and order value, each from/to, and often only one side of it.
- By employee and by customer, picked from a list. For customers we also want to type several
  names or the beginning of names, like we do in Access with Maier* or Max*.
- By products: some colleagues know the product codes (NWTSAU*), others the names (*Sauce,
  Choc*). An order should show up if any of its products matches.
- Usually all filters at once, and an empty field shouldn't restrict anything.
- Most of us want the lists to update by themselves when we have finished a field, but not while
  we are still typing. Some prefer to press a button, so it should be possible to switch that off.
- A button to clear everything and start again.

The screen should open quickly. We don't need to see all orders right away when it opens, just a
hint what to do.

The screen will become part of our application. Our own developer adds it to the application and
decides how it is opened; please deliver it so that they can do that.

Later we want to open this screen from other screens, for example from a customer, with the
filter already set.

## Comment from the developer

New forms follow the layout of the form `_Design`.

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
