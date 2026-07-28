#import "@preview/soulguard-litm:0.1.0": *
#import "smoke-config.typ": test-assets, test-fonts

#show: litm-book.with(
  title: "Provider Smoke",
  running: "Provider Smoke",
  assets: test-assets,
  typography: test-fonts,
)

= Provider Smoke

#weakness-chevron() #weakness-tag[weakness]
#limit-tag[limit] #limit-tag(tier: 3)[limit]
#book-footer(rule: true)

#for name in (
  "success", "success-consequence", "consequence", "backpack", "scratch",
  "origin", "adventure", "greatness", "dice", "die-1", "die-2", "die-3",
  "die-4", "die-5", "die-6", "skippable", "solo-coop", "core-revelation",
  "lore-revelation", "secret-torch", "countdown-limit", "limit-shield",
) [#icon(name) ]

#narration[Provider-backed narration.]

#might-glyph("variable") #might-badge("origin")

#themebook(name: [Theme], might: "origin", examples: ([one], [two]))[
  Theme body.
]

#theme-kit(
  might: "adventure",
  power-tags: ([one], [two]),
  weakness-tags: ([three],),
  special: [Special],
)

#story-theme(
  might: "greatness",
  power-tags: ([one], [two]),
  weakness-tags: ([three],),
)

#power(positive: ([positive],), negative: ([negative],))
#success(effects: (([Effect], [Description]),), extra-feats: ([Feat],))
#consequence([Consequence])
#sparkle-badge()

#recipe(name: [Recipe], ingredients: [Ingredients], statuses: ([ready],))[
  Recipe body.
]
#crafting(
  name: [Crafting],
  ingredients: [Ingredients],
  main-tag: [main],
  tags: ([tag],),
  weakness: [weakness],
)[Crafting body.]

#magic-intro(eyebrow: [Magic], title: [Magic Title], kicker-text: [Kicker])[
  Intro.
]
#magic-entry(header: [Magic Entry], ingredient: [Ingredient])[Magic body.]

#challenge(
  name: [Challenge],
  art: auto,
  difficulty: 2,
  limits: (1,),
  countdown: [Countdown],
  aspects: (("origin", [Aspect]),),
  secrets: (([Secret], [Description]),),
  threats: (([Threat], ([Consequence],)),),
)

#vignette-panel(name: [Panel])

#trope-card(
  desc: [Description],
  kits: (([Kit], [Reference]),),
  choose: (([Choice], [Reference]),),
  backpack: ([tag],),
)

#sidebar-section[Sidebar section.]
#aside-note(title: [Note])[Aside note.]
#icon-legend((icon("skippable"), [Skippable], [Description]))
#tag-list([one], [two])

#constellation(width: 200pt)

#oracle(
  columns: ([Type], [Detail]),
  rows: (([11-16], [First], [Description]),),
)
