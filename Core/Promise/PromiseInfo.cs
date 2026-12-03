using Microsoft.ClearScript;
using System;
using System.Threading;
using System.Threading.Tasks;

namespace MiMFa.Engine.DEAL.Console.Promise
{
    public sealed class PromiseInfo
    {
        public string Id { get; internal set; }
        public string Name { get; internal set; }
        public ScriptObject Promise { get; internal set; }
        public PromiseStatus Status { get; internal set; }

        public string ParentId { get; internal set; }
        public object Result { get; internal set; }
        public object RejectionReason { get; internal set; }
        public Exception Error { get; internal set; }

        public bool IsHandled { get; internal set; }
        public int ReactionCount { get; internal set; }

        public DateTime CreatedAt { get; internal set; }
        public DateTime? SettledAt { get; internal set; }

        public bool IsPending => Status == PromiseStatus.Pending;
        public bool IsCompleted =>
            Status == PromiseStatus.Fulfilled ||
            Status == PromiseStatus.Rejected;

        internal Task<object> CompletionTask { get; set; }

        internal PromiseInfo()
        {
            Id = Guid.NewGuid().ToString("N");
            Name = "JavaScript Promise";
            Status = PromiseStatus.Pending;
            CreatedAt = DateTime.UtcNow;
        }
    }
}
