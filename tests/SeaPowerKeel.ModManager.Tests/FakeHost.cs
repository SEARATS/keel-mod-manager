using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Runtime.CompilerServices;
using SeaPowerKeel.Contract;

namespace SeaPowerKeel.ModManager.Tests;

// Stands in for Keel, as simple as the tests allow. What a test does not use throws, so a new use of Keel is noticed here.
internal sealed class FakeHost : IKeelHost, IKeelMods, IWorkshop
{
    [ModuleInitializer]
    internal static void Lend() => ModManagerPart.Host = new FakeHost();

    public Version Contract => new(1, 1, 0);
    public IKeelMods Mods => this;
    public IWorkshop Workshop => this;

    public IReadOnlyList<INoteLine> ReadNotes(IEnumerable<string> lines) =>
        lines.Where(l => l.Trim().Length > 0).Select(l => (INoteLine)new Line(l.StartsWith("- "), CleanNote(l.StartsWith("- ") ? l.Substring(2) : l))).ToList();
    public string CleanNote(string line) => line.Trim();
    public IEnumerable<string> FindFile(string folder, string fileName) => new[] { Path.Combine(folder, fileName) }.Where(File.Exists);
    public bool IsPicture(string url) => url.StartsWith("https://images.steamusercontent.com/");
    public IWorkshopDownload Download(ulong id) => null;

    private sealed class Line : INoteLine
    {
        public Line(bool bullet, string text) => (Kind, Text) = (bullet ? NoteLineKind.Bullet : NoteLineKind.Plain, text);
        public NoteLineKind Kind { get; }
        public int Level => 0;
        public string Text { get; }
        public string Short(int max) => Text.Length <= max ? Text : Text.Substring(0, max);
    }

    IKeelLog IKeelHost.Log => throw new NotImplementedException();
    IGameState IKeelHost.Game => throw new NotImplementedException();
    IKeelSettings IKeelHost.Settings => throw new NotImplementedException();
    IModProfiles IKeelHost.Profiles => throw new NotImplementedException();
    void IKeelHost.AddReport(Func<string> section) => throw new NotImplementedException();
    void IKeelHost.AddOptions(Action<IOptionsRows> rows) => throw new NotImplementedException();
    void IKeelHost.AddOptions(string heading, Action<IOptionsRows> rows) => throw new NotImplementedException();
    void IKeelHost.EveryFrame(Action update) => throw new NotImplementedException();
    IDisposable IKeelHost.Activity(string what) => throw new NotImplementedException();

    IReadOnlyList<IKeelPlugin> IKeelMods.Plugins => throw new NotImplementedException();
    IKeelPlugin IKeelMods.Keel => throw new NotImplementedException();
    IReadOnlyList<string> IKeelMods.SwitchedOnFolders() => throw new NotImplementedException();
    IReadOnlyList<IRequiredItem> IKeelMods.RequiredItems(string folder) => throw new NotImplementedException();
    bool IKeelMods.IsOtherLoader(ulong workshopId) => throw new NotImplementedException();
    bool IKeelMods.SameFolder(string a, string b) => throw new NotImplementedException();
    void IKeelMods.OfferSort(Func<bool> ready, Action open) => throw new NotImplementedException();

    IWorkshopDownload IWorkshop.Get(ulong id, string name, IKeelPlugin tooOld) => throw new NotImplementedException();
    int IWorkshop.News => throw new NotImplementedException();
    IReadOnlyList<IWorkshopDownload> IWorkshop.Arrived() => throw new NotImplementedException();
    string IWorkshop.FolderOf(ulong id) => throw new NotImplementedException();
    string IWorkshop.PageUrl(ulong id) => throw new NotImplementedException();
    IReadOnlyList<IWorkshopUpdate> IWorkshop.Updates(ulong id) => throw new NotImplementedException();
    byte[] IWorkshop.Read(string url, string form) => throw new NotImplementedException();
    string IWorkshop.Sized(string url, int width, int height) => throw new NotImplementedException();
}
