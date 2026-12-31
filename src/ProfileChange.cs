using System.Collections.Generic;
using System.IO;
using System.Linq;

namespace SeaPowerKeel.ModManager;

/// <summary>
/// What loading a profile would do to the list as it is now, shown before it happens. It follows the game's own Load: the profile's mods
/// first, in its order and with its ticks, every other mod off, and a mod that is not installed left out without a word.
/// </summary>
internal sealed class ProfileChange
{
    public readonly List<ModEntry> SwitchOn = new(), SwitchOff = new();
    /// <summary>On now, but the profile does not know them: installed after it was saved.</summary>
    public readonly List<ModEntry> Unknown = new();
    /// <summary>On in the profile and not installed.</summary>
    public readonly List<(string Dir, ulong Id)> NotInstalled = new();
    /// <summary>Mods that are on before and after stand in another order.</summary>
    public bool OtherOrder;

    /// <summary>A folder name the game could apply to the wrong mod: two installed mods have it, or two lines of the profile end at one mod.</summary>
    public string AmbiguousFolder;

    public bool ChangesNothing => AmbiguousFolder == null && SwitchOn.Count + SwitchOff.Count + Unknown.Count + NotInstalled.Count == 0 && !OtherOrder;

    public static ProfileChange Of(IList<(string Dir, bool On, ulong Id)> profile, IList<ModEntry> mods)
    {
        var change = new ProfileChange();
        var known = new Dictionary<ModEntry, bool>();
        var stay = new List<ModEntry>();
        foreach ((string dir, bool on, ulong id) in profile)
        {
            // By item first, then by folder name, as the game finds it.
            ModEntry mod = id != 0 ? mods.FirstOrDefault(m => m.SteamId == id) : null;
            if (mod == null && dir.Length > 0)
            {
                List<ModEntry> matches = mods.Where(m => Path.GetFileName(m.Folder) == dir).Take(2).ToList();
                if (matches.Count > 1)
                {
                    change.AmbiguousFolder = dir;
                    return change;
                }
                mod = matches.FirstOrDefault();
            }
            if (mod == null)
            {
                if (on)
                    change.NotInstalled.Add((dir, id));
                continue;
            }
            if (known.TryGetValue(mod, out bool before))
            {
                // The second line was a mod that is gone since: the game gives its tick to this one.
                if (before == on)
                    continue;
                change.AmbiguousFolder = Path.GetFileName(mod.Folder);
                return change;
            }
            known[mod] = on;
            if (on && mod.On)
                stay.Add(mod);
            else if (on != mod.On)
                (on ? change.SwitchOn : change.SwitchOff).Add(mod);
        }
        change.Unknown.AddRange(mods.Where(m => m.On && !known.ContainsKey(m)));
        change.OtherOrder = !stay.SequenceEqual(mods.Where(stay.Contains));
        return change;
    }
}
