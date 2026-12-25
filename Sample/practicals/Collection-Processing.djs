// Practical: filter, transform, aggregate, and select structured records.
// HOW TO USE:
// Reuse /sample/practicals/Collection-Processing;

Use /deal/core;
Use /deal/query/select;
{
    Consider orders be [
        { id: 1, customer: "Ada", amount: 12.5, paid: true },
        { id: 2, customer: "Grace", amount: 8, paid: false },
        { id: 3, customer: "Ada", amount: 5.5, paid: true },
        { id: 4, customer: "Ada", amount: 3, paid: false },
        { id: 5, customer: "Edsger", amount: 20, paid: true }
    ];

    Consider paidOrders be orders where paid;
    Consider customers be select customer from paidOrders;
    Consider uniqueCustomers be paidOrders distinct by customer;
    Consider adaOrders be paidOrders where customer === "Ada";
    Consider total be paidOrders.reduce((sum, o) => sum + o.amount, 0);

    Print {
        paid_count: paidOrders.length,
        customers: customers,
        unique_customers: uniqueCustomers,
        ada_order_count: adaOrders.length,
        paid_total: Number(total.toFixed(2))
    };
}
