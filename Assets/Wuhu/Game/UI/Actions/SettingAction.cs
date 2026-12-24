using TMPro;
using UnityEngine;

namespace Wuhu
{
    // An action on a setting, whose button shows the current value.
    public abstract class SettingAction : MenuAction
    {
#pragma warning disable 0649 // Set on the scene object
        [SerializeField] protected GameSession session;
        [SerializeField] TMP_Text label;
#pragma warning restore 0649

        protected GameSettings Settings => session.Settings;

        protected virtual void OnEnable()
        {
            Settings.Changed += Refresh;
            Refresh();
        }

        protected virtual void OnDisable() => Settings.Changed -= Refresh;

        protected void Refresh() => label.SetText(Value);

        protected abstract string Value { get; }
    }
}
