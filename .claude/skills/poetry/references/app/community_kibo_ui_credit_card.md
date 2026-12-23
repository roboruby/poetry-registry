# community_kibo_ui_credit_card - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_kibo_ui_credit_card (`kibo_ui_credit_card`)

Class: Community::KiboUiCreditCard::Component - BEM block `community-kibo_ui_credit_card`.
- `back_class:` (string) - Classes for the back face, such as a background and a text colour.
- `front_class:` (string) - Classes for the front face, such as a background and a text colour.
- `provider:` (symbol) - one of visa|amex, default "visa" - The mark provider_mark draws: :visa, :amex, or nil for none.
Slots: front (The front face's content: the chip, a logo, the provider's mark and the holder's name.), back (The back face's content: the magnetic stripe, the number, the expiry and the security code.).
- PART `kibo-ui-credit-card` - The card: a fixed-proportion box the faces fill | states: data-flippable (set when the card has both faces and so a flipper)
- PART `kibo-ui-credit-card-flipper` - The element that turns over, a focus stop, with both faces | states: data-flipped (set while a tap has turned the card over where there is no hover)
- PART `kibo-ui-credit-card-front` - The front face
- PART `kibo-ui-credit-card-back` - The back face
- PART `kibo-ui-credit-card-front-inner` - The front's content box, inside its margin
- PART `kibo-ui-credit-card-back-inner` - The back's content box, inside its margin
- PART `kibo-ui-credit-card-chip` - The chip, left and middle of the front
- PART `kibo-ui-credit-card-logo` - The issuer's logo, top right of the front
- PART `kibo-ui-credit-card-provider` - The provider's mark, bottom right of the front
- PART `kibo-ui-credit-card-holder` - The holder's name
- PART `kibo-ui-credit-card-mag-stripe` - The magnetic stripe across the back
- PART `kibo-ui-credit-card-number` - The card number
- PART `kibo-ui-credit-card-expiry` - The expiry date
- PART `kibo-ui-credit-card-cvv` - The security code
- WIRING flipper: `community--kibo-ui-credit-card` registers; actions tap on click
- RULE: with_front and with_back hold each face's content; a card given both turns over, a card given one shows it flat.
- RULE: Lay the parts out through the block's card: holder, chip, logo, provider_mark, mag_stripe, number, expiry and cvv; place them with absolute classes such as absolute bottom-0 left-0.
- RULE: front_class: and back_class: set a face's colours (a background and a text colour); the defaults are the theme's foreground at 90% with the page's background colour as text.
- RULE: provider: picks the mark provider_mark draws (:visa, :amex, or nil for none); give provider_mark a block for any other mark. The marks are their owners' trademarks.
