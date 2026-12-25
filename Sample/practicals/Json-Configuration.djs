// Practical: persist and restore a JSON configuration file.
Use /deal/core;
Use /deal/data/temporary;
Use /deal/data/file;

{
    Consider settings be {
        application: "DEAL.JS",
        version: 1,
        strict: true,
        compileOnSave: false
    };

    Consider configPath be temporary path "deal-settings.json";
    Consider configFile be new File(configPath);
    configFile write (settings);

    Consider restored be configFile record 0;

    Print {
        path: configFile.path,
        application: restored.application,
        version: restored.version,
        strict_mode: restored.strict,
        compile_on_save: restored.compileOnSave
    };
}