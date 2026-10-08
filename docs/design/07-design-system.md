# Stage 7: Design System

All values are a starting point. Body size and palettes will be adjusted after real use.

## 7.1 Color

### Base tokens
| Token | Daylight | Lamplight | Used for |
|---|---|---|---|
| `paper` | #EADFCB | #1C140F | Main background |
| `paper-raised` | #F1E8D6 | #261B14 | Loose pages on the desk, sheets |
| `ink` | #2B211A | #EADBC3 | Main text |
| `ink-soft` | #6A5A4A | #B09C80 | Dates, labels |
| `rule` | rgba(120,90,55,0.22) | rgba(234,219,195,0.12) | Lines on the paper |
| `margin-line` | rgba(176,96,96,0.40) faded rose | rgba(200,120,115,0.30) | Ledger margin line |
| `thread` | #8C7558 | #8F7A5E | Stitched dividers and spine stitches |
| `brass` | #A5823F | #C9A45C | Hardware only: paperclip, frames, lamp, ribbon |
| `seal` | #8A1F24 | #A0262C | Only for wax seals |
| `shelf` | #C9B48F | #3A2A1E | Shelf boards |
| `glow` | — | rgba(236,164,80,0.22) | Lamplight's lamp glow |

The faded rose margin line is deliberately pale and pink-leaning so it never reads as seal red.

### Notebook cloth palette (8)
Bottle green, burgundy, tobacco, slate, navy, moss, plum, charcoal. Each has a darker Lamplight version, and gold-stamped titles must pass contrast on all of them.

### Ink colors (5)
Iron black (default), blue-black, sepia, bottle green, faded violet. Each has a readable Lamplight version. No red ink.

### Tag tab colors (6)
Ochre, sage, rose, slate blue, lavender, clay. Muted, each with a Lamplight version.

## 7.2 Typography
One family: a sturdy, letterpress-style book serif (candidate: Libre Caslon Text).

| Style | Size / line height | Used for |
|---|---|---|
| Display | 30 / 36 | Page titles |
| Title | 22 / 28 | Notebook screen header |
| Body | 18 / 30 | Writing (30 = lined-paper rhythm) |
| Spine | 15, tracked, **reads top to bottom** | Titles stamped on spines |
| Meta | 14 / 20 italic | Dates, "edited…" |
| Label | 11, caps, very wide spacing | Section labels, Roman numerals |

## 7.3 Spacing and layout
- Base unit **4 px**. Steps: 4 · 8 · 12 · 16 · 24 · 32.
- **Page layout:** 56 px margin column on the left (margin line at 48 px), 24 px right edge, writing on 30 px lines.
- **Shelf layout:** spines 44 to 72 px wide (by page count), 150 px tall. Shelf boards 6 px thick.
- **Touch targets:** 44 px minimum.

## 7.4 Shape
- 2 px corners on paper and covers.
- Sheets: 12 px rounded top corners.
- Seals: irregular, never a perfect circle.

## 7.5 Depth
| Level | Looks like | Used for |
|---|---|---|
| Flat | No shadow | Paper, text |
| Resting | Soft, short shadow | Spines, loose pages, ribbon |
| Lifted | Larger, softer shadow, slight tilt | Dragging |
| Sheet | Shadow and dimmed background | Sheets |

## 7.6 Textures
- Paper grain 3% or less.
- Cloth weave on spines only.
- No wood photos. Shelf boards are flat color with a shadow.

## 7.7 Icons
- Line icons, 1.6 px stroke, rounded ends, 24 px grid.
- Ink-colored, except hardware (lamp, paperclip): brass.
- No emoji. The ❦ is a type ornament.

## 7.8 Motion
| Token | Duration | Used for |
|---|---|---|
| `quick` | 150 ms | Taps, toggles |
| `standard` | 250 ms | Sheets, moving between screens |
| `gentle` | 400 ms | Lamp glow change, pages gathering |
| `ritual` | 600 ms | Sealing, unsealing, thread sewing |

- Easing: soft slow-down. No bounce.
- With the phone's "reduce motion" setting, rituals become simple fades.

## 7.9 Haptics
| Token | Feel | Used for |
|---|---|---|
| `tick` | Very light | Checking a checklist item |
| `press` | Firm, single | Wax seal pressing on |
| `thread` | Two soft pulses | Pages sewn into a notebook |
| `lift` | Light | Picking up an item to drag |
