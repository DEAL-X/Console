use /deal/core;

// To convert then write an obj
command print(obj = null) => application.Display(obj);

// To write a message
command write(message = null) => console.Write(message??"");
// To write a message line
command writeLine(message = null) => console.WriteLine(message??"");

// To clear screen
command clear() => console.Clear();

// To read a character
command read() => console.ReadKey();
// To read a line
command readLine() => console.ReadLine();