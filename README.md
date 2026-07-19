# SteamLab — Blank Vape Device Template (Godot)

A **fully procedural, completely blank** pod-style vape device for
[Godot 4](https://godotengine.org). Nothing on it carries text, colour or
branding — it renders as a neutral matte "clay" template so **any design can be
applied on top**.

The shape is modelled from a reference photo: a flat rectangular slab with
softly chamfered corners and beveled edges, a stepped narrower mouthpiece with a
rounded lip and an oval vapor slot, a slim tinted window on one side edge, and a
tiny pinhole indicator on the front face.

> Because the whole model is generated in code (`SurfaceTool` / `ArrayMesh`),
> there are no baked-in materials, logos or colours to strip out. It is blank by
> construction.

## Contents

| Path | What it is |
| --- | --- |
| `scripts/vape_device.gd` | The device itself. A `@tool` script that builds the mesh procedurally. This is the reusable asset. |
| `scripts/showcase.gd` | A studio preview: three views (front / side / three-quarter hero) on a dark backdrop with a soft three-point light rig. |
| `scenes/vape_device.tscn` | The bare device on its own — drop this into your game. |
| `scenes/main.tscn` | The showcase scene (this is the project's main scene). |

## Running it

1. Open the folder as a project in **Godot 4.2+**.
2. Press **Play** (`F5`). The showcase scene renders the three blank views.
3. To use just the device, instance `scenes/vape_device.tscn` (or add a
   `Node3D` and attach `scripts/vape_device.gd`).

The scripts are `@tool` scripts, so the model also builds live in the editor
viewport. Toggle the **Rebuild** checkbox in the Inspector after changing any
dimension.

## Applying your own design

The front face is UV-unwrapped to fill the whole `0..1` texture space — that is
the **design area**. Pick whichever workflow fits:

- **Albedo texture** — assign your artwork to the `Shell` mesh's material
  `albedo_texture`; it lands on the front face.
- **Decal node** — add a `Decal`, point it at the front face, and set its
  `texture_albedo`. Non-destructive and easy to swap per skin.
- **Custom material / shader** — replace `Shell.material_override` entirely.

Adjustable in the Inspector: body / mouthpiece dimensions, corner radius, edge
bevel, and toggles for the window, pinhole and vapor slot.

## Notes

This is a design/geometry template for use in Godot. It depicts a generic device
form only and contains no branding of any kind.
