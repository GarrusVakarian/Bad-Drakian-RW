/datum/book_entry/enchanting
	abstract_type = /datum/book_entry/enchanting
	category = null

/datum/book_entry/enchanting/preparation
	name = "01. Getting Started"

/datum/book_entry/enchanting/preparation/inner_book_html(mob/user)
	return {"
		<p>Find a leyline, draw a confinement matrix, and bring allies to help defeat what comes through. Bring the recovered materials back to an imbuement array to make enchantment scrolls.</p>
		<h3>Who can enchant?</h3>
		<p>One rank in Arcane Magic lets you draw runes and take part in summoning rituals. To make enchantment scrolls, you also need Arcyne Training or Leyline Attunement. The Enchanter's Apprentice background grants Arcane Magic and Leyline Attunement. An enchanter can make a scroll for someone else to apply.</p>
		<h3>What to bring</h3>
		<ul>
		<li>A <strong>stick of chalk</strong> to draw the <strong>Confinement Matrix</strong>, <strong>Sealate Confinement Matrix</strong>, or <strong>Imbuement Array</strong>. Use it in hand to choose a rune. Apply cinnabar to a partly used stick to refill it.</li>
		<li>An <strong>arcyne silver dagger</strong> to carve the <strong>Warded Sealate Confinement Matrix</strong>, <strong>Noc's Eye Warded Sealate Confinement Matrix</strong>, or <strong>Greater Imbuement Array</strong>. To make one, hold <strong>cinnabar</strong> in your active hand and click a <strong>silver dagger</strong>. No crafting table or Arcane Magic training is required to make it. Use it in hand to bloody the blade, then use it again to choose a rune.</li>
		<li>A <strong>blank scroll</strong>, <strong>cinnabar</strong>, and the ritual materials for each enchantment. See Enchantments for each recipe and Encounter Loot or Materials and Transmutation for its ingredients.</li>
		</ul>
		<p>Stand on the tile where you want to draw. Leave space for the rune and keep walls, structures, and other runes clear of its footprint. Summoning needs room for creatures to walk around the circle.</p>
	"}

/datum/book_entry/enchanting/locations
	name = "02. Finding Leylines"

/datum/book_entry/enchanting/locations/inner_book_html(mob/user)
	return {"
		<p>Cast <strong>Prestidigitation</strong>, then press <strong>Use in Hand</strong> with the spell hand active to Sense. Hold still while you listen. Sense lists all leyline crystals at any distance and reports your remaining attunement charges. For crystals in your map region, it gives the exact horizontal distance in tiles, the compass direction, and whether they are above or below you. Crystals in other map regions show their region. Each clue shows the available ritual tier or whether the crystal is exhausted. Shift-click the spell or the held hand to read its instructions. Cast Prestidigitation again to dismiss the hand.</p>
		<p>On either map, start at the tamed crystal. For stronger rituals, look for these landmarks. The coordinates use the map editor's X, Y and Z.</p>
		<table>
		<tr><th>Crystal</th><th>Where to look</th><th>Tier cap</th><th>Uses per day</th></tr>
		<tr><td>Tamed</td><td>Neuhill mage ritual room (143, 369, 1) or Smollhill, just south of the town gate (153, 173, 2)</td><td>1</td><td>4</td></tr>
		<tr><td>Sylvan (Fae)</td><td>Northern woods on either map (177, 121, 3)</td><td>4</td><td>2</td></tr>
		<tr><td>Scorched (Infernal)</td><td>Rockhill's Decap mountains on either map (46, 158, 5)</td><td>4</td><td>2</td></tr>
		<tr><td>Earthen (Elemental)</td><td>Inland Rockhill fields on either map (45, 247, 2)</td><td>4</td><td>2</td></tr>
		<tr><td>Unstable (Void)</td><td>Southern bog on either map (93, 82, 2)</td><td>5</td><td>2</td></tr>
		</table>
		<p>Examine a crystal for its current tier and remaining uses. Draw a confinement matrix within seven tiles on the same level. If more than one crystal is nearby, the circle draws power from the closest.</p>
	"}

/datum/book_entry/enchanting/rituals
	name = "03. Performing a Summoning"

/datum/book_entry/enchanting/rituals/inner_book_html(mob/user)
	return {"
		<ol>
		<li>Draw a confinement matrix within seven tiles of a crystal. Keep the center and nearby ground clear, and give your group somewhere to stand when the creatures arrive.</li>
		<li>Click the confinement matrix with an empty hand and choose an encounter. Every chanter, including the leader, needs Arcane Magic skill and must be conscious and able to speak. From Tier 3 onward, gather your assistants within three tiles of the center before you begin.</li>
		<li>Stay beside the circle while you chant. Moving or losing too many chanters interrupts the ritual. A successful ritual spends one of your attunement charges and one of that crystal's uses.</li>
		<li>Defeat the creatures and pick up their drops. Ordinary encounters can surge and summon up to two extra creatures, so leave room for reinforcements.</li>
		</ol>
		<table>
		<tr><th>Ritual tier</th><th>Confinement matrix</th><th>Chanters</th><th>Earliest day</th></tr>
		<tr><td>1</td><td>Confinement Matrix</td><td>1</td><td>1</td></tr>
		<tr><td>2</td><td>Sealate Confinement Matrix</td><td>1</td><td>1</td></tr>
		<tr><td>3</td><td>Warded Sealate Confinement Matrix</td><td>2</td><td>1</td></tr>
		<tr><td>4</td><td>Noc's Eye Warded Sealate Confinement Matrix</td><td>3</td><td>4</td></tr>
		<tr><td>5</td><td>Noc's Eye Warded Sealate Confinement Matrix</td><td>3</td><td>5</td></tr>
		</table>
		<p>You gain one attunement charge per day, starting with one. Crystal uses are shared and reset each day. A crystal that matches the encounter's realm calls the full group. A mismatch usually costs one creature. The tamed crystal is neutral. The unstable crystal adds one creature before the realm penalty, so it calls an extra obelisk for Void Vexation.</p>
		<p>Realm encounters normally call three creatures at Tiers 1 and 2, two of the chosen tier and two of the previous tier at Tier 3, or one of the chosen tier and three of the previous tier at Tier 4.</p>
		<h3>Calling the Void Dragon</h3>
		<p>On day 5 or later, use a Noc's Eye Warded Sealate Confinement Matrix at the unstable crystal with three chanters. Set out five runed artifacts, three voidstones, three leyline shards, one abyssal flame, one sylvan essence, and one elemental relic within one tile of the center. The offerings are consumed after a successful chant. The Void Dragon arrives alone.</p>
	"}

/datum/book_entry/enchanting/loot
	name = "04. Encounter Loot"

/datum/book_entry/enchanting/loot/inner_book_html(mob/user)
	return {"
		<p>Choose a ritual by name at the confinement matrix. Loot is listed per creature. The same creatures found elsewhere may carry different loot.</p>
		<table>
		<tr><th>Tier</th><th>Ritual</th><th>Creature and loot</th></tr>
		<tr><td>1</td><td>Lesser Ritual of Infernal Intrusion</td><td>Infernal imp &mdash; 4 infernal ash</td></tr>
		<tr><td>2</td><td>Ordinary Ritual of Infernal Incursion</td><td>Hell hound &mdash; 2 hellhound fangs</td></tr>
		<tr><td>3</td><td>Greater Ritual of Infernal Invasion</td><td>Infernal watcher &mdash; 1 infernal core<br>Hell hound &mdash; 2 hellhound fangs</td></tr>
		<tr><td>4</td><td>Grand Ritual of Infernal Inversion</td><td>Fiend &mdash; 1 abyssal flame<br>Infernal watcher &mdash; 1 infernal core</td></tr>
		<tr><td>1</td><td>Lesser Ritual of Fae Frolic</td><td>Sprite &mdash; 4 fairy dust</td></tr>
		<tr><td>2</td><td>Ordinary Ritual of Fae Fluttering</td><td>Glimmerwing &mdash; 2 iridescent scales</td></tr>
		<tr><td>3</td><td>Greater Ritual of Fae Frenzy</td><td>Dryad &mdash; 1 heartwood core<br>Glimmerwing &mdash; 2 iridescent scales</td></tr>
		<tr><td>4</td><td>Grand Ritual of Fae Fury</td><td>Sylph &mdash; 1 sylvan essence<br>Dryad &mdash; 1 heartwood core</td></tr>
		<tr><td>1</td><td>Lesser Ritual of Earthen Emergence</td><td>Earthen crawler &mdash; 4 elemental motes</td></tr>
		<tr><td>2</td><td>Ordinary Ritual of Earthen Eruption</td><td>Earthen warden &mdash; 2 elemental shards</td></tr>
		<tr><td>3</td><td>Greater Ritual of Earthen Earthquake</td><td>Earthen behemoth &mdash; 1 elemental fragment<br>Earthen warden &mdash; 2 elemental shards</td></tr>
		<tr><td>4</td><td>Grand Ritual of Earthen Engulfment</td><td>Earthen colossus &mdash; 1 elemental relic<br>Earthen behemoth &mdash; 1 elemental fragment</td></tr>
		<tr><td>2</td><td>Ordinary Ritual of Lycan Luring</td><td>Leyline lycan &mdash; 1 leyline shard</td></tr>
		<tr><td>2</td><td>Ordinary Ritual of Void Vexation</td><td>Voidstone obelisk &mdash; 1 voidstone</td></tr>
		<tr><td>5</td><td>Supreme Ritual of Void Dragon Calling</td><td>Void dragon &mdash; 3 dragon rings and 3 spell-point books</td></tr>
		</table>
		<p>If an infernal, fae or earthen ritual surges, expect extra Tier 1 creatures for the first three tiers and Tier 2 creatures for the fourth. Lycan Luring and Void Vexation bring more of the same creature.</p>
		<p>Watchers close to melee range. Move away from a Behemoth's marked quake and leave room for knockback. Close the gap on a Sylph to avoid its ranged frostbolts, but beware its freezing touch. Lycans can blink toward targets who stay at a distance.</p>
	"}

/datum/book_entry/enchanting/proc/ingredient_list(list/requirements)
	var/list/ingredients = list()
	for(var/obj/item/item_path as anything in requirements)
		ingredients += "[requirements[item_path]] &times; [html_encode(initial(item_path.name))]"
	return ingredients.Join(", ")

/datum/book_entry/enchanting/materials
	name = "05. Materials and Transmutation"

/datum/book_entry/enchanting/materials/inner_book_html(mob/user)
	var/list/html = list("<p>Use <strong>Arcana</strong> at a table to make materials from common supplies or turn lesser drops into stronger ones. The tables show the recommended Arcane Magic rank. A recipe two or more ranks above your skill will always fail.</p>")
	if(text2path("/datum/crafting_recipe/roguetown/arcana/voidstone_dust"))
		html += "<p><strong>Voidstone dust.</strong> Choose the Ordinary Ritual of Void Vexation at a confinement matrix of Tier 2 or higher. Each obelisk drops one voidstone. At a table, choose <strong>Arcana</strong> and crush one voidstone into four portions of dust. Set aside one portion for each Tier 2 or 3 upgrade and two for each Tier 4 upgrade.</p>"
	html += {"
		<h3>Supplies</h3>
		<ul>
		<li>Use 45 drams of mana potion for one mana crystal or 15 drams and a boulder for a runed artifact. The mana crystal recipe gives you crystalized mana.</li>
		<li>Mine cinnabar. Save one piece for each scroll. Another piece and 15 drams of mana potion make a stick of chalk.</li>
		<li>Ask a merchant for blank scrolls and obsidian fragments. Harvest mana blooms for Arcane Eyes.</li>
		<li>Hunt leyline lycans for leyline shards. Choose the Ordinary Ritual of Lycan Luring at a confinement matrix of Tier 2 or higher.</li>
		</ul>
		<h3>Making and upgrading materials</h3>
		<p>Read down each group to work from Tier 1 to Tier 4. You can start partway down if you already have the drops.</p>
	"}
	html += material_table(list(
		/datum/crafting_recipe/roguetown/arcana/infernalash,
		/datum/crafting_recipe/roguetown/arcana/hellhoundfang,
		/datum/crafting_recipe/roguetown/arcana/infernalcore,
		/datum/crafting_recipe/roguetown/arcana/abyssalflame,
		/datum/crafting_recipe/roguetown/arcana/fairydust,
		/datum/crafting_recipe/roguetown/arcana/iridescentscale,
		/datum/crafting_recipe/roguetown/arcana/heartwoodcore,
		/datum/crafting_recipe/roguetown/arcana/sylvanessence,
		/datum/crafting_recipe/roguetown/arcana/elementalmote,
		/datum/crafting_recipe/roguetown/arcana/elementalshard,
		/datum/crafting_recipe/roguetown/arcana/elementalfragment,
		/datum/crafting_recipe/roguetown/arcana/elementalrelic,
	))
	html += "<h3>Combining materials</h3><p>Combine one infernal, one fae and one elemental drop of the same tier. Keep a whole voidstone if you plan to go beyond magical confluence.</p>"
	html += material_table(list(
		/datum/crafting_recipe/roguetown/arcana/meldt1,
		/datum/crafting_recipe/roguetown/arcana/meldt2,
		/datum/crafting_recipe/roguetown/arcana/meldt3,
		/datum/crafting_recipe/roguetown/arcana/meldt4,
		/datum/crafting_recipe/roguetown/arcana/meldt5,
	))
	html += {"
		<h3>Arcyne Fission</h3>
		<p>Choose <strong>Arcyne Fission</strong> under Arcana at a table to make several materials at once. Both recipes take 15 drams of salt water, five pieces of clay and one cinnabar. Choose the recipe that matches what you have.</p>
		<ul>
		<li><strong>Journeyman</strong> &mdash; Add one essence of wilderness and one skull. You receive three pieces of crystalized mana and one each of infernal ash, hellhound fang, fairy dust, iridescent scales, elemental mote and elemental shard.</li>
		<li><strong>Master</strong> &mdash; Add one phylactery and one raw silver. You receive five pieces of crystalized mana, two of each of the six materials above, one infernal core, one heartwood core and one elemental fragment.</li>
		</ul>
	"}
	return html.Join()

/datum/book_entry/enchanting/materials/proc/material_table(list/recipes)
	var/list/html = list("<table><tr><th>Material</th><th>Difficulty</th><th>Ingredients</th></tr>")
	for(var/recipe in recipes)
		var/datum/crafting_recipe/roguetown/arcana/entry = new recipe
		var/obj/item/product = entry.result
		html += "<tr><td>[html_encode(initial(product.name))]</td><td>[SSskills.level_names_plain[entry.craftdiff]]</td><td>[ingredient_list(entry.reqs)]</td></tr>"
		qdel(entry)
	html += "</table>"
	return html.Join()

/datum/book_entry/enchanting/enchantments
	name = "06. Enchantments"

/datum/book_entry/enchanting/enchantments/inner_book_html(mob/user)
	var/list/html = list({"
		<h3>Making and applying scrolls</h3>
		<ol>
		<li>Draw an <strong>Imbuement Array</strong> with chalk for Tier 1 or 2 scrolls, or carve a <strong>Greater Imbuement Array</strong> with an arcyne silver dagger for any tier. You can make scrolls away from a leyline.</li>
		<li>Place one blank scroll, one cinnabar and the additional ingredients on the ground within one tile of the center, or two tiles for the greater array.</li>
		<li>Click the array with an empty hand and choose the enchantment. A successful ritual consumes the ingredients and leaves the finished scroll on the array.</li>
		<li>Examine the scroll, then hold it and click a compatible item. You can give the scroll to someone else to apply. Each item can hold only one enchantment. Wearing or holding multiple items with the same enchantment grants its bonus only once.</li>
		</ol>
		<table><tr><th>Tier</th><th>Enchantment</th><th>Additional ingredients</th></tr>
	"})
	for(var/datum/runeritual/enchanting/recipe as anything in subtypesof(/datum/runeritual/enchanting))
		if(initial(recipe.blacklisted))
			continue
		var/datum/runeritual/enchanting/entry = new recipe
		var/list/extras = entry.required_atoms.Copy()
		extras -= /obj/item/rogueore/cinnabar
		extras -= /obj/item/paper/scroll
		html += "<tr><td>[entry.tier]</td><td><strong>[html_encode(entry.name)]</strong>"
		for(var/obj/item/enchantmentscroll/scroll as anything in entry.result_atoms)
			if(ispath(scroll, /obj/item/enchantmentscroll))
				html += "<br>[html_encode(initial(scroll.desc))]"
		html += "</td><td>[ingredient_list(extras)]</td></tr>"
		qdel(entry)
	html += "</table>"
	return html.Join()

/datum/book_entry/enchanting/arcane_runes
	name = "07. Arcane Runes"

/datum/book_entry/enchanting/arcane_runes/inner_book_html(mob/user)
	var/list/html = list()
	for(var/obj/effect/decal/cleanable/roguerune/arcyne/rune as anything in GLOB.arcyne_rune_guides)
		var/list/guide = GLOB.arcyne_rune_guides[rune]
		var/implement = initial(rune.tier) <= 2 ? "Chalk or arcyne silver dagger" : "Arcyne silver dagger"
		html += "<p><strong>[html_encode(initial(rune.name))]</strong> (Tier [initial(rune.tier)])<br><strong>Implement</strong> &mdash; [implement]<br>[html_encode(initial(rune.desc))]<br>[html_encode(guide["purpose"])]</p>"
		html += "<ol>"
		var/list/steps = guide["steps"]
		for(var/step in steps)
			html += "<li>[html_encode(step)]</li>"
		html += "</ol>"
	return html.Join()

/datum/book_entry/enchanting/empowerment
	name = "08. Empowerment Rituals"

/datum/book_entry/enchanting/empowerment/inner_book_html(mob/user)
	var/list/html = list({"
		<p>Draw an <strong>Empowerment Array</strong> with chalk. Place the ingredients within one tile of its center. Click the array with an empty hand and choose a ritual.</p>
		<p>Gather your companions on the center tile or any of the eight tiles around it. The array consumes one set of ingredients and empowers every living creature in that space, including enemies.</p>
		<table><tr><th>Ritual</th><th>Effect</th><th>Duration</th><th>Ingredients</th></tr>
	"})
	for(var/ritual in GLOB.t2buffrunerituallist)
		var/recipe = GLOB.t2buffrunerituallist[ritual]
		var/datum/runeritual/buff/entry = new recipe
		var/datum/status_effect/buff/effect = entry.buff
		var/benefit = "Dark vision"
		if(effect != /datum/status_effect/buff/darkvision)
			var/attribute = replacetext(initial(effect.id), "lesser ", "")
			benefit = "+[entry.tier == 1 ? 1 : 3] [capitalize(attribute)]"
		html += "<tr><td>[html_encode(capitalize(ritual))]</td><td>[benefit]</td><td>[initial(effect.duration) / (1 MINUTES)] minutes</td><td>[ingredient_list(entry.required_atoms)]</td></tr>"
		qdel(entry)
	html += "</table>"
	html += "<p>For Intelligence, use the <strong>Knowledge Rune</strong> in Arcane Runes. It affects only the caster.</p>"
	return html.Join()
