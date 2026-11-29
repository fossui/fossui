## 0.1.4

### Fixed

* Flutter 3.50 deprecates importing `package:flutter/material.dart`, and the
  theme layer imported it for `ThemeExtension`, which has no other home yet. The
  import is kept and marked, so analysis is clean again on 3.50. The supported
  SDK range is unchanged.

## 0.1.3

### Added

* `FossMenu` is a dropdown menu: a trigger that opens a panel of rows over the
  page, each row a label with an optional glyph and an optional shortcut, under
  a highlight that follows both the pointer and the arrow keys. The panel opens
  below the trigger and flush with its start edge, flips above when there is no
  room, clamps inside the viewport, and scrolls internally when a long list
  still does not fit. One `items` list carries all three row kinds:
  `FossMenuItem` for an action, `FossMenuItem.separator()` for a divider, and
  `FossMenuItem.label()` for a group heading, so a caller never passes a
  parallel structure to place a divider. A row carries `icon`, `shortcut`,
  `onSelected`, `enabled`, `destructive`, and `inset`. A null `onSelected`
  leaves the row inert: it stays visible at full strength, keeps its place in
  the keyboard walk, and does nothing when selected, which is how you write a
  "coming soon" entry. `enabled: false` is the other thing: it dims the row and
  skips it. The menu shows and announces `shortcut` but never binds it, so the
  app still registers the combination itself. `ArrowUp` and
  `ArrowDown` move the highlight and wrap, `Enter` and `Space` select, and
  `Escape` or a tap outside closes and returns focus to the trigger. A trigger
  that takes its own taps, a `FossButton` with an `onPressed` for instance,
  wins the gesture, so the menu never sees it: pass a `FossMenuController` and
  point that callback at `toggle`. Takes a `FossMenuStyle` for one-off
  overrides.
* `FossBottomNavBar` is the strip of top-level destinations for the bottom of a
  phone screen: three to five cells, each a glyph over a short label, with the
  current one in `foreground` and the rest in `mutedForeground`. It is
  controlled through `value` and `onChanged`, and `onChanged` fires on every
  tap, including a tap on the destination that is already current, so an app
  can hang scroll-to-top or pop-to-root off the second tap. Each
  `FossBottomNavItem` carries a required `label`, an `icon`, an optional
  `selectedIcon` that swaps in while current, an optional `badge` pinned beside
  the glyph, and an `enabled` flag. The bar adds the bottom safe-area inset
  below itself and paints its fill through it, so it needs no `SafeArea` around
  it. Arrow keys move between cells, Home and End reach the ends, and Enter or
  Space activates. Takes a `FossBottomNavBarStyle` for one-off overrides.
* `FossRating` shows a rating as a row of star marks and takes one when you give
  it a callback. With `onChanged` the row responds to a tap or a horizontal
  drag, arrow keys step it, and Home and End reach both ends; without one it is
  an inert display that still announces its value, which is what an average
  needs. `precision` snaps input to whole marks or halves and never touches
  display, so a 4.3 average paints as 4.3 rather than rounding to a half. Three
  sizes (`sm` 16, `md` 20, `lg` 24), any `count`, `emptyIcon` and `filledIcon`
  slots that take any widget and still get the partial fill, and a
  `FossRatingStyle` for one-off overrides. Input never falls back to zero, so a
  stray tap cannot wipe a rating.

### Changed

* The `theme_tailor_annotation` constraint widens to `>=3.1.3 <5.0.0`, so an app
  already on the 4.x line resolves without a downgrade. The supported Flutter
  and Dart versions are unchanged.
* Doc examples and the README no longer name an icon package. Icon slots take
  any `Widget`, so the snippets use neutral placeholders such as
  `const Icon(checkIcon)`, and the package still takes no icon dependency.
* The example app covers all 42 components, including the chip, list tile,
  pagination, and time picker from 0.1.2 and the three additions above.

### Fixed

* The example app builds again on current Flutter. It depended on an icon
  package that no longer compiles now that `IconData` is a final class, and it
  now depends on nothing but `fossui`.
* `FossTabs` with a horizontal strip no longer throws an unbounded-height error
  when its panel scrolls, such as a `ListView`, inside a fixed-height parent.
  Short panels stay content-sized, and tabs inside a scroll view are unchanged.
* `FossPagination` no longer overflows below 360 logical pixels. When seven
  slots do not fit, it shows a plain run of pages around the current one, down
  to previous, current, and next.
* `FossPopover` and `FossTooltip` stay clear of the status bar, the notch, the
  home indicator, and the keyboard.
* `FossPopover` and `FossTooltip` no longer cover their trigger when neither
  side has room. They open on the roomier side and shrink to fit.
* `FossPopover` with a focusable trigger, such as a `FossButton`, is a single
  Tab stop, and focus returns to the trigger on close. A trigger that cannot
  take focus opens with Enter or Space.
* A modal `FossPopover` no longer hides its content from VoiceOver on iOS. The
  scrim still takes every tap behind it.

## 0.1.2

### Added

* `FossChip` presents a compact pill for a value the user can pick or drop. The
  callbacks decide its shape: with neither it is a static tag, `onRemove` adds a
  close affordance, `onSelected` makes the body toggle `selected`, and both
  together give a filter chip that can also be dropped. Two variants (`soft`,
  `outline`), two sizes (`sm` 24, `md` 32), and a `FossChipStyle` for one-off
  overrides.
* `FossListTile` lays out a list row: an optional leading widget, a title over
  an optional subtitle, and an optional trailing widget. Only the title is
  required and every gap collapses with its slot. Two variants: `filled` (the
  default) paints a tinted, rounded surface so a plain list reads as a stack of
  bands, and `plain` is transparent so a row inside a `FossCard` does not
  double-draw. Passing `onTap` turns the row into one target with hover,
  pressed, and keyboard activation; leaving it null keeps it inert, which is
  separate from `enabled: false`. Takes a `FossListTileStyle` for one-off
  overrides.
* `FossPagination` pages through a list: a previous control, a run of page
  numbers with an ellipsis wherever the run is cut, and a next control. It is
  controlled through `page`, `pageCount`, and `onPageChanged`, and pages are
  1-based. `siblingCount` sets how many pages sit either side of the current
  one, but it is an upper bound: the row uses the widest run the width it is
  given can hold, so it fits a phone without the caller measuring anything. That
  figure ignores `page`, so the row does not resize while the user is paging.
  Takes a `FossPaginationStyle` for one-off overrides.
* `FossTimePicker` picks a time of day from a field. The trigger is the one
  `FossDatePicker` uses, so the two line up in a form; tapping it opens hour,
  minute, and period wheels in a bottom sheet, or a centered dialog through
  `presentation`. Where the date picker commits on a tap, this one keeps a draft
  in the sheet and reports through `onChanged` only when the footer confirms,
  because where a wheel stops scrolling is not the same as a choice.
  `minuteStep` coarsens the minute column, and `use24HourFormat` drops the
  period column, following the device setting when left null. `minTime`,
  `maxTime`, and `isTimeEnabled` bound the range: a blocked time stays on the
  wheel rather than leaving a hole in it, dimmed, and the confirm action is
  disabled while the draft sits on one. Wheels are awkward without a pointer, so
  each column is a labelled adjustable that steps with the arrow keys. Values
  are the new `FossTimeOfDay`; `FossTimePickerStyle` covers one-off overrides.

### Changed

* `FossMultiCombobox` now renders its selected values as `FossChip`. The look is
  unchanged; the chip is public API, so the same pill is available outside the
  field.

### Fixed

* `FossCalendar` keyboard focus ring now follows the day's own corners. On a
  range, the ring drew a fully rounded box over the half-rounded start and end
  fills, so a focused end day showed a rounded outline with the flat fill edge
  poking out behind it. The ring now traces the fill: rounded on the outer side
  of a range end, square through the middle days.
* `FossNumberField` steppers now fill the full field height, so a stepper's
  hover fill and tap target span the button instead of a short band floating in
  the middle. The hover fill is clipped to the field's rounded corner, so it no
  longer squares off over the border.

## 0.1.1

### Added

* `FossAccordion` presents a vertical stack of collapsible sections. It is
  keyboard navigable, supports single or multiple open sections, and takes a
  `FossAccordionStyle` for one-off overrides.
* `FossCalendar` shows a single month grid with single, multiple, or range
  selection (`FossCalendar.single` / `.multiple` / `.range`), a `FossDateRange`
  value type, `minDate` / `maxDate` and `isDateEnabled` bounds, keyboard grid
  navigation, and a `FossCalendarStyle` for one-off overrides.
* `FossDatePicker` opens a `FossCalendar` in a modal dialog from a field trigger
  and shows the chosen date back in it (`FossDatePicker.single` / `.range`). It
  presents as a bottom sheet by default or a centered card via `presentation`,
  and takes a `format` callback with a built-in default (no date library), a
  `closeOnSelect` policy, controlled (`open` + `onOpenChange`) or uncontrolled
  open, keyboard open and `Escape` dismiss, `minDate` / `maxDate` /
  `isDateEnabled` / `firstDayOfWeek` passed through to the calendar, and a
  `FossDatePickerStyle` for one-off overrides.
* `FossMeter` renders a static gauge for a bounded value, themed through
  `FossMeterStyle`.
* `FossNumberField` pairs a numeric input with decrement and increment steppers,
  clamping to `[min, max]` with `step` and `largeStep`, `format` / `parse`
  callbacks, three sizes, and a `FossNumberFieldStyle` for one-off overrides.
* `FossOtpField` is a segmented one-time-code field: a row of single-character
  slots over one hidden input, with typing, backspace, arrow, and paste (or
  platform one-time-code autofill) driving a shared value. It takes a required
  `length`, controlled (`value` + `onChanged`) or uncontrolled use, an
  `onCompleted` callback, two sizes, character `validation` (numeric default),
  optional `obscure` masking, optional `groups` separators, an `error` state,
  and a `FossOtpFieldStyle` for one-off overrides.
* `FossPopover` anchors an interactive floating surface to a trigger, opening on
  a preferred `side` / `align` and flipping to stay on screen. It is controlled
  (`open` + `onOpenChange`) or uncontrolled, with a `FossPopoverController` for
  imperative open / close / toggle, an optional `modal` scrim with focus trap,
  outside-tap and `Escape` dismiss, and a `FossPopoverStyle` for one-off
  overrides.
* `FossSkeleton` is a loading placeholder that stands in for content while it
  loads: a `muted`-filled box (or `FossSkeleton.circle` for avatars) with
  superellipse corners and a shimmer that sweeps on the `skeleton` motion token
  and stops under reduced motion. Size it to the content it replaces.
* `FossText` renders a string in a type step (`FossTextSize`) at one of four
  weights (`FossTextWeight`), with an optional semantic color role
  (`FossTextColor`) that uses the `foreground` role when unset. Named
  constructors (`FossText.body` / `.label` / `.title` / `.heading` / `.display`
  / `.caption`) cover the common roles, a `TextStyle` merges over the resolved
  style for a one-off, an opt-in `header` flag marks a true document heading for
  assistive technology, and the common `Text` props pass through.
* `FossToggle` is a two-state pressable button that holds an on / off state
  (`pressed` + `onPressedChanged`, null disables). It renders a label, a
  `leading` icon, or a square icon-only control, with `standard` and `outline`
  variants, three sizes, keyboard toggle, a focus ring, and a `FossToggleStyle`
  for one-off overrides.
* `FossToggleGroup` binds a set of toggles to one selection
  (`FossToggleGroup.single` / `.multiple`), propagating `variant` and `size` to
  every `FossToggleGroupItem`. The `outline` variant joins the items into a
  segmented bar with a shared border and rounded outer ends; `standard` spaces
  them. It supports horizontal or vertical `orientation`, group and per-item
  disable, and a `FossToggleGroupStyle` for one-off overrides.

### Improved

* `FossDrawer` now fades its content at whichever scroll edge still has more to
  show, cueing that the panel body scrolls.

### Fixed

* The default type scale now renders in the bundled Geist font in consumer
  apps. The family is referenced package-qualified, so text no longer fell back
  to the platform system font.

## 0.1.0

The first stable release. `fossui` ships 21 themeable, accessible components,
themed from one source and reached through a single import. It works under
`MaterialApp`, `CupertinoApp`, or a bare `WidgetsApp`, with no `FossApp` wrapper.
This cut also lands a documentation pass and a few public API renames for naming
consistency.

### Added

* `FossSince` annotation marks the version a public API arrived in. Everything in
  this release is unannotated; the marker starts appearing on APIs added after
  `0.1.0`.

### Changed

* Toast naming now lines up with the other variant enums. `FossToastType` is
  `FossToastVariant`, its `normal` case is `neutral`, and `FossToast` takes the
  variant through `variant:` rather than `type:`.
* The accessibility label parameter is spelled `semanticLabel` throughout.
  `FossAvatar`, `FossBadge`, `FossProgress`, `FossSwitch`, and `FossTooltip` drop
  the old `semanticsLabel` spelling to match the rest of the set.
* Picker callbacks line up on `onChanged`. `FossCombobox` and `FossMultiCombobox`
  report a pick through `onChanged` (was `onSelected`), matching `FossSelect` and
  the other form fields. `FossSelect.onChanged` narrows to `ValueChanged<T>`,
  since the field has no clear action and never reported null.
* `showFossToast` returns a `FossToastHandle` instead of a bare id. Call
  `.dismiss()` or `.update()` on it to control the toast, no `BuildContext`
  needed.
* `FossMultiSelect.selectionLabel` is now `selectionLabelBuilder`, matching the
  builder-parameter convention.
* `FossCheckboxGroupScope` and `FossRadioGroupScope` are no longer part of the
  public API; they were internal plumbing, never meant to be used directly.

### Improved

* API docs carry more for every component: a per-theme preview image, links to
  the documentation site and live playground, an explicit summary of what the
  component does and does not do, sidebar grouping by category, and cross-links
  between related components. Previews also show on hover over a constructor.
* Accessibility refinements: the slider stops announcing an unchanged value once
  it reaches either bound, the drawer names its route for screen readers, and the
  disabled switch drops the forbidden cursor for the standard pointer.
* Design fidelity: title-to-description spacing now tracks each surface (tighter on
  the alert and toast, looser on the dialog and drawer), every form error caption
  shares the deeper destructive-foreground red, the select trigger padding lines up
  with the other fields, the toast enter and exit ease over a longer beat with a
  lighter rear-card tint, the tabs indicator uses a symmetric ease, the alert
  action row keeps its full gap above the text, and checkbox and radio labels are
  medium weight.

### Fixed

* A single-select combobox no longer collapses to the chosen row when reopened;
  the full option list shows again.
* Tabs seeded with an `initialValue` that names a disabled or missing tab now
  fall back to the first enabled tab instead of leaving the panel blank.
* Fields and dialogs render correctly under a theme with a zero corner radius.
* Right-to-left fixes: the multi-select combobox placeholder and the select popup
  align to the reading-direction start rather than the physical left.
* A diagonal swipe on a toast dismisses it once instead of firing its dismiss
  twice.

## 0.1.0-beta.3

A quality pass over every component: accessibility, visual fidelity, touch
targets, and golden coverage. No new components, plus one additive theming API
for one-call rebrands.

### Added

* `FossThemeData.retheme` layers a compact `FossThemeSpec` over a base theme:
  enumerated color roles, plus single seeds for radius, spacing, shadow tint, and
  font family. `FossRadii.fromBase` derives the radius scale from one value.

### Improved

* Accessibility across the set. The progress bar exposes its role and numeric
  range. Radio groups get arrow-key roving focus and a group role. The spinner
  stops under reduced motion and announces once on appear. Toasts announce
  errors assertively and hold open while pressed. Text fields expose the hint as
  an accessible hint and drop focus on an outside tap.
* Touch targets sized for the finger. A standalone checkbox and an icon-only
  button floor to a full target, while grouped rows hug their content so a stack
  keeps even spacing.
* Fidelity fixes. Softer resting shadows on the switch, tabs, tooltip, and
  slider. Corrected padding on the badge, tabs, and text field. Card content
  inherits the card foreground, and every form error caption shares one color.
* Toasts swipe to dismiss in any direction, and the drawer drags without
  rebuilding its panel. A burst of toasts now collapses into a peek pile, so the
  stack stays compact instead of filling the screen.
* The bundled font ships lighter, trimmed to the glyphs and weights the library
  renders, so it adds about half of what it did to an app.

### Fixed

* A toast queued behind the visible cap no longer expires before it is seen; its
  timer pauses until it surfaces.

## 0.1.0-beta.2

Consolidation and polish. No new components; the public API is unchanged.

### Improved

* Dialogs share one surface and route. `FossAlertDialog` composes `FossDialog`,
  and a helper presents either as a bottom sheet or a centered card.
* Select and combobox popups dismiss on scroll, stay within the viewport, and
  open on arrow-down.
* The text field and combobox share one field frame, so their border, focus
  ring, and sizing match.
* Default marks (checks, chevrons, close, status icons) render from one internal
  glyph set, for a single consistent geometry.

### Fixed

* Combobox popup no longer duplicates entries or leaves its overlay behind.

## 0.1.0-beta.1

First component release. Everything ships from a single
`import 'package:fossui/fossui.dart';`.

### Theming

* Token system as a `ThemeExtension`: `FossThemeData` with light and dark
  defaults, six token bundles (colors, typography, radii, spacing, shadows,
  motion), a `FossTheme` widget for non-Material apps, and the
  `context.fossTheme` accessor.

### Components

* Buttons and inputs: `FossButton` (with an icon-only variant), `FossTextField`,
  `FossCheckbox`, `FossRadio`, `FossSwitch`, `FossSlider`.
* Selection: `FossSelect`, `FossMultiSelect`, `FossCombobox`.
* Surfaces and overlays: `FossCard`, `FossDialog`, `FossAlertDialog`,
  `FossDrawer`, `FossTooltip`, `FossToast` with `FossToaster`.
* Feedback and display: `FossAlert`, `FossBadge`, `FossAvatar`, `FossProgress`,
  `FossSpinner`, `FossSeparator`, `FossTabs`.

## 0.0.1

### Added

* Initial package scaffold: structure, theming and component barrels, MIT
  license, and attribution NOTICE.
