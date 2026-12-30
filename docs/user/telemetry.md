# Diagnostic data

T3 Code keeps logs, resource history, and trace spans on the environment host for [Diagnostics](./diagnostics.md). The mobile app keeps recent startup crashes on the device.

## Agent feedback

**Settings → Maintenance → Agent feedback** controls who can create reports saved on the host.

- **Off** (default) disables feedback tools.
- **When I ask** shows a preview card before the agent saves a report you requested. You can choose whether to include a bounded conversation excerpt.
- **Automatic** also lets agents save local reports about errors they encounter.

List reports on the host with `t3 feedback list [--json]`.

## Agent activity for mobile notifications

**Settings → Sharing & access → Publish agent activity** sends project and thread titles, model names, and turn status to the T3 Connect relay for [mobile notifications and live activities](./remote-access.md#mobile-notifications). Turn it off in the environment's settings to stop publishing that activity.
