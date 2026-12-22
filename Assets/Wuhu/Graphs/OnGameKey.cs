using Unity.VisualScripting;
using UnityEngine;

namespace Wuhu.Graphs
{
    // Replaces OnKeyboardInput, for UI_Toggler, whose key is set per object.
    [UnitCategory("Events/Input")]
    public sealed class OnGameKey : MachineEventUnit<EmptyEventArgs>
    {
        protected override string hookName => EventHooks.Update;

        [DoNotSerialize]
        public ValueInput key { get; private set; }

        [DoNotSerialize]
        public ValueInput action { get; private set; }

        protected override void Definition()
        {
            base.Definition();

            key = ValueInput(nameof(key), KeyCode.Space);
            action = ValueInput(nameof(action), PressState.Down);
        }

        protected override bool ShouldTrigger(Flow flow, EmptyEventArgs args)
        {
            var code = flow.GetValue<KeyCode>(key);
            var state = flow.GetValue<PressState>(action);

            switch (state)
            {
                case PressState.Down: return ExplorerInput.GetKeyDown(code);
                case PressState.Up: return ExplorerInput.GetKeyUp(code);
                case PressState.Hold: return ExplorerInput.GetKey(code);
                default: throw new UnexpectedEnumValueException<PressState>(state);
            }
        }
    }
}
