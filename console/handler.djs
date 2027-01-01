Use /deal/core;
Use /deal/data/log;
use ./dialogs;
use ./displays;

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
    allowRepeat = true,
    allowAll = false,
    allowLog = false,
    allowReport = true
){
    async function run() {
    // Keep folder menus and "run all" sequences deterministic, including numbered tutorials.
    paths = paths.map(item => (typeof item == "string" ? application.Engine.Resource.Entity(item) : item))
        .sort((left, right) => left.Path.localeCompare(right.Path, undefined, { numeric: true, sensitivity: "base" }));

    print title;
    # printList:
    begin:
        print "";
        if(allowAll) print ((0) + "\t[ALL ITEMS]");
        paths.forEach((item, index) => {
            print ((index + 1) + "\t" + item.FullName.replace(/^\d+-/i, ""));
        });
    end;

    async function exec(selectedPath, autoConfirm = 0) {
        if (!selectedPath.IsFile) {
            const directoryPath = selectedPath.Path.replace(/[\\/]+$/, "");
            const entryPath = application.Engine.Resource.Normalize(directoryPath + "/.djs");
            p = application.Engine.Resource.Exists(entryPath)
                ? entryPath
                : application.Engine.GetAllowanceFile(directoryPath);
        } else p = selectedPath.Path;
        if(allowClear) application.Clear();
        if(alwaysPrint) {
            print "";
            print "------------------------------------------------------";
            print p;
            print "------------------------------------------------------";
            print "";
            print application.Engine.Resource.GetFileText(p);
            print "";
        }
        try {
            if (allowExecute && (autoConfirm == 1 || (!allowCompile && !allowPrint) || confirm(`Do you want to execute "${(autoConfirm < 0? "./[ALL FILES]" : selectedPath.FullName)}"`, true))) {
                autoConfirm = 1;
                const result = await application.Engine.Execute(p);
                print result;
            }
            else if (allowCompile && (autoConfirm == 2 || (!allowExecute && !allowPrint) || confirm(`Do you want to compile "${(autoConfirm < 0? "./[ALL FILES]" : selectedPath.FullName)}"`, true))) {
                autoConfirm = 2;
                print application.Engine.Compile(p)?.Content;
            }
            else if(allowPrint) {
                print "";
                print application.Engine.Resource.GetFileText(p);
                print "";
            }
        } catch (err) {
            log error(`Failed to process "${selectedPath.FullName}": ${err?.message || err}`);
        }
        return autoConfirm;
    }

    let selectedNumber = null;
    do{
        print "";
        sel = prompt `Input the ${unit} Number: `;
        selectedNumber = Number(sel);
        print "";
        if (Number.isInteger(selectedNumber))
            if(selectedNumber >= 1 && selectedNumber <= paths.length) {
                if(allowLog) log.subject(`${paths[selectedNumber - 1].Name} ${unit} started!`);
                if(allowReport) await exec(paths[selectedNumber - 1]);
                else try { await exec(paths[selectedNumber - 1]); } catch {}
                if(allowLog) log.subject(`${paths[selectedNumber - 1].Name} ${unit} finished!`);
            } else if(allowAll && sel === "0" && selectedNumber == 0) {
                let autoConfirm = -1;
                for(const selectedPath of paths){
                    if(allowReport) {
                        log.subject(`${selectedPath.Name} ${unit} started!`);
                        autoConfirm = await exec(selectedPath, autoConfirm);
                        log.subject(`${selectedPath.Name} ${unit} finished!`);
                    } else try { autoConfirm = await exec(selectedPath, autoConfirm); } catch {}
                }
            }
            else break;
        else break;
        if(allowClear && allowRepeat) printList;
    } while(allowRepeat);
    }
    return run();
}

command Handler.folder(path, title = "Files List: ", allowExecute = true, allowCompile = true, allowPrint = true, unit = "File", alwaysPrint = false, allowClear = true, allowRepeat = false, allowAll = true, allowJavaScript = true){
    return Handler.files(Array.from(application.Engine.Resource.GetFolderContents(path, false))
        .filter(item => item.IsFile &&
            /\.(djs|deal|js)$/i.test(item.Path) &&
            (allowJavaScript || !item.Path.toLowerCase().endsWith(".js")) &&
            !isEmpty(item.Name) &&
            !item.Name.match(/^[\+\-]/)
        ), title, allowExecute, allowCompile, allowPrint, unit, alwaysPrint, allowClear, allowRepeat, allowAll);
}