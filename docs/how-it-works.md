# How Thin Rivers works

Thin Rivers changes two settings while Wonderdraft runs. It changes no files.

## What sets the 2 px minimum

Wonderdraft's river tool keeps a smallest width, 2 px, and a largest, 16 px.
Three things read the smallest width:

- the river panel's **Size** slider, which takes it as its minimum when the
  editor is built;
- the mouse-wheel shortcut that makes the river narrower;
- **Fade In**, which starts a river's source at the smallest width.

Nothing else holds rivers to 2 px. A finished river is painted into the map
as pixels, so the width isn't stored or checked again when a map is saved or
opened.

## What the mod does

Each time a map opens, Wonderdraft builds a new canvas and editor. The mod
notices the new canvas and then:

1. lowers the river tool's smallest width to 1 px;
2. lowers the **Size** slider's minimum to match.

It finds both through Wonderdraft's own references to them, and gives up
quietly (with one line in the log) if they aren't there, for example after a
Wonderdraft update that changed them. Rivers then keep their usual minimum.

## What is untested

- How a 1 px river looks in the editor and in exports at each scale. Rivers
  are drawn with a soft texture, so a very thin one may look faint.
- Widths below 1 px. The slider moves in whole pixels.
