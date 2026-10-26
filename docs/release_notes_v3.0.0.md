## Log Lens v3.0.0

**New**
- **Applied-filter summary** – the status line now lists every criterion in force: keyword expression, selected levels, date range, case/regex options, and how they combine.
- **Level filter chips** – the INFO / WARN / ERROR / DEBUG colour key is now a set of toggle chips. Select one or more to show only those levels; stack traces stay attached to their ERROR line. Chips always narrow the result (AND with search/date).
- **XML support** – embedded XML (SOAP envelopes, payloads) is detected, highlighted in a muted teal, and opens in the same Raw/Prettify popup as JSON when clicked.
- **Dark / light theme** – one-click switch in the header; your choice is remembered.

**Fixed**
- Horizontal scrollbar now works and is visible: the table scrolled one *column* at a time (so the bar was effectively a full-width block). It now scrolls by pixel, with a range sized to your actual line lengths. Scrollbars are themed and high-contrast.
- Layout re-flows after maximize / restore, the search area scales with window height, and the window never opens bigger than the screen.
- Files with no timestamps: one search hit no longer drags in every following line.

SHA-256 of the installer is in the Winget manifest when you publish it.
