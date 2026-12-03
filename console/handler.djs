Use deal/core;
Use console;

command Handler = {};

command Handler.files(
    paths,
    title = "Files List: ",
    allowExecute = true,
    allowCompile = true,
    allowPrint = true,
    unit = "File",
    alwaysPrint = false,
    allowClear = true,
    allowRepeat = true
){
    paths = paths.map(item=>(typeof item == "string"? application.Engine.Resource.Entity(item) : item));//.sort((left, right) => left.Path.localeCompare(right.Path, undefined, { numeric: true, sensitivity: "base" }));

    print title;
    # printList:
    begin:
        print "";
        paths.forEach((item, index) => {
            print ((index + 1) + "\t" + item.FullName.replace(/^\d+-/i, ""));
        });
    end;
    
    let selectedNumber = null;
    Will begin:
        do{
            print "";
            selectedNumber = Number(prompt `Input the ${unit} Number: `);
            print "";
            if (Number.isInteger(selectedNumber) && selectedNumber >= 1 && selectedNumber <= paths.length) {
                const selectedPath = paths[selectedNumber - 1].Path + (!paths[selectedNumber - 1].IsFile? application.Engine.Resource.DefaultFullName : "");
                if(allowClear) application.Clear();
                if(alwaysPrint) {
                    print "";
                    print "------------------------------------------------------";
                    print selectedPath;
                    print "------------------------------------------------------";
                    print "";
                    print application.Engine.Resource.GetFileText(selectedPath);
                    print "";
                }
                if (allowExecute && ((!allowCompile && !allowPrint) || confirm(`Do you want to execute "${paths[selectedNumber - 1].FullName}"`, true)))
                    print application.Engine.Execute(selectedPath);
                else if (allowCompile && ((!allowExecute && !allowPrint) || confirm(`Do you want to compile "${paths[selectedNumber - 1].FullName}"`, true)))
                    print application.Engine.Compile(selectedPath)?.Content;
                else if(allowPrint) {
                    print "";
                    print application.Engine.Resource.GetFileText(selectedPath);
                    print "";
                }
            }
            else break;
            if(allowClear && allowRepeat) printList;
        } while(allowRepeat);
    End;
}

command Handler.folder(path, title = "Files List: ", allowExecute = true, allowCompile = true, allowPrint = true, unit = "File", alwaysPrint = false, allowClear = true, allowReset = false){
    return Handler.files(Array.from(application.Engine.Resource.GetFolderContents(path, false))
        .filter(item => item.IsFile &&
            /\.(djs|js|deal)$/i.test(item.Path) &&
            !/(^|[\\/])\.?\.djs$/i.test(item.Path))
        , title, allowExecute, allowCompile, allowPrint, unit, alwaysPrint, allowClear, allowReset);
}