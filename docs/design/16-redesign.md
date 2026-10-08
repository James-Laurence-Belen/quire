# Stage 16: Visual Redesign (Impeccable)

On 2026-10-08 the visual world was **redone** using the Impeccable design process, at the owner's request.

## What changed authority
| Topic | Old source | Now |
|---|---|---|
| Product truth (features, rules, flows, vocabulary) | `docs/design/01–04`, `11–15` | **Unchanged.** Still valid. Summarized in `/PRODUCT.md`. |
| Visual world (colors, type, materials, layouts) | `05` Archive direction, `06` DNA, `07` tokens, `08` component looks, `09` wireframe layouts | **Replaced.** `/DESIGN.md` (written after the first build) is the visual authority. |
| Shelf direction contract | — | `.impeccable/surfaces/lib-features-shelf-shelf-screen-dart.md` |

## New world: "Study Cards on a Ring"
- Every page is an **index card**: white card stock, red head rule, pale blue ruling.
- **Loose pages** lie as cards. **Notebooks** are cards bound on a **binder ring**, with a cover in one of 8 flat card stocks. The stack under the cover is drawn from the real page count.
- **Tags** are guide-card tabs at fixed cut positions, so the same tag lines up down a stack.
- **Dates** are a violet rubber stamp.
- **Seal** stays the oxblood wax seal "Q"; the pin stays a steel paperclip.
- **Shell:** a deep teal card box (Material 3 structure: top app bar, extended FAB "New page").
- **Type:** Literata for titles and writing; Courier Prime for typed card details.
- **Lamplight** is a designed dark scheme (dark teal box, dark card stock), not an inversion.

## Superseded old decisions
- Direction C "Archive" (oatmeal paper, brass, cloth spines, a literal bookshelf with boards)
- Lined-paper rhythm and faded rose margin line
- Roman-numeral page counts (now plain numbers)
- The ribbon button (now a Material extended FAB, per Android conventions)
- Libre Caslon Text (now Literata + Courier Prime)
- Archive palette tokens in `07`

Wireframe **content and behavior** in `09` (what each screen contains) still apply; their **layout and styling** follow DESIGN.md.
