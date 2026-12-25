# Ticket: order-processing dashboard

- Type: feature request
- Reported by: head of inside sales

We process our orders from several lists and queries today and keep losing track. We would like
one screen in our Access application that shows us what needs attention: the orders that are
overdue for shipping, the ones that are ready to ship, and all open orders. We want to see at a
glance where our orders stand.

Rough idea (sketched on paper, the details are up to you):

```text
+----------------------------------------------------------------------+
| Order Processing                                                     |
+----------------------------------------------------------------------+
| Order date from [______] to [______]   Employee [________v]          |
| Customer [________________v]   Order value from [_____] to [_____]   |
| Product codes [______________]   Product names [______________]      |
| Reference date [______]                                              |
| [x] Filter automatically             [Apply filter]  [Reset filter]  |
+----------------------------------+-----------------------------------+
| Overdue shipments (list)         | Open orders (list)                |
|                                  |                                   |
+----------------------------------+                                   |
| Ready to ship (list)             |                                   |
|                                  |                                   |
+----------------------------------+-----------------------------------+
```

For each order we need at least the order number, order date, customer, employee (initials are
enough, for example NF), status and the order value. Each list should show the total value.
Overdue means more than a week old; usually we look at today, but sometimes we want to check
another day, for example to plan ahead.

We want to search by order date, employee, customer, order value and products. Some colleagues
know the product codes, others the names.

We want to open the order and the customer from the lists. Sometimes we need these three lists by
product instead: for each product, how many orders, how many units, and the value, with a total.
From there we want to open the product. We want to filter by a customer, employee or product
directly from the lists.

We often work on large screens, so the lists should use the space when we make the window bigger.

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
- Lists by product: the same filter rules as for the orders; with a product filter, only the
  matching products are listed.
- With "Filter automatically" checked, the lists follow each completed entry, not every
  keystroke; otherwise only "Apply filter" filters. "Apply filter" with no values shows all
  orders.
- The screen should open quickly: the lists are empty at first, with a hint what to do. "Reset
  filter" returns to this state, with today as reference date.
- Right click on a customer, employee or product in a list: use this value as filter.

Please build the dashboard into the application. Users open it from the ribbon. On rollout, the
.accdb is compiled into an .accde and goes to the users renamed to .accdr. The dashboard should
look like the existing forms of the application.
