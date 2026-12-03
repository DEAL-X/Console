using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using MiMFa.Engine.Put;

namespace MiMFa.Engine.DEAL.Console
{
    public static class SampleRegressionTests
    {
        private static readonly HashSet<string> ExecutableSamples = new HashSet<string>(StringComparer.OrdinalIgnoreCase)
        {
            "practicals/Compare.djs",
            "practicals/File.djs",
            "practicals/Folder.djs",
            "practicals/Research-Catalog-Processing.djs",
            "practicals/Collection-Processing.djs",
            "practicals/Jsonl-File-Workflow.djs",
            "practicals/Inventory-Report.djs",
            "practicals/Text-Analysis.djs",
            "practicals/Validation-Pipeline.djs",
            "practicals/Task-Board.djs",
            "practicals/Nested-Data-Transformation.djs",
            "practicals/Json-Configuration.djs",
            "tutorials/1/01-Getting-Started.djs",
            "tutorials/3/03-Commands.djs",
            "tutorials/4/04-Functions-and-Commands.djs",
            "tutorials/5/05-Selection-and-Collections.djs",
            "tutorials/7/07-File-and-Resources.djs",
            "tutorials/8/08-Strings-and-Templates.djs",
            "tutorials/9/09-Objects-and-Properties.djs",
            "tutorials/10/10-Conditions-and-Loops.djs",
            "tutorials/11/11-Error-Handling.djs",
            "tutorials/12/12-Functions-and-Callbacks.djs",
            "tutorials/14/14-Array-Operations.djs"
        };

        public static int RunResourceInterop()
        {
            var failures = new List<string>();
            TextWriter originalOutput = System.Console.Out;
            System.Console.SetOut(TextWriter.Null);
            Program.DisplayMode = 0;
            try
            {
                RunResourceInteropSmokeTest(
                    Path.Combine(Directory.GetCurrentDirectory(), "Test", "runtimes", "Resource-Interop-Smoke-Test.js"),
                    failures
                );
                RunFileModuleInteropSmokeTest(
                    Path.Combine(Directory.GetCurrentDirectory(), "Test", "runtimes", "File-Module-Interop-Smoke-Test.djs"),
                    failures
                );
            }
            finally
            {
                System.Console.SetOut(originalOutput);
            }

            if (failures.Count == 0)
            {
                System.Console.WriteLine("Direct ClearScript resource interop passed.");
                return 0;
            }

            foreach (string failure in failures)
                System.Console.Error.WriteLine("FAIL " + failure);
            return 1;
        }

        public static int Run()
        {
            string originalCurrentDirectory = Environment.CurrentDirectory;
            string root = Directory.GetCurrentDirectory();
            string engineRoot = Path.GetFullPath(Path.Combine(root, "..", "MiMFa DEAL.JS - Engine"));
            string sampleRoot = Path.Combine(root, "Sample");
            var failures = new List<string>();
            var samples = Directory.Exists(sampleRoot)
                ? Directory.GetFiles(sampleRoot, "*.djs", SearchOption.AllDirectories).OrderBy(path => path, StringComparer.OrdinalIgnoreCase).ToArray()
                : Array.Empty<string>();

            if (samples.Length == 0)
            {
                System.Console.Error.WriteLine("No sample .djs files were found under: " + sampleRoot);
                return 1;
            }

            TextReader originalInput = System.Console.In;
            TextWriter originalOutput = System.Console.Out;
            System.Console.SetOut(TextWriter.Null);
            Program.DisplayMode = 0;

            try
            {
                foreach (string path in samples)
                {
                    string relative = Path.GetRelativePath(sampleRoot, path).Replace('\\', '/');
                    bool execute = ExecutableSamples.Contains(relative);
                    bool needsEmptyPrompt = relative.Equals("practicals/File.djs", StringComparison.OrdinalIgnoreCase);
                    System.Console.SetIn(new StringReader(needsEmptyPrompt ? Environment.NewLine : string.Empty));

                    bool initialized = false;
                    try
                    {
                        Program.Initial();
                        initialized = true;
                        if (Directory.Exists(engineRoot))
                        {
                            Program.Engine.Resource.CurrentDirectory = engineRoot;
                            Environment.CurrentDirectory = engineRoot;
                        }

                        var startupErrors = Program.Engine.Errors.Select(error => error.ToString()).ToArray();
                        if (startupErrors.Length > 0)
                        {
                            failures.Add(relative + " [startup]: " + string.Join(" | ", startupErrors));
                            continue;
                        }

                        var input = new Input(File.ReadAllText(path), Path.GetFullPath(path));
                        int errorsBeforeCompilation = Program.Engine.Errors.Count();
                        var output = Program.Engine.Compile(input);
                        var compileLogErrors = Program.Engine.Errors.Skip(errorsBeforeCompilation)
                            .Select(error => error.ToString()).ToArray();
                        if (output.Errors.Count > 0 || compileLogErrors.Length > 0)
                        {
                            var details = compileLogErrors.Concat(output.Errors).ToArray();
                            failures.Add(relative + " [compile]: " + string.Join(" | ", details));
                            continue;
                        }

                        if (!execute)
                            continue;

                        int errorsBeforeExecution = Program.Engine.Errors.Count();
                        Program.Engine.Execute(output);
                        var runtimeErrors = Program.Engine.Errors.Skip(errorsBeforeExecution)
                            .Select(error => error.ToString()).ToArray();
                        if (runtimeErrors.Length > 0 || output.Errors.Count > 0)
                        {
                            var details = runtimeErrors.Concat(output.Errors).ToArray();
                            failures.Add(relative + " [execute]: " + string.Join(" | ", details));
                        }
                    }
                    catch (Exception exception)
                    {
                        failures.Add(relative + " [exception]: " + exception);
                    }
                    finally
                    {
                        if (initialized)
                        {
                            try { Program.Final(); }
                            catch (Exception exception) { failures.Add(relative + " [shutdown]: " + exception.Message); }
                        }
                    }
                }

                RunResourceInteropSmokeTest(
                    Path.Combine(root, "Test", "runtimes", "Resource-Interop-Smoke-Test.js"),
                    failures
                );
                RunFileModuleInteropSmokeTest(
                    Path.Combine(root, "Test", "runtimes", "File-Module-Interop-Smoke-Test.djs"),
                    failures
                );
                RunStayPromiseSmokeTest(failures);
            }
            finally
            {
                Environment.CurrentDirectory = originalCurrentDirectory;
                System.Console.SetIn(originalInput);
                System.Console.SetOut(originalOutput);
            }

            System.Console.WriteLine("Sample compatibility: " + samples.Length + " samples checked; " + failures.Count + " total failures.");
            if (failures.Count == 0)
            {
                System.Console.WriteLine("All sample compilation and selected runtime checks passed.");
                return 0;
            }

            foreach (string failure in failures)
                System.Console.Error.WriteLine("FAIL " + failure);
            return 1;
        }

        private static void RunStayPromiseSmokeTest(List<string> failures)
        {
            bool initialized = false;
            try
            {
                Program.Initial();
                initialized = true;

                Program.Interpreter.AddHostObject("stayTest", new Func<Task<int>>(async () =>
                {
                    await Task.Delay(25).ConfigureAwait(false);
                    return 42;
                }));

                object pending = Program.Interpreter.Evaluate(
                    "(async function () { const pending = (async function () { return await stayTest(); })(); const value = await stay(pending); if (value !== 42) throw new Error('stay returned an unexpected value.'); return value; })()"
                );
                object result = Program.Stay(pending);
                if (Convert.ToInt32(result) != 42)
                    failures.Add("stay Promise smoke test returned an unexpected value.");
            }
            catch (Exception exception)
            {
                failures.Add("stay Promise smoke test [exception]: " + exception);
            }
            finally
            {
                if (initialized)
                {
                    try { Program.Final(); }
                    catch (Exception exception) { failures.Add("stay Promise smoke test [shutdown]: " + exception.Message); }
                }
            }
        }

        private static void RunFileModuleInteropSmokeTest(string path, List<string> failures)
        {
            string originalCurrentDirectory = Environment.CurrentDirectory;
            bool initialized = false;
            try
            {
                Program.Initial();
                initialized = true;

                string engineRoot = Path.GetFullPath(Path.Combine(originalCurrentDirectory, "..", "MiMFa DEAL.JS - Engine"));
                if (Directory.Exists(engineRoot))
                {
                    Program.Engine.Resource.CurrentDirectory = engineRoot;
                    Environment.CurrentDirectory = engineRoot;
                }

                var startupErrors = Program.Engine.Errors.Select(error => error.ToString()).ToArray();
                if (startupErrors.Length > 0)
                {
                    failures.Add(Path.GetFileName(path) + " [startup]: " + string.Join(" | ", startupErrors));
                    return;
                }

                string libraryFile = Program.Engine.Resource.Normalize("deal/data/file.djs");
                bool libraryFileExists = Program.Engine.Resource.Exists(libraryFile);
                var dependenciesBeforeCompile = Program.Engine.Dependencies.ToArray();

                var input = new Input(File.ReadAllText(path), Path.GetFullPath(path));
                int errorsBeforeCompilation = Program.Engine.Errors.Count();
                var output = Program.Engine.Compile(input);
                var compileLogErrors = Program.Engine.Errors.Skip(errorsBeforeCompilation)
                    .Select(error => error.ToString()).ToArray();
                if (!libraryFileExists)
                    failures.Add("File module path was not found: " + libraryFile + " (cwd: " + Environment.CurrentDirectory + ").");
                if (!dependenciesBeforeCompile.Any(dependency => dependency.Replace('\\', '/').EndsWith("deal/data/file.djs", StringComparison.OrdinalIgnoreCase)) &&
                    !Program.Engine.Dependencies.Any(dependency => dependency.Replace('\\', '/').EndsWith("deal/data/file.djs", StringComparison.OrdinalIgnoreCase)))
                    failures.Add("File module was not registered as a dependency. Loaded dependencies: " + string.Join(", ", Program.Engine.Dependencies));

                if (output.Errors.Count > 0 || compileLogErrors.Length > 0)
                {
                    var details = compileLogErrors.Concat(output.Errors).ToArray();
                    failures.Add(Path.GetFileName(path) + " [compile]: " + string.Join(" | ", details));
                    return;
                }

                int errorsBeforeExecution = Program.Engine.Errors.Count();
                Program.Engine.Execute(output);
                var runtimeErrors = Program.Engine.Errors.Skip(errorsBeforeExecution)
                    .Select(error => error.ToString()).ToArray();
                if (runtimeErrors.Length > 0)
                    failures.Add(Path.GetFileName(path) + " [execute]: " + string.Join(" | ", runtimeErrors));
            }
            catch (Exception exception)
            {
                failures.Add(Path.GetFileName(path) + " [exception]: " + exception);
            }
            finally
            {
                Environment.CurrentDirectory = originalCurrentDirectory;
                if (initialized)
                {
                    try { Program.Final(); }
                    catch (Exception exception) { failures.Add(Path.GetFileName(path) + " [shutdown]: " + exception.Message); }
                }
            }
        }

        private static void RunResourceInteropSmokeTest(string path, List<string> failures)
        {
            bool initialized = false;
            try
            {
                Program.Initial();
                initialized = true;

                var startupErrors = Program.Engine.Errors.Select(error => error.ToString()).ToArray();
                if (startupErrors.Length > 0)
                {
                    failures.Add(Path.GetFileName(path) + " [startup]: " + string.Join(" | ", startupErrors));
                    return;
                }

                Program.Interpreter.Evaluate(File.ReadAllText(path));
            }
            catch (Exception exception)
            {
                failures.Add(Path.GetFileName(path) + " [execute]: " + exception);
            }
            finally
            {
                if (initialized)
                {
                    try { Program.Final(); }
                    catch (Exception exception) { failures.Add(Path.GetFileName(path) + " [shutdown]: " + exception.Message); }
                }
            }
        }
    }
}
