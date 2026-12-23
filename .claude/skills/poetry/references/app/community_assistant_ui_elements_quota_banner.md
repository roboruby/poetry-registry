# community_assistant_ui_elements_quota_banner - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_quota_banner (`assistant_ui_elements_quota_banner`)

Class: Community::AssistantUiElementsQuotaBanner::Component - BEM block `community-assistant_ui_elements_quota_banner`.
- `limit:` (integer) - default 0 - Quota size.
- `resets_in:` (string) - default "" - Time until reset, e.g. 3h 12m.
- `unit:` (string) - default "" - What is counted, e.g. messages.
- `upgrade_label:` (string) - default "" - Label of the upgrade button.
- `upgrade_url:` (string) - default nil - POST target of the upgrade button; absent renders an inert button.
- `used:` (integer) - default 0 - Amount used.
- PART `assistant-ui-elements-quota-banner` - The banner root
- PART `assistant-ui-elements-quota-banner-left` - The amount left
- PART `assistant-ui-elements-quota-banner-resets` - The reset time
- PART `assistant-ui-elements-quota-banner-meter` - The meter track
- PART `assistant-ui-elements-quota-banner-fill` - The meter fill
- PART `assistant-ui-elements-quota-banner-used` - The used of limit text
- PART `assistant-ui-elements-quota-banner-upgrade` - The upgrade button
- RULE: upgrade_url: absent renders an inert button; present, the button is a POST form.
- RULE: The root's data-level is ok, tight (90% or more used) or exhausted (limit reached).
