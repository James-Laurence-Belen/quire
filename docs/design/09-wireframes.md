# Stage 9: Wireframes

Layout only, not final look. Key: `▌▐` spine · `●` seal · `⌇` paperclip · `║` ribbon · `┄` stitched line · `▀▀` shelf board · `┆` faded rose margin line.

## Decisions
- The delete icon is a **small basket**, matching the word "Basket."
- Primary buttons use **plain words** ("Create," not "Bind").
- The Page's left margin column stays as designed, and will be adjusted after real use.

### W1. Shelf
```
┌─────────────────────────────┐
│ ❦ Quire          ☾   ⌕   ⋯ │  top bar
│ ═══════════════════════════ │
│ PINNED┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄ │
│  ▌▐  ⌇[Things to remember]  │  top shelf: pinned
│▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀│    spines + sheets
│ NOTEBOOKS┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄ │
│  ▌T ▐▌R▐▌L ▐▌U  ▐▌P▐        │  spines, width =
│  ▌r ▐▌e▐▌e ▐▌n  ▐▌o▐        │    page count
│  ▌a ▐▌c▐▌t ▐▌i  ▐▌e▐        │
│  ▌v ▐▌i▐▌● ▐▌.  ▐▌m▐        │  ● sealed
│  ▌XII▌IV▌  ▐▌XXIII▌V▐       │  Roman counts
│▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀│  (more boards if needed)
│ LOOSE PAGES┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄ │
│    ┌─────────────[errands]┐ │
│    │ Grocery list   Today │ │  desk sheets,
│  ┌─┴────────────────────┐ │ │  casually offset
│  │ Birthday ideas  Yest.│─┘ │
│  └──┬───────────────────┴┐  │
│     │● Dream from Tue 6 Oct│ ║│  ribbon = new
│     └──────────────────────┘ ║│
└─────────────────────────────┘
```

### W2. First launch
```
┌─────────────────────────────┐
│ ❦ Quire          ☾   ⌕   ⋯ │
│ ═══════════════════════════ │
│ NOTEBOOKS┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄ │
│   An empty shelf, for now.  │
│▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀│
│ LOOSE PAGES┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄ │
│   ┌────────────────────────┐│
│   │ Welcome to Quire  Today││  the welcome page
│   └────────────────────────┘│
│                           ║ │
└─────────────────────────────┘
```

### W3. Dragging a page onto another
```
│ LOOSE PAGES┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄ │
│      ╱‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾╲    │  lifted page
│     │ Grocery list       │   │
│      ╲_________________╱    │
│   ┌ ┄ ┄ ┄ ┄ ┄ ┄ ┄ ┄ ┄ ┄ ┐   │  drop target: dotted
│   ┆ Birthday ideas  Yest.┆   │    thread outline
│   └ ┄ ┄ ┄ ┄ ┄ ┄ ┄ ┄ ┄ ┄ ┘   │
│  Release to make a notebook  │  hint text
```
Dragging onto a **spine** makes its stitches glow brass ("add to this notebook").

### W4. Selecting several pages
```
│ ✕  2 selected     [Make notebook] │
│   ┌─────────────────────────┐     │
│   │◉ Grocery list    Today  │     │  ◉ selected (brass frame)
│   └─────────────────────────┘     │
│   ┌─────────────────────────┐     │
│   │◉ Birthday ideas   Yest. │     │
│   └─────────────────────────┘     │
│   │○ Books to read    1 Oct │     │
```

### W5. "New" sheet (from the ribbon)
```
│▒▒▒▒▒▒▒▒ dimmed shelf ▒▒▒▒▒▒▒▒│
│ ╭───────────────────────────╮ │
│ │           ───             │ │
│ │  ▭  New page              │ │
│ │  ▌▐ New notebook          │ │
│ ╰───────────────────────────╯ │
```

### W6. Notebook
```
┌─────────────────────────────┐
│ ‹  Travel                ⋯ │
│    XII PAGES · [trips]      │
│ ┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄ │
│ ⌇ f.1 Packing list ··· 2 Oct│  pinned first
│ ┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄ │
│   f.12 Lisbon, day 3 · Today│  table of contents,
│   f.11 Train times ····Yest.│    most recent first
│   f.10 Café near the ·· 3 Oct│
│        bridge               │
│   f.9  Budget ········ 1 Oct│
│                           ║ │  ribbon = new page here
└─────────────────────────────┘
```

### W7. Page
```
┌─────────────────────────────┐
│ ‹                        ⋯ │
│ f.3   ┆ Sunday market       │
│       ┆─────────────────────│
│ SUN   ┆ Go early, the bread │
│ 4 OCT ┆ stall sells out by  │
│ edited┆ nine.               │
│ 2h ago┆─────────────────────│
│       ┆ ☑ S̶o̶u̶r̶d̶o̶u̶g̶h̶ ̶l̶o̶a̶f̶  │
│[errand┆ ☐ Honey from the    │
│[weeke.┆   hill farm         │
│  ⌇    ┆─────────────────────│
│       ┆         ❦           │  end mark
└─────────────────────────────┘

 When text is selected:
       ┌──────────────────┐
       │ B  I  U  ●ink    │
       └──────────────────┘
```

### W8. Seal sheet
```
│ ╭───────────────────────────╮ │
│ │          ( Q )            │ │
│ │   Seal "Dream from Tue"   │ │
│ │ If you forget this pass-  │ │
│ │ word, no one can open     │ │
│ │ this, not even you.       │ │
│ │ Password  ______________  │ │
│ │ Confirm   ______________  │ │
│ │ [ Cancel ]   [■ Seal ■]   │ │
│ ╰───────────────────────────╯ │
```

### W9. Unseal sheet
```
│ ╭───────────────────────────╮ │
│ │          ( Q )            │ │
│ │       Letters             │ │
│ │ Password  ______________  │ │
│ │ That isn't it.            │ │  only after a wrong try
│ │ [ Cancel ]  [■ Unseal ■]  │ │
│ ╰───────────────────────────╯ │
```

### W10. Item menu
```
│ ╭───────────────────────────╮ │
│ │ Birthday ideas for Mum    │ │
│ │ ⌇  Pin                    │ │
│ │ ▭  Tags                   │ │
│ │ →  Move to…               │ │
│ │ ●  Seal                   │ │
│ │ ┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄  │ │
│ │ (basket)  Delete          │ │  small basket icon
│ ╰───────────────────────────╯ │
```

### W11. Index (search)
```
┌─────────────────────────────┐
│ ‹  Search___________________ │
│ TAGS┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄ │  before typing
│ [errands] [family] [gifts]  │
│ [reading] [trips]           │
└─────────────────────────────┘
 While typing "market":
│ NOTEBOOKS┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄ │
│  (none)                     │
│ PAGES┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄ │
│  Sunday ▒market▒ ···· Shelf │
│  Flea ▒market▒ list · Travel│
│ ● Market day ········ Shelf │  sealed: title match only
```

### W12. Basket
```
┌─────────────────────────────┐
│ ‹  Basket                   │
│ Old notes ··· 28 days left  │
│              [Restore] [⋯]  │
│ ● Old diary ·· 12 days left │
│              [Restore] [⋯]  │
│ ┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄ │
│        Empty basket         │
└─────────────────────────────┘
```

### W13. Settings
```
┌─────────────────────────────┐
│ ‹  Settings                 │
│ LIGHT┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄ │
│ [Automatic|Daylight|Lamp.]  │
│ Lamplight from 6 PM to 6 AM │  only when Automatic
│ LAUNCH┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄ │
│ Show launch screen    [●─]  │
│ ABOUT┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄┄ │
│ Read the welcome page  ›    │
│ Version 1.0                 │
└─────────────────────────────┘
```

### W14. Make or edit a notebook
```
│ ╭───────────────────────────╮ │
│ │ New notebook              │ │
│ │ Name  ___________________ │ │
│ │ Cloth                     │ │
│ │ ▦ ▦ ▦ ▦ ▦ ▦ ▦ ▦           │ │  8 cloth chips
│ │ [ Cancel ]  [■ Create ■]  │ │
│ ╰───────────────────────────╯ │
```

### W15. Delete a notebook
```
│ ╭───────────────────────────╮ │
│ │ Delete "Travel"?          │ │
│ │ It has 12 pages.          │ │
│ │ [ Return pages to Shelf ] │ │
│ │ [ Delete pages too      ] │ │
│ │          Cancel           │ │
│ ╰───────────────────────────╯ │
```

### W16. Tags sheet
```
│ ╭───────────────────────────╮ │
│ │ Tags                      │ │
│ │ ✓[errands] [family]       │ │  tap to toggle
│ │  [gifts] ✓[weekend]       │ │
│ │ + New tag: _____  ▭▭▭▭▭▭  │ │  name + 6 colors
│ │                 [Done]    │ │
│ ╰───────────────────────────╯ │
```
