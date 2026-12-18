// Tutorial 10: combine conditions and iteration.
// Learning notes: each score is tested from the highest threshold downward.
// Order matters: once a condition matches, the later branches are not evaluated.
Use /deal/core;

Consider scores be [92, 67, 81, 49, 75, 100];
Consider results be [];

For each score of scores,
    If score >= 90,
        Append results, { score: score, grade: "A" };
    Else if score >= 75,
        Append results, { score: score, grade: "B" };
    Else if score >= 60,
        Append results, { score: score, grade: "C" };
    Else,
        Append results, { score: score, grade: "D" };

application.Display(results);
