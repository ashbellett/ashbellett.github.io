# Figure and callout conventions

Project pages draw their callouts, diagrams and charts to these conventions, so that a figure on one page reads like a figure on another.

## Callouts

A callout sets apart a few sentences that a reader skimming the page should still meet. There are four kinds, each an `<aside>` with a label and an icon, so colour is never the only thing that tells them apart.

| Kind | Holds | Drawn as |
| --- | --- | --- |
| Key idea | The one thing to take from a section | A blue rule down the left and a faint blue tint |
| Result | A headline finding, with its number and what it was measured over | An aqua rule and a faint aqua tint |
| Method | How something was measured or built, which a reader can skip | A hairline border all round, no tint, smaller text |
| Limitation | Where a result does not hold, or what was not tested | An orange rule and a faint orange tint |

- The label and the text are in the text colour. Only the rule and the icon take the kind's colour, because orange and aqua are below 3:1 as text on the light background.
- A callout holds at most three sentences. Anything longer is a section.
- A section has at most one key idea, and a callout does not repeat the sentence before it. The page reads in order with its callouts in place.
- Callouts do not nest and hold no headings or figures. A formula or a short list is fine.

## Diagrams and charts

- A figure is an inline SVG in `<figure class="chart">`, drawn 800 units wide, the width of the content, so a unit is a pixel on a desktop.
- On a phone a figure keeps a width of 640 pixels and scrolls sideways in its place, with its caption held still, so its text stays readable. A figure puts what a reader needs first at its left.
- Strokes come in three weights: 1 for gridlines, axes and outlines, 1.5 for connectors, arrows and reference lines, and 2 for data lines and the one box a diagram emphasises. Joins and caps are round.
- Nothing is framed: no box round the plot, the legend or the figure. A chart keeps its baseline and hairline horizontal gridlines, with no vertical gridlines on a time axis and no tick marks.
- Labels sit on the data: a series is named at the end of its line, a bar carries its value, a region is named inside it. A legend is for more than four series or labels that would collide, and then it sits above the plot with no box.
- Text in a figure is in the page's font and the text colour, in sentence case, 13 units for labels and 11.5 for secondary text. It never takes a series' colour.
- Neutral colours are the site's variables. Series take one palette in a fixed order, blue, orange then aqua, and a thing keeps its colour in every figure on a page. Colour always has a second cue: a label, a dash pattern or a marker.
- An uncertainty band is its series' colour at 20% opacity with no outline, and the caption says what interval it is.
- A reference line, such as a change point or a target, is dashed, in the secondary colour, and named on the line.
- A box is a rectangle with a corner radius of 6 and a hairline outline on the page's background. A group is a dashed hairline frame with its name at the top left. A tag is a pill.
- There is one arrowhead, a filled triangle 7 units long. Connectors run horizontally and vertically with right-angle turns and do not cross a box.
- Icons are drawn like those in `_includes/icons`: a 24-unit grid, a stroke of 2, round caps and joins, no fill, `currentColor`. An icon appears only where it says something, such as a callout's kind or a link that leaves the site.
- Every figure has `role="img"` and a title that says what it shows, and a chart's numbers are also on the page as a table.
- Every colour is a CSS variable with a light and a dark value.
