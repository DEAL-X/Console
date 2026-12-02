using System;

namespace MiMFa.Engine.DEAL.Console
{
    internal static class ProcessProviderRegressionTests
    {
        public static int Run()
        {
            try
            {
                using (var process = new ProcessProvider().Start(
                    "{\"fileName\":\"cmd.exe\",\"args\":[\"/c\",\"more\"]}"))
                {
                    const string expected = "DEAL_PROCESS_HOST_OK";
                    process.WriteLineAsync(expected).GetAwaiter().GetResult();
                    process.CloseInput();
                    var actual = process.ReadLineAsync().GetAwaiter().GetResult();
                    process.WaitForExitAsync().GetAwaiter().GetResult();
                    if (!string.Equals(actual, expected, StringComparison.Ordinal))
                        throw new InvalidOperationException("Unexpected process output: " + actual);
                    if (process.ExitCode != 0)
                        throw new InvalidOperationException("Child process exited with code " + process.ExitCode);
                }
                System.Console.WriteLine("Process host interop passed.");
                return 0;
            }
            catch (Exception error)
            {
                System.Console.Error.WriteLine(error);
                return 1;
            }
        }
    }
}
