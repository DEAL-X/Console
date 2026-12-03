using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using System.Threading;
using System.Threading.Tasks;
using Microsoft.ClearScript;
using Microsoft.ClearScript.JavaScript;
using Microsoft.ClearScript.V8;
using MiMFa.Core.Resources;
using MiMFa.Engine.Core;
using MiMFa.Engine.DEAL.Console.Promise;
using MiMFa.Engine.Put;

namespace MiMFa.Engine.DEAL.Console
{
    public static class Program
    {
        public static int DisplayMode { get; set; } = 9;
        public static bool IsAlive { get; set; } = false;
        public static JavaScript.Engine Engine { get; set; }
        public static V8ScriptEngine Interpreter { get; set; }
        public static PromiseManager Tasks { get; set; }
        public static Dictionary<string, object> Environment { get; set; }  = new Dictionary<string, object>();
        public static object Add(string key, object value = null) => Environment[key] = value;
        public static bool Remove(string key) => Environment.Remove(key);
        public static bool Has(string key) => Environment.ContainsKey(key);


        /// <summary>W
        /// The main entry point for the application.
        /// </summary>
        [STAThread]
        static void Main(params string[] args)
        {
            System.Console.OutputEncoding =
            System.Console.InputEncoding = System.Text.Encoding.UTF8;

            if (args.Any(arg => string.Equals(arg, "--test-resource-interop", StringComparison.OrdinalIgnoreCase)))
            {
                System.Environment.ExitCode = SampleRegressionTests.RunResourceInterop();
                return;
            }

            if (args.Any(arg => string.Equals(arg, "--test-samples", StringComparison.OrdinalIgnoreCase)))
            {
                System.Environment.ExitCode = SampleRegressionTests.Run();
                return;
            }

            Initial();
            if (args.Length > 0)
                foreach (var arg in args)
                    Display(Engine.Execute(arg));
            else do
            {
                Survival();
            } while (IsAlive);
            Final();
        }

        public static void Initial()
        {
            Engine = new JS.Engine();

            IsAlive = true;
            Interpreter = new V8ScriptEngine(
                V8ScriptEngineFlags.EnableArrayConversion |
                V8ScriptEngineFlags.EnableDateTimeConversion |
                V8ScriptEngineFlags.EnableDynamicModuleImports |
                V8ScriptEngineFlags.EnableStringifyEnhancements |
                V8ScriptEngineFlags.MarshalAllInt64AsBigInt |
                V8ScriptEngineFlags.SetTimerResolution |
                V8ScriptEngineFlags.UseCaseInsensitiveMemberBinding |
                V8ScriptEngineFlags.UseSynchronizationContexts |
                V8ScriptEngineFlags.EnableValueTaskPromiseConversion |
                V8ScriptEngineFlags.EnableTaskPromiseConversion
            );

            Interpreter.DocumentSettings.SearchPath = System.Environment.CurrentDirectory + Path.DirectorySeparatorChar;
            Interpreter.DocumentSettings.AccessFlags = DocumentAccessFlags.EnableFileLoading;

            Interpreter.AddHostType("application", typeof(Program));
            Interpreter.AddHostType("console", typeof(System.Console));
            Interpreter.AddHostObject("host", new ExtendedHostFunctions());

            Interpreter.AddHostObject("Core", new HostTypeCollection(
                    "mscorlib",
                    "System",
                    "System.Core",
                    "System.Xml",
                    "System.Linq",
                    "System.Data",
                    "System.Threading",
                    "System.Collections",
                    "System.Reflection",
                    "System.Web",
                    "System.Windows",
                    "Newtonsoft.Json",
                    "MiMFa DEAL - Engine",
                    "MiMFa DEAL.JS - Engine"
               )
            );

            Tasks = new PromiseManager(Interpreter);

            Engine.ExecuteStage = new Stage.Stage((object input, Engine compiler) => Interpreter.Evaluate((string)input));

            Engine.Logged += Logging;
            string title = $"MiMFa DEAL.JS [Version {Engine.Version}]";
            System.Console.Title = title;
            System.Console.WriteLine(title);
            System.Console.WriteLine("©️ MiMFa Corporation. All rights reserved.");
            System.Console.WriteLine("Visit the DEAL project at https://www.deal.mimfa.net.");

            var path = Engine.Resource.Normalize("initial.djs");
            if (Engine.Resource.Exists(path)) Display(Engine.Execute(new Input(null, path)));
            System.Console.WriteLine("");
        }
        public static void Survival()
        {
            var path = Engine.Resource.Normalize("survival.djs");
            if (Engine.Resource.Exists(path)) Display(Engine.Execute(new Input(null, path)));
            else
            {
                System.Console.Write("> ");
                Display(Engine.Execute(System.Console.ReadLine()));
            }
        }
        public static void Final()
        {
            var path = Engine.Resource.Normalize("final.djs");
            if (Engine.Resource.Exists(path)) Display(Engine.Execute(new Input(null, path)));
            else
            {
                Interpreter?.CollectGarbage(true);
                Interpreter?.Dispose();
                Engine?.Dispose();
            }
        }

        public static void Restart()
        {
            Clear();
            Reset();
        }
        public static void Reset()
        {
            Final();
            Initial();
        }
        public static void Clear()
        {
            System.Console.Clear();
        }
        public static void Stop()
        {
            IsAlive = false;
        }
        public static object Stay(object value)
        {
            // This synchronous entry point is used after script evaluation, when
            // V8 is free to process Promise continuations.
            while (true)
            {
                if (value is Task task)
                {
                    task.GetAwaiter().GetResult();
                    value = task.GetType().GetProperty("Result")?.GetValue(task);
                    continue;
                }

                if (value is ScriptObject promise)
                {
                    var info = Tasks?.Find(promise);
                    if (info != null)
                    {
                        value = Tasks.Wait(info);
                        continue;
                    }
                }

                return value;
            }
        }

        public static async Task<object> StayAsync(object value)
        {
            // Use this from JavaScript. Never block the V8 thread while a
            // JavaScript Promise may need V8 to run its continuation.
            while (true)
            {
                if (value is Task task)
                {
                    await task.ConfigureAwait(false);
                    value = task.GetType().GetProperty("Result")?.GetValue(task);
                    continue;
                }

                if (value is ScriptObject promise)
                {
                    var info = Tasks?.Find(promise);
                    if (info != null)
                    {
                        value = await Tasks.WaitAsync(info).ConfigureAwait(false);
                        continue;
                    }
                }

                return value;
            }
        }

        public static void Display(object value)
        {
            switch (DisplayMode)
            {
                case 0:
                    break;
                case 1:
                    System.Console.WriteLine(value);
                    break;
                case 2:
                    DisplayObject(value);
                    break;
                case 3:
                    DisplayJson(value, Newtonsoft.Json.Formatting.None);
                    break;
                case 4:
                    DisplayJson(value, Newtonsoft.Json.Formatting.Indented);
                    break;
                case 5:
                    DisplaySpecial(value);
                    break;
                case 9:
                default:
                    DisplayHybrid(value);
                    break;
            }
        }
        public static void DisplayObject(object value)
        {
            if (!(value is Undefined) && !(value is VoidResult))
                System.Console.WriteLine(value);
        }
        public static void DisplaySpecial(object value)
        {
            value = Stay(value);

            if (!(value is Undefined) && !(value is VoidResult))
                if (value is LogEventArgs)
                    System.Console.WriteLine(((LogEventArgs)value).ToString());
                else if (value is IEnumerable<LogEventArgs>)
                    foreach (var item in value as IEnumerable<LogEventArgs>)
                        DisplaySpecial(item);
                else if (value is IEnumerable<Process>)
                {
                    System.Console.WriteLine(string.Join("\t ", "#", "NAME", "ID", "SESSIONID", "TITLE"));
                    int i = 0;
                    foreach (var item in value as IEnumerable<IResourceEntry>)
                        System.Console.WriteLine(string.Join("\t ", ++i, ((Process)item).ProcessName, ((Process)item).Id, ((Process)item).SessionId, ((Process)item).MainWindowTitle));
                }
                else if (value is IEnumerable<IResourceEntry>)
                {
                    System.Console.WriteLine(string.Join("\t ", "#", "TYPE", "PATH"));
                    int i = 0;
                    foreach (var item in value as IEnumerable<IResourceEntry>)
                        System.Console.WriteLine(string.Join("\t ", ++i, $"{(item.IsFile ? "FILE" : "")}{(item.IsFile && item.IsFolder ? "|" : "")}{(item.IsFolder ? "FOLDER" : "")}", item.Path.Replace(Engine.Resource.CurrentDirectory,"."+Path.DirectorySeparatorChar)));
                }
                else if (value is IEnumerable<IEnumerable<string>>)
                    foreach (var item in value as IEnumerable<IEnumerable<string>>)
                        System.Console.WriteLine(string.Join("\t ", item));
                else if (value is IEnumerable<string>)
                    foreach (var item in value as IEnumerable<string>)
                        System.Console.WriteLine(item);
                else if (value is IEnumerable<PromiseInfo>)
                {
                    System.Console.WriteLine(string.Join("\t ", "#", "NAME", "ID", "PARENT", "STATUS", "SINCE", "UNTIL", "DESCRIPTION"));
                    int i = 0;
                    foreach (var item in value as IEnumerable<PromiseInfo>)
                        System.Console.WriteLine(string.Join("\t ", ++i, item.Name, item.Id, item.ParentId, item.Status, item.CreatedAt, item.SettledAt, item.Error?.Message ?? item.RejectionReason));
                }
                else if (value is IEnumerable<IEnumerable<KeyValuePair<string, string>>>)
                {
                    var ind = 0;
                    foreach (var item in value as IEnumerable<IEnumerable<KeyValuePair<string, string>>>)
                        if (ind++ < 1)
                        {
                            System.Console.WriteLine(string.Join("\t ", item.Select(v => v.Key)));
                            System.Console.WriteLine(string.Join("\t ", item.Select(v => v.Value)));
                        }
                        else System.Console.WriteLine(string.Join("\t ", item.Select(v => v.Value)));
                }
                else if (value is IEnumerable<KeyValuePair<string, string>>)
                    foreach (var item in value as IEnumerable<KeyValuePair<string, string>>)
                        System.Console.WriteLine(string.Join(":\t ", item.Key, item.Value));
                else System.Console.WriteLine(value);
        }
        public static void DisplayJson(object value, Newtonsoft.Json.Formatting? flags = null)
        {
            // Resolve JavaScript Promises converted to .NET Tasks.
            value = Stay(value);
            if (value != null && !(value is Undefined) && !(value is VoidResult)) 
                try
                {
                    System.Console.WriteLine(Newtonsoft.Json.JsonConvert.SerializeObject(value, flags ?? Newtonsoft.Json.Formatting.Indented));
                }
                catch { DisplayObject(value); }
        }
        public static void DisplayHybrid(object value)
        {
            value = Stay(value);
            if (
                value is string ||
                value is LogEventArgs ||
                value is IEnumerable<LogEventArgs> ||
                value is IEnumerable<IResourceEntry> ||
                value is IEnumerable<PromiseInfo> ||
                value is IEnumerable<string> ||
                value is IEnumerable<IEnumerable<string>>
            ) DisplaySpecial(value);
            else DisplayJson(value);
        }


        private static void Logging(Engine engine, Core.LogEventArgs e)
        {
            switch (e.Status)
            {
                case Core.LogStatus.Error:
                    System.Console.Error.WriteLine(e);
                    break;
                default:
                    break;
            }
        }

    }
}
