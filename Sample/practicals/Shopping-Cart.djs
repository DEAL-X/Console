// HOW TO USE:
// Reuse /sample/practicals/Shopping-Cart;

Use /deal/core;
Use /deal/data;
Use /deal/data/file;
Use /deal/query/select;
Use /console/displays;

{
	Consider myCart variable be new File(temporary path "file-1-sample.txt");
	myCart append {Name:"Snakes", Count:2, Price:2, Brand:"Guau"};
	myCart append {Name:"Chocolate", Count:5, Price:2.5, Type:"V", Unit:"Kilo", Desc:"90% coca"};
	myCart append {Name:"Beverage", Count:3, Price:1.2, Brand:"CocaCola", Desc:"1.5L"};
	myCart append {Name:"Milk", Count:6, Price:0.2, Type:"V", Unit:"Liter"};
	myCart append {Name:"Beverage", Count:1, Price:1.2, Brand:"PepsiCola", Desc:"1.5L"};
	myCart append {Name:"Chocolate", Count:0.75, Price:2, Type:"V", Unit:"Kilo", Desc:"80% coca"};

	print "The myCart variable is a file contains:";
	print myCart read by;
	Variable query be null;
	do {
		query be (prompt "Search a word in cart to compute the price (leave empty to jump): ")?.toLowerCase();
		Let results be select Name, Price, Count, Unit, Brand, Desc from (query? 
			myCart search (item => 
				item?.Name?.toLowerCase()?.includes(query)
				or item?.Desc?.toLowerCase()?.includes(query)
				or item?.Brand?.toLowerCase()?.includes(query)
			) : myCart fields
		);
		print "#\t | NAME\t | COUNT\t | PRICE\t | TOTAL\t | DESCRIPTION";
		print "------------------------------------------------------------------------------------------------------";
        Consider rows be Array.from(results).map((item, index) => `${index+1}\t | ${item.Name}\t | ${item.Count} ${item.Unit??""}\t | ${Math.decimals(item.Price, 2)} $\t | ${Math.decimals(item.Count * item.Price, 2)} $\t | ${item.Desc??item.Brand}`);
        print rows.join("\n");
		print "------------------------------------------------------------------------------------------------------";
		if(query) print `The total price of finded items is: ` + math decimals(math sum(results map (item=>item.Count * item.Price)), 2) + " $";
		else print `The total price of whole ${results.length} items is: ` + math decimals(math sum(results map (item=>item.Count * item.Price)), 2) + " $";
	} while (query);
}