# community_liquid_glass_card - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_liquid_glass_card (`liquid_glass_card`)

Class: Community::LiquidGlassCard::Component - BEM block `community-liquid_glass_card`.
- `material:` (symbol) - one of clear|tinted, default "clear", required - :clear frosts and bends what is behind; :tinted is painted in the card's own bg-* class.
- `blur:` (float) - default 3.0 - Clear glass: how much the backdrop is frosted, in px like CSS blur(); 0 shows it sharp.
- `live:` (boolean) - default false - Repaint the backdrop every frame, for content that moves behind the card.
- `optics:` (any) - Fine tuning of the glass, the original's GlassOptics with snake_case keys (tint_color:, border_alpha:, dark: { tint: } and the rest), merged over the card's own.
- `tint:` (float) - Clear glass: how much tint covers the backdrop, 0 to 1 (0.85 of white on a light page, 0.62 of a dark grey on a dark one when unset; given, it applies to both).
- PART `liquid-glass-card` - The card: the glass's host, with its CSS look until the glass draws | states: data-material=clear|tinted (always - material:); data-liquid-glass-ready (once the glass's first frame is drawn); data-liquid-glass-tone=light|dark (clear glass, once measured: the colour it ends up)
- PART `liquid-glass-card-shadow` - The drop shadow, under the glass
- RULE: The block is the card's content; class: sizes it, pads it and gives its corners (rounded-[28px] unless a rounded-* class is passed).
- RULE: Use it over colour, imagery or motion: on a flat background there is nothing to bend. Pass live: true only when content moves behind it.
- RULE: It is not for long text or forms, nor for one clickable action (use liquid_glass_button).
- RULE: Tinted glass takes its colour from the card's own CSS background: pass a bg-* class with material: :tinted.
