using Microsoft.ClearScript;
using Microsoft.ClearScript.JavaScript;
using Microsoft.ClearScript.V8;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading;
using System.Threading.Tasks;

namespace MiMFa.Engine.DEAL.Console.Promise
{
    public sealed class PromiseManager : List<PromiseInfo>, IDisposable
    {
        private readonly object Sync = new object();

        private V8ScriptEngine Engine;
        private V8PromiseHook PreviousPromiseHook;
        private V8PromiseRejectionCallback PreviousRejectionCallback;

        public List<PromiseInfo> All
        { 
            get {
                lock (Sync) return this.ToList();
            } 
        }
        public List<PromiseInfo> Pendings
        {
            get {
                lock (Sync) return this.Where(x => x.IsPending).ToList();
            }
        }
        public List<PromiseInfo> Completeds
        {
            get
            {
                lock (Sync) return this.Where(x => x.IsCompleted).ToList();
            }
        }
        public List<PromiseInfo> Rejecteds
        {
            get
            {
                lock (Sync) return this.Where(x => x.Status == PromiseStatus.Rejected).ToList();
            }
        }
        public PromiseInfo First
        {
            get { lock (Sync) return this.First(); }
        }
        public PromiseInfo Last
        {
            get { lock (Sync) return this.Last(); }
        }

        public PromiseManager(V8ScriptEngine engine)
        {
            Attach(engine);
        }


        public void Attach(V8ScriptEngine engine)
        {
            if (engine == null)
                throw new ArgumentNullException(nameof(engine));

            lock (Sync)
            {
                if (Engine != null)
                    Detach();

                Engine = engine;

                PreviousPromiseHook = Engine.PromiseHook;
                PreviousRejectionCallback = Engine.PromiseRejectionCallback;

                Engine.PromiseHook = (V8PromiseHook)Delegate.Combine(
                    PreviousPromiseHook,
                    (V8PromiseHook)OnPromise);

                Engine.PromiseRejectionCallback =
                    (V8PromiseRejectionCallback)Delegate.Combine(
                        PreviousRejectionCallback,
                        (V8PromiseRejectionCallback)OnPromiseRejection);
            }
        }
        public void Detach()
        {
            lock (Sync)
            {
                if (Engine == null)
                    return;

                Engine.PromiseHook = (V8PromiseHook)Delegate.Remove(
                    Engine.PromiseHook,
                    (V8PromiseHook)OnPromise);

                Engine.PromiseRejectionCallback =
                    (V8PromiseRejectionCallback)Delegate.Remove(
                        Engine.PromiseRejectionCallback,
                        (V8PromiseRejectionCallback)OnPromiseRejection);

                Engine = null;
            }
        }

        private void OnPromise(V8PromiseEventKind kind, ScriptObject promise, ScriptObject parent)
        {
            lock (Sync)
            {
                PromiseInfo info = Find(promise);

                if (kind == V8PromiseEventKind.Created)
                {
                    if (info != null)
                        return;

                    info = new PromiseInfo
                    {
                        Promise = promise,
                        ParentId = Find(parent)?.Id
                    };

                    this.Add(info);
                    return;
                }

                if (info == null)
                    return;

                switch (kind)
                {
                    case V8PromiseEventKind.Settled:
                        info.Status = PromiseStatus.Settled;
                        info.SettledAt = DateTime.UtcNow;
                        break;

                    case V8PromiseEventKind.BeforeReaction:
                        info.ReactionCount++;
                        break;
                }
            }
        }
        private void OnPromiseRejection(V8PromiseRejectionEventKind kind, ScriptObject promise, object value)
        {
            lock (Sync)
            {
                PromiseInfo info = Find(promise);

                if (info == null)
                    return;

                switch (kind)
                {
                    case V8PromiseRejectionEventKind.RejectedWithoutHandler:
                        info.Status = PromiseStatus.Rejected;
                        info.RejectionReason = value;
                        break;

                    case V8PromiseRejectionEventKind.HandlerAddedAfterRejection:
                        info.IsHandled = true;
                        break;
                }
            }
        }

        public PromiseInfo Find(ScriptObject promise)
        {
            if (promise == null)
                return null;

            lock (Sync)
                return this.FirstOrDefault(
                    x => ReferenceEquals(x.Promise, promise));
        }
        public PromiseInfo At(string id)
        {
            lock (Sync) return this.FirstOrDefault(x => x.Id == id);
        }
        public PromiseInfo At(int id)
        {
            lock (Sync) return this.ElementAtOrDefault(id);
        }

        public async Task<object> WaitAsync(PromiseInfo info)
        {
            if (info == null)
                throw new ArgumentNullException(nameof(info));

            if (info.Promise == null)
                throw new InvalidOperationException("The Promise is unavailable.");

            Task<object> task;

            lock (Sync)
            {
                if (info.CompletionTask == null)
                    info.CompletionTask = info.Promise.ToTask();

                task = info.CompletionTask;
            }

            try
            {
                object result = await task.ConfigureAwait(false);

                lock (Sync)
                {
                    info.Result = result;
                    info.Status = PromiseStatus.Fulfilled;
                    info.SettledAt = DateTime.UtcNow;
                }

                return result;
            }
            catch (Exception ex)
            {
                lock (Sync)
                {
                    info.Error = ex;
                    info.Status = PromiseStatus.Rejected;
                    info.SettledAt = DateTime.UtcNow;
                }

                throw;
            }
        }
        public object Wait(PromiseInfo info)
        {
            return WaitAsync(info).GetAwaiter().GetResult();
        }

        public async Task<object> WaitAsync(string id)
        {
            return await WaitAsync(At(id)).ConfigureAwait(false);
        }
        public object Wait(string id)
        {
            return Wait(At(id));
        }

        public async Task<object[]> WaitAllAsync(IEnumerable<PromiseInfo> promises = null)
        {
            if (promises == null) promises = Pendings;

            PromiseInfo[] items = promises.ToArray();

            return await Task.WhenAll(items.Select(WaitAsync)).ConfigureAwait(false);
        }
        public object[] WaitAll(IEnumerable<PromiseInfo> promises = null)
        {
            return WaitAllAsync(promises).GetAwaiter().GetResult();
        }

        public void RemoveAll()
        {
            lock (Sync) Clear();
        }

        public void Dispose()
        {
            Detach();

            lock (Sync)
            {
                this.RemoveAll();
                Engine = null;
            }
        }
    }
}
