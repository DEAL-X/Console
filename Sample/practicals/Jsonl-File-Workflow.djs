// Practical: write structured records to JSON Lines and read them back.
// HOW TO USE:
// Reuse /sample/practicals/Jsonl-File-Workflow;

Use /deal/core;
Use /deal/data;
Use /deal/data/file;
Use /deal/query;
Use /deal/query/select;
Use /console;

{
    Consider records be [
        { id: 1, name: "Ada", active: true },
        { id: 2, name: "Grace", active: false },
        { id: 3, name: "Edsger", active: true }
    ];

    Consider file be new File(Temporary.path("deal-jsonl-workflow.jsonl"));
    file records = records;

    Consider restored be array from(file records);
    Consider activeRecords be restored filter(record => record.active);

    Print {
        written: records length,
        restored: restored length,
        active: select name from activeRecords
    };
}