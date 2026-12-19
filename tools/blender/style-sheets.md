# HABLOX furniture style sheets: nine style lines

_Written 2026-12-19 for the Blender modeller. Companion to the existing Modern line (sofa, armchair, chair, dining table, coffee table, arc lamp, open shelf, rug, plant, sideboard, arch mirror). No beds or bathroom pieces. All pieces are our own designs inspired by each style, never copies of named designer pieces._

**How to read these.** Each sheet gives silhouette and proportions, materials, a palette with hex codes and two alternate recolour sets, the details that still read from the isometric camera (marked keep or drop), 3 or 4 signature pieces unique to that line, a core-piece table saying how each piece differs from the other lines, and "don't confuse with" tells. Footprints are in grid tiles (1 tile is about one armchair width). Hex codes, footprints and proportions are our own modelling choices based on the cited sources; the sources describe the styles but do not give numbers.

**Recolourable parts.** Use the role names from each palette table as the part names in Blender (Frame, Fabric, Wood, Metal, Stone, Accent, Glow, Glass) so the in-game colour picker works the same across every line.

## Quick tells: one glance per line

From the isometric camera a player must be able to tell the lines apart by silhouette and one colour cue before any detail.

| Line | Silhouette tell | Legs / base | Signature material | Accent |
|---|---|---|---|---|
| Modern (built) | Straight low boxes | Thin black metal legs | Warm wood + black metal | Neutral |
| Contemporary | Rounded, curved-plan, plush | Hidden plinth or slim brushed metal | Bouclé + travertine | Terracotta #C2603F |
| Minimalist | Flat slabs, no visible joints | Floor-touching or invisible | Matte white lacquer | Sparing ochre #B88A4A |
| Scandinavian | Light, airy, thin arms | Tapered splayed pale wood | Pale ash/oak + wool | Nordic blue #6C8CA8 |
| Japandi | Very low, wide, grounded | Thick square wood, near floor | Dark + pale wood, linen, paper | Clay #B57A5A, charcoal |
| Mid-Century Modern | Raised on legs, tapered, organic tops | Peg legs splayed, brass caps | Teak/walnut | Burnt orange #D0652B, teal #2F7F7E |
| Industrial | Heavy, raw, boxy | Black pipe and steel frames, casters | Rough wood + black steel + rivets | Brick red #9C4A32, copper |
| Bauhaus | Pure geometry, tubular frames | Chrome tube cantilevers | Chrome + black leather | Red #C8281E, yellow, blue |
| Art Deco | Stepped, fanned, symmetrical | Plinth or stepped base | Black lacquer + brass + velvet | Emerald #1F5E4B, brass |
| Traditional | Rolled arms, curves, skirted | Turned or cabriole wood legs | Mahogany + damask | Burgundy #6B1E2A, forest green |

---

## Contemporary
**In one line:** The design of "right now" (roughly 2000 to today): soft-curved, comfortable, mixed-material furniture on a neutral base with sharp contrasts. It changes with time and borrows freely from earlier styles. Modern is a fixed 1920s–60s movement, so the two are not the same.

### Silhouette and proportions
- **Height:** low to medium. The seat top sits at about 0.42 of a standard chair height, and sofa backs are low (about 0.75 tile high).
- **Mass vs air:** heavier than Modern. Seating is plush and blocky with rounded edges and sits close to the floor, either on a recessed plinth or on very short legs (leg height under 10% of the total piece height). Case goods float on slim metal bases.
- **Curves vs straight:** a mix. Plan shapes are often curved (kidney, half-moon or "pill" sofas, round and oval tables), while case goods stay rectilinear. Use 15–30% corner rounding on every box (bevel/fillet radius about 0.1 tile on seating).
- **Arms:** thick and rounded. They are 0.2–0.25 tile wide and either the same height as the back or slightly lower. Seats are deep, about 0.6 of the piece depth.
- **Footprints:** sofa 3×1.3 tiles (curved sofa 3×1.5), armchair 1×1 (often a rounded "tub" barrel), dining table 2×1 (or a 1.5 round), coffee table 1.2×1.2 round or a 1.5×0.8 oval.

### Materials
Bouclé, linen, velvet and soft leather upholstery. Warm oak or walnut with a satin finish. Stone and marble or travertine table tops, glass, and concrete. Brushed brass, brushed steel or stainless metal. The style is about mixing: each piece pairs one soft material with one hard one (bouclé + travertine, oak + brushed steel). Sources also stress sustainable materials.

### Palette
| Role | Colour name | Hex |
|---|---|---|
| Fabric (main) | Warm White Bouclé | #EEE9E1 |
| Fabric (alt) | Greige | #BFB6A8 |
| Frame / Wood | Satin Oak | #B48A60 |
| Stone | Travertine | #D9C7A8 |
| Metal | Brushed Brass | #B59A63 |
| Metal (alt) | Brushed Steel | #9DA2A6 |
| Contrast | Soft Black | #262626 |
| Accent | Terracotta Pop | #C2603F |
| Accent (alt) | Sage | #9AAA8F |

**Alt recolour sets:**
- *Graphite Night:* Fabric #4A4A4E charcoal, Frame #2B2420 smoked oak, Metal #9DA2A6 steel, Stone #E8E6E2 white marble, Accent #3E6E8E ink blue.
- *Blush Gallery:* Fabric #E8CFC4 blush, Frame #D8C3A5 bleached oak, Metal #B59A63 brass, Stone #CFCAC2 grey travertine, Accent #6B7F4E olive.

### Recognisable details
- Rounded corners on every upholstered box. **Keep** (the silhouette shows it).
- Curved plan shapes: half-moon sofa, round or oval tables. **Keep.**
- A sled or plinth base in brushed metal, a thin contrasting band under the seat. **Keep** as a 0.05-tile metal strip.
- Thick stone tops on slim metal legs. **Keep**: the strong top-versus-base contrast reads clearly.
- Channel tufting (vertical ribs) on chair backs. **Keep** if it is 3–5 large ribs modelled as geometry. Drop fine tufting.
- Bold single-colour accent pieces (one terracotta chair in a neutral room). **Keep**: this is a recolour choice.
- Bouclé texture. **Drop** the geometry; suggest it with an off-white colour and a subtle noise material.
- Contrast piping or welting. **Drop** (too thin).
- Pull handles. **Drop**: use push-to-open fronts with a 1 cm reveal line.

### Signature pieces (unique to this style)
1. **Pebble Curve Sofa.** A low sofa curved in plan like a fat crescent, with a continuous rounded back flowing into the arms and a recessed plinth. Footprint 3×1.5. Parts: Fabric, Plinth, Cushion (2 loose pillows). Why it says Contemporary: the curved plan and rounded mass on a hidden base are the clearest 2020s cues.
2. **Slab & Sphere Side Table.** A thick drum of travertine resting on a brushed-metal ball, or on a half-ball base. Footprint 0.5×0.5. Parts: Stone, Metal. Why: the two-material contrast and a sculptural, abstract form.
3. **Ribbed Tub Lounge Chair.** A round barrel chair whose back carries 5 big vertical channel ribs, set on a thin metal ring base. Footprint 1×1. Parts: Fabric, Ribs (separate recolour), Metal. Why: channel tufting plus the tub shape are trademark current cues.
4. **Gallery Floor Sculpture-Lamp.** A tall stacked column of three offset discs (stone, metal, glow) with the light in the top disc. Footprint 0.5×0.5, height 1.5. Parts: Stone, Metal, Glow. Why: sources call contemporary lighting deliberate and sculptural, not a plain utility fitting.

### Core pieces
| Piece | Shape and key cue | How it differs from other lines |
|---|---|---|
| Sofa | Deep, low, rounded box arms on a recessed plinth, 2 big seat cushions | Modern has a straight box on black metal legs; Minimalist has a single flat slab with no loose cushions; Scandinavian has tapered wooden legs and thin arms |
| Armchair | Rounded barrel or tub, no visible legs | Modern is a square chair on legs; Scandi has an open wooden frame |
| Chair | Upholstered curved shell on a slim brushed-metal sled base | Modern has a straight back and black tube legs; Scandi has a spindle or bent-wood back |
| Dining table | Oval stone top on a single sculptural pedestal or two slab legs | Modern has a rectangular wood top on 4 black legs |
| Coffee table | Round, thick travertine drum, or 2 nesting rounds | Modern is a rectangular wood-and-metal table; Minimalist is a single low white block |
| Lamp | Globe or stacked-disc sculptural floor lamp in brass | Modern has the arc lamp; Scandi has a wood stem with a fabric drum shade |
| Shelf | Closed-and-open mix: rounded-corner niches in a lacquer frame | Modern has an open metal-frame shelf; Minimalist has a flush closed wall unit |
| Rug | Organic blob-shaped rug in 2 tones | Modern uses rectangles with a border; Scandi uses stripes or pale geometric patterns |
| Plant | Sculptural plant (bird of paradise silhouette) in a matte ball pot | Modern: fiddle leaf in a cylinder pot; Scandi: trailing plant in a white pot |
| Sideboard | Long low box with fluted (vertical ribbed) doors on a metal plinth | Modern has flat doors on legs; Minimalist has handleless flush doors that touch the floor |
| Wall piece | Large round or blob mirror with a brass rim | Modern has the arch mirror; Minimalist has a single plain canvas; Scandi has a wood-frame grid of prints |

### Don't confuse with
- Modern has straight-edged boxes on black metal hairpin or tube legs with warm wood; we have **rounded, plush masses on plinths, with stone and brushed brass**.
- Modern is a historical era with a fixed look; we have **current trends: curves, bouclé, fluting and channel ribs**.
- Minimalist has as few objects as possible, flat surfaces and no texture; we have **comfort, soft volume, a bold accent colour and mixed materials**.
- Scandinavian has light wood frames on visible tapered legs; we have **hidden bases, with stone and metal as the hard material**.
- Art Deco has glossy geometry, gold inlay and fan motifs; we have **matte surfaces, brushed metals and no ornament**.

### Sources
1. https://www.1stdibs.com/blogs/the-study/?p=354864: "Contemporary vs. Modern Design: Major Differences and Examples" (1stDibs)
2. https://www.masterclass.com/articles/contemporary-interior-design-guide: "Contemporary Interior Design: 4 Contemporary Style Elements" (MasterClass)
3. https://www.chairish.com/blog/sc-contemporary-interior-design-guide/: "Contemporary Interior Design Guide: Style & Tips" (Chairish)

## Minimalist
**In one line:** "Less but better" reduced to pure volumes: few pieces, flat planes, monochrome calm. It has roots in Japanese Zen and Scandinavian simplicity, became a movement with 1960s Minimal art (Judd, Andre, Flavin), and was defined in architecture and interiors in the 1990s (John Pawson, Christian Liaigre).

### Silhouette and proportions
- **Height:** low. Seating, tables and storage all hug the floor (sofa back about 0.6 tile high, coffee table about 0.25).
- **Mass vs air:** pieces are read as **solid platonic blocks**: rectangles, cubes and thin slabs. There are two ways to model them, so pick one per piece: (a) a plinth that touches the floor, or (b) a floating effect on a recessed shadow base. Thin legs, where used, are square section and flush with the corners.
- **Curves vs straight:** about 90% straight. Corners are crisp, with a minimal bevel of 0.01–0.02 tile just to catch light. A single curve, such as a cylinder side table, is the "one feature".
- **Arms:** sofa arms are the same thickness as the back (0.15 tile), or there are no arms at all (a daybed or bench).
- **Seat depth:** deep and flat, with one continuous seat cushion and no loose throw cushions.
- **Footprints:** sofa 3×1.2, armchair 1×1 (a cube), dining table 2×1 (an all-slab table), coffee table 1.5×0.75 (a low block). Leave a 1–2 tile gap between groups, because empty space is part of the style.

### Materials
Pale or dark oiled wood (oak, or dark-stained wood in the Liaigre style), white linen upholstery, matte lacquer, concrete, honed stone and plaster. Sources prefer natural materials over imitations, with quality of construction over decoration. Metal is rare and only appears as a hidden structure or matte black hairlines.

### Palette
| Role | Colour name | Hex |
|---|---|---|
| Body / Lacquer | Gallery White | #F2F0EB |
| Fabric | Ivory Linen | #E6E0D4 |
| Wood | Bleached Oak | #D6C3A3 |
| Wood (dark) | Warm Charcoal Oak | #4A3F37 |
| Stone | Honed Concrete | #A9A59E |
| Shadow / Base | Recess Black | #1C1C1C |
| Accent | Muted Ochre | #B88A4A |
| Accent (alt) | Deep Moss | #4F5B45 |

**Alt recolour sets:**
- *Monolith Dark:* Body #2E2C2A, Fabric #5A554F taupe-grey, Wood #4A3F37, Stone #6E6A64, Accent #D8D2C6 bone.
- *Sand & Plaster:* Body #E3D7C3 plaster, Fabric #CDBFA8 sand, Wood #B89A72 natural oak, Stone #C9BBA4 limestone, Accent #8C4A3A clay plum.

### Recognisable details
- A recessed plinth or shadow gap under case goods, so the piece looks like it floats. **Keep**: model it as a 0.05-tile black inset base.
- Handleless flush doors with fine reveal lines. **Keep** the lines only on big fronts (a 1–2 cm dark groove). Drop them on small pieces.
- Single-slab construction (the top and legs are one thickness, like a folded plane). **Keep**: very readable.
- Monochrome tone-on-tone (furniture the same colour as the floor or wall). **Keep** as a recolour preset.
- Open space around each piece. **Keep**: this is a layout rule, so place pieces with gaps.
- Square-section legs set at the corners. **Keep** at 0.06 tile or thicker.
- Fine stitching, piping or upholstery buttons. **Drop** (and they are off-style anyway).
- Wood grain direction. **Drop**: use a flat colour with a faint texture.

### Signature pieces (unique to this style)
1. **Monolith Bench.** One solid rectangular block, 2×0.5 tiles at seat height, with a single deep shadow slot cut along its length. It is used as seating or as a display. Parts: Body, Slot (shadow). Why: it is a piece of sculpture that is also furniture, a nod to Judd-style boxes but our own proportions.
2. **Folded Plane Desk / Console.** One slab of constant thickness, folded into a shape like an upside-down U: a top plus two full-height side panels. Footprint 1.5×0.5. Parts: Body, Inner (the inner face can be recoloured). Why: the whole object is a single gesture with no joinery visible.
3. **Floor Cushion Platform.** A low wood platform (0.15 tall) with one flat linen pad on top, used as lounge seating. Footprint 2×2. Parts: Wood, Fabric. Why: Zen-root low living, with almost no furniture.
4. **Light Slot Wall Panel.** A plaster-coloured flat panel with a horizontal glowing slit. Footprint 2 wide on the wall. Parts: Panel, Glow. Why: hidden lighting and light treated as material, a nod to Flavin's light pieces without copying them.

### Core pieces
| Piece | Shape and key cue | How it differs from other lines |
|---|---|---|
| Sofa | A single block: one seat cushion, back and arms at the same thickness, on a recessed plinth | Contemporary is rounded and plush; Modern sits on visible black legs; Scandi has wood legs and loose throw cushions |
| Armchair | A cube with the seat cut in | Every other line has open legs or curves |
| Chair | A thin slab chair: straight back, square legs, all one colour | Modern has a two-material chair (wood and metal); Scandi has spindles and bent wood |
| Dining table | A thick slab top on 2 slab legs (panel ends) | Modern has 4 metal legs; Contemporary has a pedestal and stone |
| Coffee table | A low, solid rectangular block with no legs | Contemporary has a round travertine drum; Scandi has an oval on tapered legs |
| Lamp | A plain cylinder or rectangular light column standing on the floor, or a tiny cube table lamp | Modern has the arc; Contemporary has a sculptural stack; Scandi has a fabric shade on a wood stem |
| Shelf | A flush closed wall cabinet with 1 open niche | Modern has open metal frame shelving with lots of display |
| Rug | A solid single-tone rectangle, with no border | Every other line uses patterns or borders |
| Plant | A single sculptural branch or one tall snake plant in a concrete cube pot | Others use fuller leafy plants |
| Sideboard | A long, low, handleless box with a shadow plinth and 3 reveal lines | Contemporary has fluted doors; Modern has visible legs and pulls |
| Wall piece | A single large plain canvas in one colour, or a light slot | Modern has the arch mirror; Scandi has a gallery grid |

### Don't confuse with
- Modern has visible structure (legs, frames, wood next to black metal); we **hide the structure: blocks, plinths and slabs in one material and one colour**.
- Contemporary has curves, bouclé, stone and brass, and a bold accent piece; we have **straight planes, a flat finish and accents only as one muted tone**.
- Scandinavian is minimal but cosy, with pale wood on tapered legs, throws and textiles; we **leave out textiles and visible legs**.
- Japandi has low wood, rattan, ceramics and handmade texture; we have **smooth, untextured surfaces and no woven materials**.
- Minimalist rooms have fewer objects, so the piece count itself is a tell: **keep the signature line small**.

### Sources
1. https://livingetc.com/features/minimalism-in-interior-design: "Minimalist Interior Design — Behind the Pared-Back Philosophy" (Livingetc)
2. https://www.livingetc.com/us/ideas/what-furniture-does-a-minimalist-need: "What furniture does a minimalist need? Designers perfect this look" (Livingetc)
3. https://www.castlery.com/us/blog/minimalist-interior-design: "A Professional's Guide to Minimalist Interior Design" (Castlery)

## Scandinavian
**In one line:** Light, warm, functional Nordic design (Denmark, Sweden, Norway and Finland). It grew in the 1930s alongside Bauhaus functionalism ("funkis", the 1930 Stockholm Exhibition), was named "Scandinavian design" by the 1954–57 North American touring show, and is built on "democratic design" (beautiful, affordable everyday things) and hygge (cosiness).

### Silhouette and proportions
- **Height:** low to medium. The chair back is often curved and rises about 0.9 tile; the sofa back is about 0.7.
- **Mass vs air:** **airy**. Everything stands on visible, tapered, slightly splayed round wooden legs. The legs make up 20–25% of the piece height (taller than Modern's legs) and are angled outward about 8°.
- **Curves vs straight:** soft. Rectangular plans with generously rounded corners. There are bent-wood curves in chair backs and armrests, and oval or rounded-rectangle tabletops.
- **Arms:** thin wooden rails (0.06 tile) or slim upholstered arms. Many chairs are open-frame with the cushions sitting inside the wood frame.
- **Seat depth:** medium, upright and practical.
- **Footprints:** sofa 2.5×1 (more compact than Modern), armchair 1×1 (an open wood frame), dining table 2×1 rounded rectangle, or a 1.3 round, coffee table 1.3×0.8 oval.

### Materials
Light woods: birch (the favourite), ash, beech, pale oak, with teak in vintage pieces. Steam-bent plywood. Solid-colour wool, felt, linen, bouclé and tweed. Sheepskin throws. Woven paper cord seats. White-painted wood. A little chrome or white enamel on lamps. Stone and houseplants appear as accessories.

### Palette
| Role | Colour name | Hex |
|---|---|---|
| Wood | Birch | #E3CFA8 |
| Wood (alt) | Pale Oak | #CFAE80 |
| Painted / Body | Snow White | #F7F5F0 |
| Fabric | Oat Wool | #DCD3C3 |
| Fabric (alt) | Fog Grey | #B8BCBD |
| Textile soft | Sheepskin Cream | #F1EBDD |
| Accent | Nordic Blue | #6C8CA8 |
| Accent (alt) | Mustard | #D8A93C |
| Metal / Contrast | Iron Black | #2A2A2A |

**Alt recolour sets:**
- *Vintage Teak:* Wood #9A5B32 teak, Fabric #5E6B4A moss wool, Body #EDE6D8, Accent #C0582E burnt orange, Metal #B8B8B8 chrome.
- *Winter Fjord:* Wood #EAD9B8 ash, Fabric #8A9AA6 slate blue, Body #FFFFFF, Accent #A33A3A lingonberry red, Metal #2A2A2A.

### Recognisable details
- Round tapered legs, splayed outward. **Keep**: they are the number one tell, so make them 0.06 tile at the top and taper to 0.035.
- Rounded corners on tabletops and cabinets. **Keep.**
- Open-frame armchairs (wooden frame with loose cushions). **Keep**: the gap between frame and cushion reads well.
- A curved bent-wood back rail on dining chairs. **Keep** as one thick band.
- Spindle backs (vertical sticks). **Keep** only with 4–5 thick spindles. Drop thin ones.
- Finger-pull cut-outs or round wooden knob handles. **Keep** knobs at 0.08 tile or larger; drop small finger-cut grooves.
- A throw blanket or sheepskin draped over the chair. **Keep** as a simple draped slab in its own recolour slot.
- Paper-cord woven seats. **Drop** the weave, keep a flat beige seat.
- Finger joints and dovetails. **Drop.**
- Fine stripes or geometric textiles. Use them only on rugs and keep stripes to 0.1 tile or wider.

### Signature pieces (unique to this style)
1. **Fjord Open-Frame Lounge Chair.** A low birch frame with sled-like rounded arms, two loose rectangular cushions inside, and a sheepskin throw on one arm. Footprint 1×1. Parts: Wood, Fabric, Throw. Why: open wooden frames plus hygge textile are the core Scandi image. The angled wood frame recalls classic Danish lounge chairs without copying any of them.
2. **Hygge Window Bench.** A long, low birch bench with 2 open storage cubbies underneath (holding wicker baskets), a flat wool pad on top and 2 cushions. Footprint 2×0.6. Parts: Wood, Fabric, Baskets, Cushion. Why: multipurpose seating with hidden storage is a sourced Scandi trait.
3. **Nesting Trio Tables.** Three small round tables of decreasing size on splayed legs, slid partly under each other. Footprint 1×1. Parts: Wood, Top (white or coloured lacquer). Why: nesting tables are named directly as a Scandi furniture type in our sources.
4. **Candle Ledge Shelf.** A wall shelf of 2 rounded birch ledges hung on leather straps, holding 3 pillar candles with a small glow. Footprint 1.5 wide on the wall. Parts: Wood, Strap, Candles, Glow. Why: candlelight is shorthand for hygge, and the strap hanger is a cosy handmade cue.

### Core pieces
| Piece | Shape and key cue | How it differs from other lines |
|---|---|---|
| Sofa | Compact, with slim upholstered arms, on 4 splayed tapered wood legs; a throw blanket over the arm | Modern has black metal legs and a longer, lower body; Contemporary sits on a plinth with rounded masses |
| Armchair | An open wood frame with loose cushions and wooden armrests | Contemporary uses an upholstered tub; Modern uses a fully upholstered box |
| Chair | A curved bent-wood back rail, or 4–5 spindles; solid wood seat; splayed legs | Modern has a straight back on metal legs; Minimalist has a slab |
| Dining table | Rounded-rectangle or round birch top on 4 splayed tapered legs | Modern uses a sharper rectangle on metal legs; Contemporary uses stone |
| Coffee table | An oval birch top on splayed legs, with a lower shelf | Minimalist uses a solid block; Contemporary uses a stone drum |
| Lamp | A thin wood stem with a white fabric drum shade or a layered pendant-style shade on a tripod base | Modern has the black arc; Contemporary has a sculptural brass piece |
| Shelf | An open birch ladder or a wall shelf with rounded ends and visible uprights | Modern has an open black metal frame; Minimalist has a closed wall unit |
| Rug | Cream with wide stripes or a simple diamond grid, plus a sheepskin variant | Modern uses solid rugs with a border; Contemporary uses an organic blob shape |
| Plant | A trailing pothos in a white pot on a wooden stand, or a small olive tree | Minimalist has a single branch; Modern has a fiddle leaf |
| Sideboard | Birch body with white doors, round knobs and splayed legs | Minimalist is handleless with no legs; Contemporary has fluted doors |
| Wall piece | A grid of 4 framed prints in thin birch frames, or a round mirror on a leather strap | Modern has the arch mirror; Minimalist has a single plain panel |

### Don't confuse with
- Japandi has darker woods, a lower and heavier stance, rattan, ceramics and earth tones (terracotta, charcoal) with stronger contrast; we have **pale birch, airy splayed legs, white and soft blue, and cosy wool throws**.
- Mid-Century Modern has rich teak or walnut, hairpin and dowel legs and saturated retro colours; we have **pale wood and muted colours, with teak only as an alt recolour**.
- Modern has black metal with warm wood and sharp boxes; we have **all-wood structure and rounded corners**.
- Minimalist has hidden bases and no textiles; we have **visible legs, layered textiles and candles**.
- Contemporary has stone and brass, plinth bases and big curves; we have **plain wood with modest curves**.

### Sources
1. https://www.chairish.com/blog/what-is-scandinavian-furniture/: "What is Scandinavian Furniture?" (Chairish)
2. https://www.smashingmagazine.com/2011/06/13/the-story-of-scandinavian-design-combining-function-and-aesthetics/: "The Story Of Scandinavian Design: Combining Function and Aesthetics" (Smashing Magazine)
3. https://bobvila.com/articles/what-is-scandinavian-design: "7 Important Things to Know About Scandinavian Design" (Bob Vila)
4. https://2modern.com/blogs/trend-report/difference-scandinavian-japandi-design: "Scandinavian Design vs. Japandi Design, What's The Difference?" (2Modern)


---

## Japandi
**In one line:** A calm hybrid of Japanese wabi-sabi (honest, imperfect natural materials) and Scandinavian hygge (warmth, function). Named as a trend in the late 2010s, with roots in a long Japan–Denmark design exchange. Furniture is low to the floor, made of solid wood, in muted earth tones, with no decoration.

### Silhouette and proportions
- **Height: LOW.** It is the lowest line in the catalogue. Sofa back top ~0.65 of Modern's. Seats sit close to the floor (seat height ~0.35 of a standing figure's hip vs ~0.45 for Modern). Coffee tables are almost floor tables (~0.25 tile high).
- **Mass vs air:** heavy, grounded bases. Many pieces sit on a solid plinth or on short square block legs. Leg height is at most 15% of total piece height, so very little floor shows underneath. This is the opposite of Mid-Century.
- **Lines:** mostly straight and rectangular, softened by a few soft curves: rounded box corners (bevel radius ~0.08 tile), one round element per room (round mirror, round paper lamp, round rug).
- **Arms:** wide flat wooden slab arms, ~0.18 tile thick, flush with the backrest top or lower. Arm tops are usable as a shelf.
- **Seat depth:** deep (~0.9 tile on sofas). Cushions are thin, flat and loose, sitting on a wooden frame rather than wrapping it.
- **Footprints:** sofa 3×1.2 tiles; armchair 1×1.1; chair 0.6×0.6; dining table 2.5×1.2 (low, used with floor cushions OR chairs); coffee table 1.5×1; sideboard 2.5×0.6, low (≤0.6 tile tall); rug 3×2.

### Materials
Light to mid oak, ash and walnut with a matte oiled finish. Charred black wood (shou sugi ban) is used as the dark accent. Also rattan/cane, bamboo, linen and boucle upholstery, wool, paper (lamp shades), unglazed stone and ceramic, clay/plaster. No plastic, chrome or gloss. In game: matte everything (low specular), a subtle wood-grain texture on Frame parts only, a nubby fabric normal or tile texture on Fabric.

### Palette
| Role | Colour name | Hex |
|---|---|---|
| Frame (wood) | Oiled Oak | #C29A6B |
| Frame alt / dark wood | Smoked Walnut | #5E4433 |
| Fabric | Oat Linen | #DCD2C0 |
| Fabric secondary | Mushroom | #A89A8A |
| Accent (dark) | Sumi Charcoal | #2B2926 |
| Accent (earth) | Clay | #B57A5A |
| Accent (green) | Moss Sage | #8C9479 |
| Stone/Ceramic | Rice Paper | #EFEAE0 |

**Alternate sets**
- *Kuro (dark):* Frame #3A2E26 charred oak, Fabric #8D857A stone grey, Accent #C9B79C sand, Ceramic #D8D2C6.
- *Sakura dusk:* Frame #D6B892 pale ash, Fabric #E6D6CC blush linen, Accent #9C6B5E dusty plum-clay, Ceramic #F3EEE6.

### Recognisable details
- Plinth bases or short square block legs set in from the corners: **keep**
- Slatted wood panels (sofa backs, cabinet fronts, screen walls), 5–9 slats with clear gaps: **keep**. This is the strongest cue at a distance.
- Paper lantern shades (sphere or cylinder) in a pale tone: **keep**
- Round frames and circles contrasting with rectangles: **keep**
- Cane-webbing door panels as a flat texture patch: **keep** (texture only)
- Recessed finger-pull grooves instead of handles: **keep** as a single dark line across the front
- Exposed joinery (box joints, wedge tenons): **drop** (too small)
- Raw edge / live-edge timber: **drop** as geometry; at most a slightly wavy front edge on one table
- Fabric piping or tufting: **never**. Japandi has none.

### Signature pieces (unique to this style)
1. **Kumo Floor Lounger.** A sofa-depth platform 2×1.5 tiles, ~0.3 tile tall: a slatted oak base, a flat cushion and two loose bolster cushions. Parts: Frame, Fabric, Accent (bolsters). It says Japandi because floor living plus a wooden frame with a loose cushion is the essence of the style.
2. **Shoji Room Screen.** A 3-panel folding divider 1.5 tiles wide, 1.6 tiles tall: a thin wooden grid with pale translucent panels. Parts: Frame, Paper (semi-transparent), Accent (base feet). It is our own grid pattern: 2 columns × 4 rows per panel. It shows the Japanese lattice in one readable shape.
3. **Tsubo Vase Trio.** A 0.6×0.4 tile cluster of three wide-bellied matte ceramic pots of different heights, one with a single bare branch. Parts: Ceramic A, Ceramic B, Branch. It reads as wabi-sabi imperfection: each pot is slightly asymmetric.
4. **Tatami Tea Table Set.** A square low table, 1×1 tile, 0.25 tall, with a charcoal top inset in an oak frame and two flat square floor cushions. Parts: Frame, Top, Fabric. It is the low-seating ritual piece that no other line has.

### Core pieces
| Piece | Shape and key cue | How it differs from other lines |
|---|---|---|
| Sofa | Low box on a slatted oak plinth; flat slab arms; 3 loose flat seat cushions plus 2 back cushions | Lower and boxier than Modern; wood frame visible all round; no visible legs (Modern and Mid-Century have legs) |
| Armchair | Wooden frame chair with wide flat arms and a sling or loose-cushion seat; slightly reclined back | Frame-and-cushion construction, not upholstered all over (Modern); no tapered splayed legs (Mid-Century) |
| Chair | Oak chair with a curved horizontal back rail, woven seat panel and square straight legs | Woven seat texture plus one curved rail; Scandinavian uses spindles and Modern uses a moulded shell |
| Dining table | Thick oak top (~0.12 tile) on two solid slab end-supports joined by a low stretcher | Slab ends instead of 4 legs; lower than every other line |
| Coffee table | Low rounded-rectangle top on a recessed plinth, with an open shelf below | Nearly floor height; solid base, so no floor shows underneath |
| Lamp | Paper lantern on a thin wooden stem, or a floor sphere lantern resting on the floor | Glowing pale sphere vs Modern's black metal arc |
| Shelf | Low wide shelving unit, 2 tiers, with slatted sides | Horizontal and low (Modern's open shelf is tall and black-metal) |
| Rug | Flat-weave in oat with a single charcoal border stripe, or a round jute rug | Plain and textural; no geometric pattern (MCM) and no fringe |
| Plant | Bonsai-like small tree in a wide clay bowl, or a single branch in a vase | Sculptural and sparse vs Modern's leafy potted plant |
| Sideboard | Long low cabinet; slatted or cane sliding doors; finger-groove pulls; plinth base | Sliding doors, no hardware, sits on the floor |
| Wall piece | Round mirror in a thin oak ring, or a vertical ink-brush scroll | Circle or scroll; Modern uses an arch mirror |

### Don't confuse with
- **Scandinavian** has light blonde wood, white walls, brighter colour pops, cosy knits and raised splayed legs. **We have** lower, plinth-based pieces, darker wood mixed with charcoal, muted earth tones and a sparser, more formal calm.
- **Minimalist** is cold and stark (white, grey, gloss, hidden everything). **We have** visible natural texture (grain, weave, paper) and warmth.
- **Modern** has black metal frames, raised legs and an arc lamp. **We have** almost no metal; wood carries the structure and the lamps are paper.
- **Mid-Century** has tapered splayed legs, bright accents and furniture lifted off the floor. **We have** grounded pieces, straight block feet and zero saturated colour.
- **Boho** layers patterns, macramé and many plants. **We have** one plant and one textile per area, with negative space as a feature.

### Sources
1. What Is Japandi Style? A Guide to This Organic, Minimalist Design (Apartment Therapy): https://www.apartmenttherapy.com/what-is-japandi-37497332
2. What are the rules for Japandi design? 7 key elements to this timeless style (Homes & Gardens): https://www.homesandgardens.com/uk/interior-design/japandi-design-rules
3. Japandi style in interior design explained, plus how to style this minimalist look (Livingetc): https://www.livingetc.com/us/features/japandi-style

## Mid-Century Modern
**In one line:** Optimistic post-war American and Scandinavian modernism (~1945–1969). Organic and sculptural forms in warm teak and walnut, new materials (moulded plywood, fibreglass, hairpin steel) and confident accent colours.

### Silhouette and proportions
- **Height: LOW–MEDIUM.** The furniture is long and low, lifted on legs. Sofa back top ~0.85 of Modern's.
- **Mass vs air:** a lot of air. Pieces float. Legs are ~30–40% of total piece height on sofas, sideboards and armchairs, so a clear strip of floor shows underneath everything. This is the single most important silhouette rule.
- **Legs:** round tapered dowels, thick at the top (~0.08 tile) and thin at the foot (~0.04), **splayed outward ~10–12°**. Alternatives: hairpin steel rods and a single central pedestal.
- **Lines:** a mix of straight horizontal bodies with organic curves: boomerang and kidney table tops, rounded shell seats, softly radiused corners.
- **Arms:** thin, either slim wooden arm rails floating free of the cushion or very slim upholstered arms (~0.12 tile). Many chairs are armless.
- **Seat depth:** medium (~0.75 tile on sofas). Cushions are firm and tight with crisp edges, sometimes with a row of buttons on the back.
- **Footprints:** sofa 3×1 tiles; armchair 1×1; chair 0.6×0.6; dining table 2×1 (or 1.4 tile round tulip); coffee table 1.6×0.9 (kidney); sideboard 2.5×0.6, about 0.75 tile tall including legs; rug 3×2.

### Materials
Teak and walnut (warm orange-brown, slight satin sheen), moulded plywood, fibreglass and early plastic shells, tubular or rod steel (hairpin), brass caps and pulls, marble tops on metal bases, tight wool upholstery, vinyl/leather. In game: satin wood (a little specular), glossy plastic on shell chairs, brass as a small bright metal.

### Palette
| Role | Colour name | Hex |
|---|---|---|
| Wood | Teak | #9A5B2E |
| Wood alt | Walnut | #6B4428 |
| Fabric | Mustard | #D4A12A |
| Fabric alt | Olive Avocado | #7D8A3A |
| Accent | Burnt Orange | #D0652B |
| Accent cool | Atomic Teal | #2F7F7E |
| Metal | Brass | #C9A24A |
| Neutral | Cream Shell | #EFE6D2 |
| Dark | Charcoal Tweed | #3B3A38 |

**Alternate sets**
- *Sky & Cherry (space-age):* Wood #C08A5A light teak, Fabric #6FA8C8 sky blue, Accent #C8372D cherry red, Shell #F4F0E6.
- *Lounge noir:* Wood #4A2F1F rosewood, Fabric #2E3B4E midnight, Accent #B88B3E ochre, Metal #8C8C88 brushed steel.

### Recognisable details
- Splayed tapered peg legs with a visible gap under the body: **keep (essential)**
- Brass leg caps (ferrules): **keep** as a coloured bottom 15% of each leg; it reads as a tiny highlight
- Hairpin legs: **keep** on 1–2 pieces as 2 thin V-rods per leg
- Kidney, boomerang and surfboard table tops: **keep**
- Sideboard fronts with alternating coloured doors or a geometric relief panel: **keep**
- Long horizontal recessed pulls or a cut-out finger hole: **keep** as a dark oval or line
- Starburst / atomic motifs: **keep** on wall pieces and rugs
- Single row of back buttons: **borderline**; use 3–5 bigger dots or drop
- Wood-veneer grain direction and dovetails: **drop**

### Signature pieces (unique to this style)
1. **Orbit Sunburst Clock.** A wall piece 1 tile wide: a central disc with 12 radiating rods ending in balls. Parts: Centre, Rays, Ray Tips. It is the clearest period icon and reads instantly at small size. It is our own design, not a copy of a specific named clock.
2. **Boomerang Bar Cart.** 1×0.5 tile: two boomerang-shaped teak shelves on a brass tube frame with two wheels. Parts: Wood, Metal, Wheels. Cocktail-hour culture plus the boomerang shape.
3. **Pod Lounge Chair.** 1×1.1 tile: a rounded shell (a deep bowl, open at the front) on a 4-star swivel base, with a seat cushion. Parts: Shell, Fabric, Base. It is inspired by space-age egg/pod chairs (reference cue only). Ours is a low, open, wide bowl without wings and with a visible seam band. Organic plus new materials.
4. **Long-Legged Credenza with Turntable.** 3×0.6 tile: a long low cabinet on splayed legs, the left third an open record nook, a flat turntable on top. Parts: Wood, Door Panels (2 alternating colours), Legs, Accent. The hi-fi console was the living-room centrepiece of the era.

### Core pieces
| Piece | Shape and key cue | How it differs from other lines |
|---|---|---|
| Sofa | Long straight body with thin track arms, tight seat cushions and a slim back on 6 splayed tapered wooden legs | Wooden splayed legs and a floor gap vs Modern's low block/black metal base; saturated fabric |
| Armchair | Open-arm lounge chair: wooden arm rails floating beside the cushion, angled back | Visible wood frame plus a reclined angle; Modern is a solid upholstered cube |
| Chair | Moulded one-piece shell seat (rounded) on wooden dowel legs or a wire base | A curved shell vs the flat seat/back of other lines |
| Dining table | Round or oval top on a single flared pedestal, or a rectangle on 4 splayed legs | Pedestal tulip-like flare or splay; Japandi uses slab ends and Industrial uses pipe trestles |
| Coffee table | Kidney/surfboard teak top on 3–4 splayed legs | Organic outline; every other line uses a rectangle or circle |
| Lamp | Tripod floor lamp: 3 splayed wood legs and a drum or cone shade; or a cone shade on a brass stem | Tripod plus cone vs Modern's arc and Japandi's paper lantern |
| Shelf | Wall-hung ladder shelving: 2 slim side rails and 3–4 teak shelves plus one small cabinet box | Asymmetric mix of shelf and box; floats on the wall |
| Rug | Rectangular rug with big atomic/geometric shapes (circles, diamonds) in 3 colours | Bold graphics vs Japandi's plain weave and Industrial's faded vintage |
| Plant | Snake plant or fiddle-leaf in a tapered planter on a short tripod stand | Planter on legs; repeats the splay motif |
| Sideboard | Long low teak credenza on tapered legs; sliding doors in 2 tones; cut-out pulls | Raised high on legs vs Japandi's plinth; more colour than Modern |
| Wall piece | Sunburst mirror or clock | Radiating rays vs Modern's plain arch mirror |

### Don't confuse with
- **Modern** (our line) has black metal, neutral greys, blocky low bases and an arc lamp. **We have** warm orange-brown teak, splayed tapered wooden legs, organic curves and one saturated accent colour per piece.
- **Scandinavian** has pale birch/ash, white and light grey, spindle chairs and cosy textures. **We have** darker, redder teak/walnut, bolder colour and sculptural shells and kidney shapes.
- **Japandi** is grounded on plinths with muted earth tones. **We have** pieces lifted on legs with clear floor showing, plus mustard/teal/orange.
- **Retro/70s** has shag, chunky round foam, orange-brown everything and chrome. **We have** slimmer, crisper lines, thin legs and restrained colour on a wood base.
- **Contemporary** has current trends: curved boucle and mixed metals. **We have** period-specific cues (tapered pegs, sunbursts, shell seats).

### Sources
1. What Makes a Piece of Furniture Mid-Century Modern? (Chairish Blog): https://www.chairish.com/blog/what-makes-a-piece-of-furniture-mid-century-modern
2. An In-Depth Look at the Mid-Century Modern Home (Herman Miller Store): https://store.hermanmiller.com/features-buying-guides-mid-century-modern-home-furniture-guide.html
3. Midcentury Modern Style: History, Characteristics, Key Figures & Design (Hunker): https://www.hunker.com/13719421/everything-you-need-to-know-about-midcentury-style

## Industrial
**In one line:** Loft and warehouse aesthetic drawn from 19th–early 20th century factories, popularised by converted lofts (mid-century New York onward, mainstream in the 2000s). Raw steel, reclaimed wood, worn leather and exposed structure, with function on show.

### Silhouette and proportions
- **Height: MEDIUM–TALL.** Shelving and lamps go tall (shelves 1.8–2 tiles, bar stools at counter height). Sofas are medium-low and heavy.
- **Mass vs air:** a mix of chunky slab tops with open, see-through metal frames. Shelves and tables are skeletal (frame plus planks), so air shows through. Sofas are heavy and solid.
- **Lines:** strictly straight and rectilinear. Right angles, square tube or round pipe frames, X-braces. Curves only on round pipe fittings, wheels and dome lamp shades.
- **Legs:** metal, either square tube (~0.06 tile), round pipe with chunky joint knuckles, or trestle/A-frame ends. Leg height on tables ~70% of total. Sofas sit on short metal feet or a metal frame base.
- **Arms:** thick rolled or square leather arms (~0.25 tile) on the sofa; open metal frame arms on chairs.
- **Seat depth:** deep (~0.9 tile). Cushions look slumped and worn.
- **Footprints:** sofa 3×1.1 tiles; armchair 1.1×1; chair/stool 0.5×0.5; dining table 2.5×1.1 (trestle); coffee table 1.5×0.9 on wheels; shelf 1.6×0.5, 2 tiles tall; sideboard 2×0.6; rug 3×2.

### Materials
Black and raw steel, cast iron, galvanised or pipe fittings, patinated copper/brass, reclaimed and distressed planks (visible board gaps, knots), cognac/brown worn leather, canvas, wool, concrete, brick, wire mesh, bare filament bulbs, metal dome and cage shades. In game: rough low-sheen metal with lighter edge wear, a plank texture with board-line grooves, slight leather sheen.

### Palette
| Role | Colour name | Hex |
|---|---|---|
| Metal | Blackened Steel | #2A2A2C |
| Metal alt | Gunmetal | #55585C |
| Wood | Reclaimed Pine | #8A6342 |
| Wood dark | Weathered Oak | #5A4535 |
| Fabric/Leather | Cognac Leather | #8E4A24 |
| Fabric alt | Canvas Grey | #8F8A80 |
| Accent | Brick Red | #9C4A32 |
| Accent | Copper | #B87333 |
| Neutral | Concrete | #B5B2AC |

**Alternate sets**
- *Workshop yellow:* Metal #3A3D40, Wood #9B7B57, Fabric #4B4F45 army canvas, Accent #D9A520 safety yellow.
- *Navy foundry:* Metal #6E7275 galvanised, Wood #3E2E22 dark walnut stain, Fabric #2F3A4C navy, Accent #C49A5B aged brass.

### Recognisable details
- Black pipe frames with oversized elbow/T joint knuckles: **keep** (make the joints ~1.4× pipe width)
- Visible plank tops (3–5 boards with groove lines): **keep**
- Caster wheels / large iron cart wheels: **keep** (2 big wheels on a coffee table read clearly)
- X-braces and cross-bars between legs: **keep**
- Metal dome shades and bare bulbs (with a glow): **keep**
- Wire-cage bulb guards: **keep** as a few thick bars, not fine mesh
- Mesh/perforated metal panels: **keep** as a texture only
- Rivets and bolt heads: **mostly drop**; at most 4 oversized rivets on corner plates
- Number stencils on crates/lockers: **keep** as a single large digit decal
- Tufted Chesterfield buttons: **drop** (too fine, and it pushes toward Traditional)

### Signature pieces (unique to this style)
1. **Foundry Cart Table.** A coffee table, 1.5×0.9 tile: a thick plank top on a steel frame with 2 large spoked iron wheels at one end and 2 short legs at the other. Parts: Wood, Metal, Wheels. The factory cart turned into furniture is the clearest repurposing cue.
2. **Locker Bank Cabinet.** 1.5×0.5 tile, 1.8 tall: 3 tall metal lockers with vent slots near the top, a stencilled number on each door and a bar handle. Parts: Body, Doors, Accent (numbers/handles). Repurposed workplace storage; it replaces a wardrobe and reads well from above.
3. **Pulley Pendant Lamp.** A ceiling/stand piece: a dome metal shade hanging from a visible wheel pulley and a counterweight on a cable. Parts: Shade, Metal, Bulb (emissive). It shows its mechanics, which is the style in a nutshell.
4. **Crank Height Bar Table.** 1.2×0.6 tile counter-height table: a plank top on a single cast-iron central column with a large hand crank wheel on the side, and 2 backless pipe stools. Parts: Wood, Metal, Seat. Machine-age hardware and bar seating.

### Core pieces
| Piece | Shape and key cue | How it differs from other lines |
|---|---|---|
| Sofa | Deep cognac leather sofa with thick square arms and slumped cushions on a black steel frame base | Worn leather plus a metal base; heavier and browner than Modern's neutral fabric |
| Armchair | Leather sling or cushion seat inside an open square steel frame | The frame is the look; Modern hides the frame in upholstery |
| Chair | Metal café/factory chair: steel seat with a curved back panel, or a wood seat on pipe legs | All-metal or metal-dominant; Japandi/MCM chairs are wood |
| Dining table | Thick plank top (visible boards) on X-trestle or pipe-leg ends | Board gaps plus X-brace vs Japandi's slab ends and MCM's tulip pedestal |
| Coffee table | Cart table on iron wheels (see signature) or a plank-and-steel box | Wheels; no other line has them |
| Lamp | Tripod floor lamp in black metal with a dome or cage shade and a visible bulb | Exposed bulb plus cage; Modern's arc lamp has a closed shade |
| Shelf | Tall pipe-frame shelving: 4 plank shelves between black pipes with joint knuckles | Tallest shelf in the catalogue; plumbing joints |
| Rug | Faded, distressed vintage pattern rug in rust/navy, or a cowhide shape | Worn look; MCM is crisp and graphic, Japandi plain |
| Plant | Spiky/leafy plant in a galvanised bucket or a concrete cylinder pot | Metal/concrete pot vs ceramic or clay elsewhere |
| Sideboard | Steel cabinet with mesh-panel doors and a plank top, or a flat-file drawer chest with 6–8 shallow drawers and label plates | Mesh or drawer grid plus visible metal; no wood legs |
| Wall piece | Large factory clock (black rim, big numerals), or a grid-paned metal window mirror | Factory grid/rim vs Modern's arch and MCM's sunburst |

### Don't confuse with
- **Modern** (our line) uses black metal too, but neatly, as thin smooth legs under smooth neutral upholstery and warm polished wood. **We have** heavy, visible structure (pipes, joints, wheels, braces), distressed planks and worn leather.
- **Bauhaus** has polished chrome tubular steel in continuous bent curves, primary-colour accents and a crisp new look. **We have** black or raw steel with bolted joints, an aged patina and muted browns.
- **Rustic/Farmhouse** has painted wood, curves, florals and wood legs. **We have** metal structure everywhere and an urban, factory palette.
- **Mid-Century** has splayed tapered wooden legs and warm saturated colour. **We have** straight vertical metal legs and dark neutral colour.
- **Steampunk** (avoid drifting into it) has gears, brass overload and Victorian ornament. **We have** plain functional metal, with copper/brass as a small accent only.

### Sources
1. What Is Industrial Style? Complete Interior Design Guide (Wayfair): https://www.wayfair.com/sca/ideas-and-advice/styles/the-ultimate-guide-to-industrial-style-T1508
2. Industrial Interior Design: 7 Characteristics of Industrial Style (MasterClass): https://www.masterclass.com/articles/industrial-interior-design-explained
3. Industrial interior design – how to get it right (Livingetc): https://www.livingetc.com/us/features/industrial-interior-design


---

## Bauhaus
**In one line:** German design school (Weimar/Dessau/Berlin, 1919–1933): form follows function, no ornament, tubular steel frames left on show, flat primary colour blocks on black/white/grey, built for mass production.

### Silhouette and proportions
- Overall height: low to medium. Lounge seats sit low (seat ~0.4 of a tile-height unit, back top ~0.75); dining chairs medium.
- Mass vs air: about 40% mass / 60% air. The frame is a visible line drawing; seats, backs and tops are thin flat slabs or taut "slings" floating inside it.
- Straight vs curve: straight runs with tight, single-radius 90° bends in the tube (bend radius ≈ 2× tube diameter). No organic curves, no tapering.
- Legs: none in the classic sense. Runners/skids (a tube loop resting flat on the floor) or a cantilever "C/S" base. Seat underside ~35–40% of total height, fully open below.
- Arms: a single tube or a thin flat strap (≈ 0.06 tile wide). Never padded boxes.
- Seat depth: medium (~0.8 tile on a lounge chair), seat slightly tilted back.
- Footprints: armchair 1×1; sofa 2×1; dining chair 0.6×0.6 (fits 1×1 cell); dining table 2×1; coffee table 1×1 (square or circle); sideboard 2×0.5; shelf 1×0.5 (or 2×0.5 modular).

### Materials
Chrome-plated tubular steel (the signature), black-lacquered steel, plate glass tops, black or tan leather and canvas/belt-fabric slings, cane, bent plywood, lacquered flat panels in solid colours. Wood appears only as flat plywood or a plain oak/dark slab, never carved.

### Palette
| Role | Colour name | Hex |
|---|---|---|
| Metal (frame) | Polished chrome | #C9CED3 |
| Fabric / Sling | Bauhaus black leather | #1E1E1F |
| Panel / Base | Studio white | #F2F0EA |
| Panel / Secondary | Workshop grey | #8A8C8E |
| Accent 1 | Signal red | #C8281E |
| Accent 2 | Primary yellow | #F2C230 |
| Accent 3 | Primary blue | #1F4E9C |
| Wood | Plain plywood birch | #D8BE8E |
| Glass | Clear plate glass (tinted, 40% transp.) | #BFD9DA |

Alternate recolour sets:
- **Dessau Mono:** Metal #C9CED3, Fabric #6B5A4A (canvas brown), Panel #F2F0EA, Accent #2B2B2B, Wood #B58B5A.
- **Primary Grid:** Metal #1E1E1F (black steel), Fabric #F2F0EA, Panel #1F4E9C, Accent #C8281E, Wood #F2C230 (yellow lacquer).

### Recognisable details
- Continuous tube frame with visible 90° bends — **keep** (the main tell; tube ≈ 0.05 tile diameter, chunky enough to read).
- Cantilever chair base (two front uprights only, no back legs) — **keep**.
- Floor runners/skids instead of legs — **keep**.
- Taut sling seat/back stretched between tubes (flat slab with a slight sag) — **keep**.
- Primary-colour blocks on flat panels: one door red, one yellow, rest white — **keep** (colour carries the style at a distance).
- Circle / square / triangle as basic shapes (round table top, square stool, triangular lamp shade) — **keep**.
- Glass tabletop — **keep** (as translucent slab).
- Chrome hemispherical lamp shade — **keep**.
- Cane weave on seat — **drop** (use a lighter tan Fabric colour instead).
- Screws, tube end caps, stitching on leather — **drop**.

### Signature pieces (unique to this style)
1. **Primary Block Cabinet** — a 2×0.5 box on four short tube legs; front split into a 2×2 grid of flat doors, each a different colour block (red / white / yellow / blue), no handles (cut-out finger slot as a dark strip). Parts: Frame (tube legs), Body, Door A, Door B, Door C, Door D. Says Bauhaus: flat colour-field composition, function-first box.
2. **Loop Lounge Stool** — 1×1 low stool: one continuous chrome tube forming two closed loops as runners, with a flat square leather pad on top. Parts: Metal, Fabric. Says Bauhaus: one bent tube does the whole structure.
3. **Workshop Table Lamp / Floor Lamp "Dome"** — 0.5×0.5 tall floor lamp: round flat disc base, straight vertical rod, a half-sphere opal dome shade, chrome ring at the rim. Parts: Metal (base, rod), Shade (white opal), Accent (rim ring). Says Bauhaus: pure geometric solids, industrial lighting.
4. **Grid Wall Shelf** — 2×0.5 wall-mounted open frame of thin black steel tubes in a square 3×2 grid, with two cells filled by coloured back panels. Parts: Metal, Shelf (white slabs), Accent Panel. Says Bauhaus: modular, exposed structure, colour as information.

### Core pieces
| Piece | Shape and key cue | How it differs from the same piece in the other lines |
|---|---|---|
| Sofa | 2×1, rectangular box cushions sitting inside a visible chrome tube frame that wraps round arms; tube runners at floor | Modern sofa has a solid low plinth or block legs; ours shows the steel frame as a cage |
| Armchair | 1×1 cube-ish cage of tubes with leather straps/slings for seat, back, arms | Modern armchair is upholstered mass; ours is open, mostly air |
| Chair | Cantilever: tube runs down from seat front to floor, back along floor, no rear legs; black seat + back slabs | No other line has a cantilever chair |
| Dining table | 2×1 glass or white top on a chrome tube frame with two U-shaped end legs joined by a floor bar | Modern uses warm wood top + black legs; ours chrome + glass/white |
| Coffee table | 1×1 round glass disc on an X of flat steel bars or a single tube loop | Art Deco would be stepped/mirrored; ours is a thin plane on a line frame |
| Lamp | Dome-shade floor lamp (see signature) or angle-arm desk lamp | Modern arc lamp sweeps in a curve; ours is straight rod + dome |
| Shelf | Open metal grid, white slab shelves, one coloured back panel | Modern open shelf is wood planks on black frame, no colour block |
| Rug | 1.5×2 flat rug of overlapping rectangles/circle in red/yellow/blue on off-white, black lines | Modern rug is plain neutral; ours is a colour-block composition |
| Plant | Cylinder white or black pot, upright sansevieria (straight blades) | Avoid bushy plants; pot is pure cylinder |
| Sideboard | Primary Block Cabinet variant: low, long, colour-blocked doors on tube legs | Modern sideboard is wood with black legs |
| Wall piece | Framed abstract print: circle + square + triangle in primaries, thin black frame | Modern uses arch mirror; ours is a geometric poster |

### Don't confuse with
- **Modern** has warm wood + black metal and soft upholstered masses; **we have** chrome tube cages, flat slings and primary colour blocks.
- **Industrial** has raw iron, rivets, reclaimed wood and pipe fittings with a rough feel; **we have** smooth polished chrome and lacquered flat panels, no patina.
- **Mid-Century** has tapered splayed wood legs and organic curves; **we have** no wood legs, only straight tubes with right-angle bends.
- **Minimalist** is all neutral with hidden structure; **we have** exposed structure and saturated red/yellow/blue accents.
- **Art Deco** has luxury materials, gold, stepped forms and ornament; **we have** no ornament and only industrial materials.

### Sources
1. https://www.dwr.com/bauhaus-design-history.html — The Immeasurable Impact of the Bauhaus (Design Within Reach)
2. https://www.homesandgardens.com/interior-design/what-is-bauhaus-style — What is Bauhaus style? Experts explain the key principles of this iconic look (Homes & Gardens)
3. https://www.chairish.com/blog/your-go-to-guide-to-iconic-bauhaus-furniture — Your go-to guide to iconic Bauhaus furniture (Chairish)

## Art Deco
**In one line:** glamorous "Style Moderne" of 1920s–30s Paris and New York (peaking at the 1925 Paris Exposition): geometric, stepped and streamlined forms in luxury materials, black lacquer and gold, sunbursts, zigzags and skyscraper silhouettes.

### Silhouette and proportions
- Overall height: medium, with tall vertical accents (stepped bookcase, floor lamp, mirror). Seats are medium-low and wide.
- Mass vs air: about 75% mass / 25% air. Heavy, solid volumes on short plinths or short tapered legs; the body is the statement.
- Curves vs straight: both, but always *controlled* — big single-radius arcs (half-round "tub" backs, rounded sofa ends, D-shaped tables) combined with hard stepped edges. No wobbly organic curves.
- Legs: very short (5–12% of total height), often hidden by a plinth, or short tapered block legs with a metal cap ("sabot"). Leg height ratio much lower than Modern.
- Arms: thick and rounded, flush with the back to make one continuous curved wall (tub form), ~0.2 tile thick.
- Seat depth: deep (~0.9 tile on armchair).
- Footprints: armchair 1×1; sofa 2.5×1 (rounded ends); dining chair 0.7×0.7; dining table 2×1 (racetrack/oval) or 1.5×1.5 round; coffee table 1.5×1; sideboard 2×0.5; stepped shelf 1×0.5 but tall (≈2× armchair height).

### Materials
Black lacquer and high-gloss exotic veneers (macassar ebony, zebrawood, walnut burl, mahogany), polished brass/gilt bronze, chrome and silver, mirror glass, marble tops, shagreen, velvet upholstery, parchment, alabaster/frosted glass shades, wrought iron.

### Palette
| Role | Colour name | Hex |
|---|---|---|
| Frame / Lacquer | Piano black lacquer | #141414 |
| Wood | Macassar ebony | #3B2418 |
| Metal | Polished brass | #C9A24A |
| Fabric (main) | Emerald velvet | #1F5E4B |
| Fabric (alt) | Champagne cream | #E8DCC2 |
| Accent | Deep burgundy | #6E1F2E |
| Stone | White marble | #ECE8E1 |
| Mirror / Glass | Smoked mirror | #9FA5A8 |
| Accent 2 | Peacock teal | #1C6E7A |

Alternate recolour sets:
- **Gatsby Gold:** Frame #F1E9D6 (ivory lacquer), Wood #8A5A2B, Metal #D4AF37, Fabric #E8DCC2, Accent #141414.
- **Midnight Chrome:** Frame #141414, Wood #2A2F3A, Metal #C9CED3 (chrome), Fabric #24325E (navy velvet), Accent #B8B8C8 (silver).

### Recognisable details
- Stepped / ziggurat tops and profiles (skyscraper) — **keep** (3 steps of 0.1 tile each read well).
- Sunburst / fan shape (on mirror, chair back, headboard-like panels) — **keep** as a few thick radiating wedges, max 8–12 rays.
- Thick brass band trim at plinth and edges — **keep** (one strip ~0.04 tile).
- Contrasting black + gold two-tone — **keep**.
- Rounded tub/barrel forms and D-ended tables — **keep**.
- Channel-tufted (vertical fluted) upholstery — **keep** as 4–6 bold vertical bolsters/grooves on backs.
- Mirrored panels on furniture fronts — **keep** (Mirror part, shiny).
- Chevron/zigzag inlay — **keep only** on large surfaces (rug, tabletop), drop on small parts.
- Short metal-capped tapered feet — **keep**, as a brass block at the foot.
- Shagreen texture, burl grain, ivory/mother-of-pearl inlay, fine piping — **drop** (too small; colour only).

### Signature pieces (unique to this style)
1. **Skyline Bookcase** — 1×0.5, tall: three-tier stepped tower, each tier narrower and higher, open shelves inside, brass edge strip on each step. Parts: Frame (lacquer), Shelf (wood), Metal (trim). Says Art Deco: skyscraper setback silhouette.
2. **Sunrise Bar Cabinet** — 1.5×0.5 on a low plinth; two doors whose fronts together form a half-sunburst in alternating wood/brass wedges; mirror inner back visible on top recess. Parts: Body, Door Inlay (Wood), Metal (rays, plinth band), Mirror. Says Art Deco: sunburst + cocktail-age glamour.
3. **Tub Club Chair** — 1×1: one continuous half-cylinder back-and-arms wall, 5 vertical channel grooves, round seat cushion, sits on a plinth with brass band. Parts: Fabric, Frame (plinth), Metal (band). Says Art Deco: barrel form + channel tufting.
4. **Fan Vanity Console** — 1.5×0.5 wall console with a D-shaped marble top on a curved black base, topped by a half-round fan mirror with 7 radiating segments. Parts: Frame, Stone, Mirror, Metal. Says Art Deco: fan motif, marble + black + gold.

### Core pieces
| Piece | Shape and key cue | How it differs from the same piece in the other lines |
|---|---|---|
| Sofa | 2.5×1, rounded semicircular ends, continuous curved back, 6 channel flutes, plinth base with brass band | Modern sofa is square and on legs; Traditional has rolled arms, skirt and turned legs |
| Armchair | Tub Club Chair (barrel back), velvet | Traditional armchair is a wingback on cabriole legs |
| Chair | Dining chair with fan/arched back (3 wedge panels), short tapered legs with brass caps | Traditional chair has carved splat and curved legs; ours geometric fan |
| Dining table | Racetrack oval, black lacquer top with brass edge, single stepped pedestal base (3 stacked rectangles) | Traditional uses four turned legs or claw-foot pedestal |
| Coffee table | 1.5×1 rectangle with rounded corners, mirror or marble top, black stepped base | Bauhaus is glass on thin tubes; ours is solid and stepped |
| Lamp | Floor lamp: stepped black base, brass column, frosted glass shade in tiered "wedding-cake" or fan shape | Traditional uses a pleated fabric drum shade on a turned brass column |
| Shelf | Skyline Bookcase (stepped tower) | Modern open shelf is a flat rectangle |
| Rug | 2×1.5, black field with cream/gold border and a large chevron or sunburst at centre | Traditional rug is Persian medallion in reds/blues |
| Plant | Tall palm (Kentia) in a black-and-gold stepped urn | Traditional uses a fern in a ceramic jardinière |
| Sideboard | Long low body on plinth, curved ends, central sunburst door, mirror strip | Traditional sideboard has panelled doors and turned legs |
| Wall piece | Sunburst mirror: round mirror with 12 brass rays (thick wedges) | Modern arch mirror is plain; Traditional is gilded oval/rectangular frame |

### Don't confuse with
- **Traditional** has carving, curving cabriole/claw legs, florals and wood-on-wood; **we have** flat geometric ornament (steps, rays, chevrons) and lacquer + metal + mirror.
- **Bauhaus** has exposed tube frames and no ornament; **we have** solid masses with gold trim and decoration.
- **Modern** has quiet neutrals, black metal and warm wood on legs; **we have** high-contrast black/gold, jewel velvets and plinths.
- **Mid-Century** has organic, airy, splayed-leg pieces; **we have** heavy, grounded, symmetrical forms.
- **Hollywood Regency / Glam** (if it exists in the catalogue) uses pink, lucite and tufted buttons; **we have** stepped architecture and sunburst geometry.

### Sources
1. https://www.vam.ac.uk/articles/an-introduction-to-art-deco — An introduction to Art Deco (V&A)
2. https://www.livingetc.com/features/art-deco-furniture-style — Understanding the Art Deco Furniture Style (Livingetc)
3. https://www.1stdibs.com/answers/what-are-the-main-features-of-art-deco-furniture — What are the main features of Art Deco furniture? (1stDibs)
4. https://www.wayfair.com/sca/ideas-and-advice/styles/what-is-art-deco-T21791 — What is Art Deco? (Wayfair)

## Traditional
**In one line:** classic 18th–19th-century European (English Georgian/Chippendale, Queen Anne, French) inspired look: dark carved wood, rolled arms, curved legs, rich patterned fabrics, symmetry and comfort.

### Silhouette and proportions
- Overall height: medium to tall (wingbacks, china cabinet, tall-backed dining chairs). Seat height normal; backs higher than Modern (~1.1× Modern back height).
- Mass vs air: about 70% mass / 30% air. Plump, overstuffed upholstery; visible legs below.
- Curves vs straight: curves dominate — camel/arched backs, rolled arms, S-curve cabriole legs, serpentine fronts, scalloped aprons — on a symmetrical, formal layout.
- Legs: 15–20% of total height, either curved cabriole with pad/bun foot, turned round legs, or hidden by a fabric skirt. Legs thicker than Modern (≈0.08 tile).
- Arms: rolled (scroll) arms, round cylinders ~0.2 tile diameter, set slightly lower than the back.
- Seat depth: deep, with a thick separate seat cushion.
- Footprints: armchair/wingback 1×1; sofa 2.5×1 (camelback); dining chair 0.7×0.7; dining table 2.5×1 (rect) or 1.5 oval; coffee table 1.5×1; sideboard 2×0.5; china cabinet 1.5×0.5 tall.

### Materials
Mahogany, cherry and walnut in warm deep tones, carved and polished; velvet, damask, linen and silk upholstery; brass/bronze hardware; marble tops; wool Persian-style rugs; fabric lampshades; gilded frames.

### Palette
| Role | Colour name | Hex |
|---|---|---|
| Wood (frame) | Mahogany | #5A2E1B |
| Wood (alt) | Polished cherry | #8B4A2B |
| Fabric (main) | Burgundy damask | #6B1E2A |
| Fabric (secondary) | Warm cream | #EDE3CC |
| Accent | Forest green | #2F4A34 |
| Accent 2 | Deep navy | #1F2E4A |
| Metal | Antique brass | #A88A4A |
| Accent 3 | Golden yellow | #C9A23A |
| Stone | Cream marble | #E6DDCB |

Alternate recolour sets:
- **English Country House:** Wood #7A4E2D (walnut), Fabric #8DA38A (sage), Secondary #F2EAD8, Accent #9E3B32 (brick red), Metal #A88A4A.
- **French Salon:** Wood #E9E2D2 (painted cream), Fabric #A9BCD0 (soft blue), Secondary #F5EFE2, Accent #C9A23A (gilt), Metal #C9A23A.

### Recognisable details
- Rolled scroll arms — **keep** (big cylinder).
- Camelback / arched sofa back — **keep**.
- Cabriole legs (S-curve with small pad foot) — **keep**, built from 3–4 bent segments.
- Wing sides on armchairs — **keep**.
- Fabric skirt to floor on sofa/armchair — **keep** (alternative to legs).
- Bun feet and plinth on case pieces — **keep**.
- Crown moulding / cornice top on cabinets — **keep** (one overhanging stepped lip).
- Raised panel doors (inset rectangle on door) — **keep** (one inset).
- Turned legs and spindles — **keep** as stacked cylinders/spheres, 3 segments max.
- Ball-and-claw feet — **drop** (use ball or bun foot).
- Carved shells, acanthus leaves, scallop aprons — **drop** detail; at most a simple arched apron curve.
- Brass bail pulls / keyholes — **drop** small; keep as one brass knob per door.
- Nailhead trim, piping, damask/floral print — **drop** (use flat colour; patterns only on rug).

### Signature pieces (unique to this style)
1. **Wingback Fireside Chair** — 1×1, tall back with two curved wings, rolled arms, loose seat cushion, short cabriole legs. Parts: Fabric, Cushion, Wood (legs). Says Traditional: the archetypal English reading chair.
2. **Glazed China Cabinet** — 1.5×0.5, tall: lower section with two panelled doors, upper section with two glass doors showing plates, crown cornice on top, bun feet. Parts: Wood, Glass, Plates (Accent), Metal (knobs). Says Traditional: formal dining display, moulding and symmetry.
3. **Tufted Footstool Ottoman** — 1×0.75 padded rectangular top with a few large button dimples, short turned legs at corners. Parts: Fabric, Wood, Accent (buttons). Says Traditional: plush comfort, turned legs.
4. **Grandfather Clock** — 0.5×0.5, tall (≈2.2× armchair height): base box, narrow waist with door, hood with arched top and round clock face. Parts: Wood, Face (cream), Metal (hands, rim). Says Traditional: heirloom, vertical formal piece.

### Core pieces
| Piece | Shape and key cue | How it differs from the same piece in the other lines |
|---|---|---|
| Sofa | 2.5×1 camelback: arched back peaking in the centre, rolled arms, 3 seat cushions, short turned legs or a fabric skirt | Modern is low and square; Art Deco has rounded ends on a plinth |
| Armchair | Rolled-arm club armchair with skirt (or Wingback as alt) | Art Deco tub chair has no separate arms or legs; Modern is boxy on thin legs |
| Chair | Tall back with central vase-shaped splat inside an arched top rail, upholstered seat, cabriole front legs | Bauhaus is cantilever tube; Art Deco is fan back |
| Dining table | 2.5×1 rectangle with rounded corners, thick apron, four turned legs (or double pedestal with splayed feet) | Art Deco uses stepped lacquer pedestal; Modern thin top on slim legs |
| Coffee table | 1.5×1 with a lower shelf (two-tier), turned legs, slight moulded edge | Modern is a low slab; ours has two tiers and visible turned legs |
| Lamp | Table/floor lamp: turned brass column (vase/candlestick profile), pleated cream fabric drum or empire (tapered) shade | Art Deco uses glass tiered shade; Modern an arc |
| Shelf | Closed-base bookcase: cornice top, open shelves above, two panelled doors below, bun feet | Modern open shelf has no base/cornice |
| Rug | 2×1.5 Persian-style: red field, navy border, central cream medallion (simple diamond/lozenge) | Art Deco rug is black with chevrons; Modern is plain |
| Plant | Boston fern (bushy, drooping) in a blue-and-white ceramic urn on a pedestal stand | Others use upright plants in plain pots |
| Sideboard | 2×0.5 on four turned legs, slightly bowed front, 3 drawers over 2 panelled doors, brass knobs, marble or wood top | Art Deco is plinth-based with sunburst; Modern flat-fronted on black legs |
| Wall piece | Gilded rectangular or oval mirror (or framed landscape oil painting) with thick moulded frame | Modern arch mirror is frameless; Art Deco is sunburst |

### Don't confuse with
- **Art Deco** has flat geometric ornament, lacquer, mirror and plinths; **we have** carved-looking curves, turned/cabriole legs, polished brown wood and patterned fabrics.
- **Modern** has low, straight, neutral pieces on slim legs; **we have** taller, curvier, plush pieces with rolled arms.
- **Farmhouse / Rustic** (if in the catalogue) has distressed, light or painted wood and simple plank shapes; **we have** polished dark wood, formal symmetry and rich jewel fabrics.
- **Transitional** mixes traditional shapes with modern neutrals and no ornament; **we have** full ornament: turned legs, cornices, wings, Persian rug.
- **Victorian / Maximalist** piles on many patterns and heavy gilt; **we keep** one pattern (rug) and calm cream/burgundy/green blocks.

### Sources
1. https://www.chairish.com/blog/sc-traditional-interior-design-guide/ — Traditional Interior Design Guide (Chairish)
2. https://www.apartmenttherapy.com/traditional-interior-design-explained-37484273 — What Is Traditional Interior Design? (And Why We Crave It) (Apartment Therapy)
3. https://www.bassettfurniture.com/blog/what-is-traditional-style.html — What is Traditional Style? (Bassett Furniture)


---

