// Tutorial 08: work with strings, templates, and regular expressions.
// Learning notes: template interpolation builds a string; match() and regular expressions inspect it.
// Change the name and observe the message, uppercase value, and word count together.
Use /deal/core;

Consider firstName be "Ada";
Consider lastName be "Lovelace";
Consider fullName be firstName + " " + lastName;
Consider message be \`Welcome, \${fullName}. DEAL.JS turns intent into executable code.\`;
Consider words be message.match(/[A-Za-z.]+/g) || [];

application.Display({
    message: message,
    uppercase: fullName.toUpperCase(),
    contains_deal: /DEAL\.JS/.test(message),
    word_count: words.length
});
