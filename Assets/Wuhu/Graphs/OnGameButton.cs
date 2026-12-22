using Unity.VisualScripting;

namespace Wuhu.Graphs
{
    // Replaces OnButtonInput, OnMouseInput and OnKeyboardInput in the old graphs.
    [UnitCategory("Events/Input")]
    public sealed class OnGameButton : MachineEventUnit<EmptyEventArgs>
    {
        protected override string hookName => EventHooks.Update;

        [DoNotSerialize]
        [PortLabel("Name")]
        public ValueInput buttonName { get; private set; }

        [DoNotSerialize]
        public ValueInput action { get; private set; }

        protected override void Definition()
        {
            base.Definition();

            buttonName = ValueInput(nameof(buttonName), string.Empty);
            action = ValueInput(nameof(action), PressState.Down);
        }

        protected override bool ShouldTrigger(Flow flow, EmptyEventArgs args)
        {
            var name = flow.GetValue<string>(buttonName);
            var state = flow.GetValue<PressState>(action);

            switch (state)
            {
                case PressState.Down: return ExplorerInput.GetButtonDown(name);
                case PressState.Up: return ExplorerInput.GetButtonUp(name);
                case PressState.Hold: return ExplorerInput.GetButton(name);
                default: throw new UnexpectedEnumValueException<PressState>(state);
            }
        }
    }
}
