Use /deal/data;
Use /deal/data/file;

{
    Consider path is temporary path "deal-file-module-interop-smoke.txt";
    Consider textPath is temporary path "deal-resource-string-interop-smoke.txt";

    Consider myFile is new File(path);
    if (!(myFile instanceof File)) throw new Error("File construction did not create a File instance.");

    myFile lines = ["first", "second"];
    if (myFile count !== 2) throw new Error("myFile.lines did not pass a JavaScript array to SetFileLines.");

    Consider binaryFile is new File(path + ".bin");
    binaryFile contents = [65, 66, 67];
    if (binaryFile text length !== 3) throw new Error "myFile.contents did not pass a JavaScript array to SetFileContents.";

    application Engine Resource SetFileText (textPath, "DEAL");
    if (application Engine Resource GetFileText (textPath) !== "DEAL")
        throw new Error "The resource API did not preserve a direct string argument.";
    else print "The file module works correctly!";

    application.Engine.Resource.Delete(path);
    application.Engine.Resource.Delete(path + ".bin");
    application.Engine.Resource.Delete(textPath);
}