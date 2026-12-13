# macOS VM (Omarchy bar widget)

An [Omarchy](https://omarchy.org/) shell plugin that puts a simbox macOS VM on
the bar: an icon that reflects live status, and a click-to-open panel with a
Start/Stop button.

It talks only to `reims-ctl`, as an argument list. It does not shell out with
the VM name, and it does not read or write the VM disk.

The VM name is `macos26`, the one `simbox vm create macos26` creates. Status
comes from `reims-ctl show`. Start and stop call `reims-ctl start` and
`reims-ctl stop`.

## Install

```bash
omarchy plugin add https://github.com/DoppioJP/omarchy-macos-vm-plugin.git --enable
```

## Remove

```bash
omarchy plugin remove jjp.macos-vm
```

## Update

```bash
omarchy plugin update jjp.macos-vm
```

## Dependencies

- **simbox** with the reims-vgpu engine installed at
  `~/.local/share/simbox/engine/current/bin/reims-ctl`
- A VM named `macos26` under `~/.local/share/reims-ctl/vms/macos26`

Without the engine or that VM, the widget stays dim and reports that it is
not set up.

## License

MIT. See `LICENSE`.
