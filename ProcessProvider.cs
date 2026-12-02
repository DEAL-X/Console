using System;
using System.Diagnostics;
using System.IO;
using System.Text;
using System.Threading.Tasks;
using Newtonsoft.Json.Linq;

namespace MiMFa.Engine.DEAL.Console
{
    /// <summary>
    /// Starts child processes for host integrations such as MCP stdio.
    /// The JavaScript-facing configuration is passed as JSON to avoid
    /// ClearScript overload and object-marshalling ambiguities.
    /// </summary>
    public sealed class ProcessProvider
    {
        public Task DelayAsync(int milliseconds) => Task.Delay(Math.Max(0, milliseconds));

        public ProcessSession Start(string optionsJson)
        {
            if (string.IsNullOrWhiteSpace(optionsJson))
                throw new ArgumentException("Process options are required.", nameof(optionsJson));

            var options = JObject.Parse(optionsJson);
            var fileName = (string)options["fileName"];
            if (string.IsNullOrWhiteSpace(fileName))
                throw new ArgumentException("Process fileName is required.", nameof(optionsJson));

            var info = new ProcessStartInfo
            {
                FileName = fileName,
                WorkingDirectory = (string)options["workingDirectory"] ?? Environment.CurrentDirectory,
                UseShellExecute = false,
                CreateNoWindow = true,
                RedirectStandardInput = true,
                RedirectStandardOutput = true,
                RedirectStandardError = true,
                StandardInputEncoding = new UTF8Encoding(false),
                StandardOutputEncoding = new UTF8Encoding(false),
                StandardErrorEncoding = new UTF8Encoding(false)
            };

            var arguments = options["args"] as JArray;
            if (arguments != null && arguments.Count > 0)
                foreach (var argument in arguments)
                    info.ArgumentList.Add(argument?.ToString() ?? string.Empty);
            else
                info.Arguments = (string)options["arguments"] ?? string.Empty;

            var environment = options["env"] as JObject;
            if (environment != null)
                foreach (var item in environment)
                    info.Environment[item.Key] = item.Value?.ToString() ?? string.Empty;

            var process = new Process { StartInfo = info };
            if (!process.Start())
            {
                process.Dispose();
                throw new InvalidOperationException("The process could not be started: " + fileName);
            }
            return new ProcessSession(process);
        }
    }

    /// <summary>
    /// A running process with asynchronous line-oriented standard streams.
    /// </summary>
    public sealed class ProcessSession : IDisposable
    {
        private readonly Process _process;
        private bool _disposed;

        internal ProcessSession(Process process)
        {
            _process = process ?? throw new ArgumentNullException(nameof(process));
            _process.StandardInput.NewLine = "\n";
        }

        public bool HasExited => _process.HasExited;
        public int Id => _process.Id;
        public int ExitCode => _process.ExitCode;

        public Task<string> ReadLineAsync() => _process.StandardOutput.ReadLineAsync();
        public Task<string> ReadErrorLineAsync() => _process.StandardError.ReadLineAsync();
        public Task WriteLineAsync(string value) => _process.StandardInput.WriteLineAsync(value ?? string.Empty);
        public Task FlushAsync() => _process.StandardInput.FlushAsync();
        public void CloseInput() => _process.StandardInput.Close();
        public Task WaitForExitAsync() => _process.WaitForExitAsync();

        public void Kill()
        {
            if (!_process.HasExited)
                _process.Kill(true);
        }

        public void Dispose()
        {
            if (_disposed) return;
            _disposed = true;
            if (!_process.HasExited)
                _process.Kill(true);
            _process.Dispose();
        }
    }
}
