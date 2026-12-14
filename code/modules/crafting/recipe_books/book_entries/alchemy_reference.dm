// The guide is an Encyclopedia-only reference. The Alchemy recipe book remains separate.

/datum/book_entry/alchemy_guide/ingredients
	name = "Alchemy Ingredients"
	category = "Alchemy"
	chapter_order = 1

/datum/book_entry/alchemy_guide/ingredients/inner_book_html(mob/user)
	return {"
	<p>Gather herbs, butcher creatures, or grind materials with an alchemical mortar and pestle. Some grind outputs are bonuses. The numbers show how much each scent contributes to a potion.</p>
	<p><strong>Fyritius flower:</strong> Search odd groups of flowers in the wild or grow Fyritius from seeds. Save the whole flower for Quicksilver. Use it plain with silver dust or bloodied for the alternate recipe.</p>
	<table>
	<tr><th>Ingredient</th><th>Where to get it</th><th>Strong (3)</th><th>Slight (2)</th><th>Weak (1)</th></tr>
	<tr><td>Air Essentia</td><td>Grind a crow. Seeds, ozium, poppies and westleach can yield it as a bonus.</td><td>Clean air (Potion of Fleet Foot)</td><td>Fresh air (Elixir of Stamina)</td><td>Water (Potion of Keen Mind)</td></tr>
	<tr><td>Alchemical Ozium</td><td>Grind ozium in an alchemical mortar. Grinding poppies yields regular ozium.</td><td>Clean winds (Elixir of Stamina (Strong))</td><td>Calming (Potion of Seven Clovers)</td><td>Water (Potion of Keen Mind)</td></tr>
	<tr><td>Artemisia</td><td>Gather or grow the herb.</td><td>Calming (Potion of Seven Clovers)</td><td>Clean air (Potion of Fleet Foot)</td><td>Ardent sweetness (Aphrodisiac Wine)</td></tr>
	<tr><td>Atropa</td><td>Gather or grow the herb.</td><td>Doom (Poison (Doom))</td><td>Death (Poison (Berry))</td><td>A slow breeze (Stamina Poison)</td></tr>
	<tr><td>Benedictus</td><td>Gather or grow the herb.</td><td>Clean winds (Elixir of Stamina (Strong))</td><td>Fresh air (Elixir of Stamina)</td><td>Water (Potion of Keen Mind)</td></tr>
	<tr><td>Berry Powder</td><td>Grind a jacksberry.</td><td>Death (Poison (Berry))</td><td>Power (Elixir of Mana)</td><td>Fear (Elixir of Mana (Strong))</td></tr>
	<tr><td>Bone Meal</td><td>Grind a tail bone, ordinary bone, or troll horn. Fish can yield it as a bonus.</td><td>Power (Elixir of Mana)</td><td>Fire (Potion of Keen Eye)</td><td>Wet moss (Antidote)</td></tr>
	<tr><td>Calendula</td><td>Gather or grow the herb.</td><td>Berry pie (Elixir of Health (Strong))</td><td>Mountain air (Potion of Enduring Fortitude)</td><td>Sweet berries (Elixir of Health)</td></tr>
	<tr><td>Coal Dust</td><td>Grind coal.</td><td>Wet moss (Antidote)</td><td>Mountain air (Potion of Enduring Fortitude)</td><td>Petrichor (Potion of Mountain Muscles)</td></tr>
	<tr><td>Earth Essentia</td><td>Grind a troll horn or gemerald. Seeds, poppies and swampweed can yield it as a bonus.</td><td>Earth (Potion of Stone Flesh)</td><td>Mountain air (Potion of Enduring Fortitude)</td><td>Petrichor (Potion of Mountain Muscles)</td></tr>
	<tr><td>Euphrasia</td><td>Gather or grow the herb.</td><td>Clean air (Potion of Fleet Foot)</td><td>Ardent sweetness (Aphrodisiac Wine)</td><td>Water (Potion of Keen Mind)</td></tr>
	<tr><td>Feau Dust</td><td>Mix 2 iron dust and 1 gold dust on a wooden table.</td><td>Clean air (Potion of Fleet Foot)</td><td>Fear (Elixir of Mana (Strong))</td><td>Purity (Antidote (Strong))</td></tr>
	<tr><td>Fire Essentia</td><td>Grind a Fyritius flower. Coal, certain ingots and sunflowers can yield it as a bonus.</td><td>Petrichor (Potion of Mountain Muscles)</td><td>Earth (Potion of Stone Flesh)</td><td>Authority (Potion of Fire Warding)</td></tr>
	<tr><td>Gold Dust</td><td>Grind gold ore, a gold ingot, or a gem used for mineral dust.</td><td>Fear (Elixir of Mana (Strong))</td><td>Earth (Potion of Stone Flesh)</td><td>Fire (Potion of Keen Eye)</td></tr>
	<tr><td>Hypericum</td><td>Gather or grow the herb.</td><td>Fresh air (Elixir of Stamina)</td><td>Fear (Elixir of Mana (Strong))</td><td>Wet moss (Antidote)</td></tr>
	<tr><td>Infernal Dust</td><td>Grind an infernal fang.</td><td>Authority (Potion of Fire Warding)</td><td>Stagnant air (Stamina Poison (Strong))</td><td>Water (Potion of Keen Mind)</td></tr>
	<tr><td>Iron Dust</td><td>Grind iron ore or an iron ingot.</td><td>Mountain air (Potion of Enduring Fortitude)</td><td>Earth (Potion of Stone Flesh)</td><td>Petrichor (Potion of Mountain Muscles)</td></tr>
	<tr><td>Manabloom Powder</td><td>Grind a manabloom.</td><td>Power (Elixir of Mana)</td><td>Water (Potion of Keen Mind)</td><td>Fear (Elixir of Mana (Strong))</td></tr>
	<tr><td>Matricaria</td><td>Gather or grow the herb.</td><td>Death (Poison (Berry))</td><td>Fire (Potion of Keen Eye)</td><td>Doom (Poison (Doom))</td></tr>
	<tr><td>Mentha</td><td>Gather or grow the herb.</td><td>Fire (Potion of Keen Eye)</td><td>Water (Potion of Keen Mind)</td><td>Fresh air (Elixir of Stamina)</td></tr>
	<tr><td>Mineral Dusts</td><td>Grind a toper, gemerald, saffira, blortz or diamond.</td><td>Doom (Poison (Doom))</td><td>Fear (Elixir of Mana (Strong))</td><td>Stagnant air (Stamina Poison (Strong))</td></tr>
	<tr><td>Paris</td><td>Gather or grow the herb.</td><td>Stagnant air (Stamina Poison (Strong))</td><td>Death (Poison (Berry))</td><td>A slow breeze (Stamina Poison)</td></tr>
	<tr><td>Pure Essentia</td><td>Mix one each of water, fire, air and earth essentia on a wooden table, or grind a saffira.</td><td>Fear (Elixir of Mana (Strong))</td><td>Mountain air (Potion of Enduring Fortitude)</td><td>Earth (Potion of Stone Flesh)</td></tr>
	<tr><td>Purified Salts</td><td>Grind a salt pile.</td><td>Wet moss (Antidote)</td><td>Purity (Antidote (Strong))</td><td>Fear (Elixir of Mana (Strong))</td></tr>
	<tr><td>Raw Essentia</td><td>Chance when grinding iron ore or an iron ingot.</td><td>Water (Potion of Keen Mind)</td><td>Fear (Elixir of Mana (Strong))</td><td>Fire (Potion of Keen Eye)</td></tr>
	<tr><td>Rosa</td><td>Gather or grow the herb.</td><td>Spring time (Potion of Equilibrium)</td><td>Ardent sweetness (Aphrodisiac Wine)</td><td>Fresh air (Elixir of Stamina)</td></tr>
	<tr><td>Salvia</td><td>Gather or grow the herb.</td><td>Earth (Potion of Stone Flesh)</td><td>Petrichor (Potion of Mountain Muscles)</td><td>Mountain air (Potion of Enduring Fortitude)</td></tr>
	<tr><td>Seed Dust</td><td>Grind seeds, including herb seeds.</td><td>Clean winds (Elixir of Stamina (Strong))</td><td>Fresh air (Elixir of Stamina)</td><td>Purity (Antidote (Strong))</td></tr>
	<tr><td>Silver Dust</td><td>Grind silver ore, a silver ingot, or a blessed silver ingot.</td><td>Purity (Antidote (Strong))</td><td>Wet moss (Antidote)</td><td>Berry pie (Elixir of Health (Strong))</td></tr>
	<tr><td>Sinew</td><td>Butchery.</td><td>Ardent sweetness (Aphrodisiac Wine)</td><td>Mountain air (Potion of Enduring Fortitude)</td><td>Sweet berries (Elixir of Health)</td></tr>
	<tr><td>Solar Dust</td><td>Grind a sunflower, or grind a Fyritius flower for a chance.</td><td>Authority (Potion of Fire Warding)</td><td>Water (Potion of Keen Mind)</td><td>Fire (Potion of Keen Eye)</td></tr>
	<tr><td>Stone Dust</td><td>Grind a stone.</td><td>&mdash;</td><td>&mdash;</td><td>&mdash;</td></tr>
	<tr><td>Swampweed Dust</td><td>Grind fresh or dried swampweed.</td><td>Spring time (Potion of Equilibrium)</td><td>Ardent sweetness (Aphrodisiac Wine)</td><td>Mountain air (Potion of Enduring Fortitude)</td></tr>
	<tr><td>Symphitum</td><td>Gather or grow the herb.</td><td>Sweet berries (Elixir of Health)</td><td>A slow breeze (Stamina Poison)</td><td>Wet moss (Antidote)</td></tr>
	<tr><td>Tail Bone</td><td>Butchery.</td><td>Purity (Antidote (Strong))</td><td>Sweet berries (Elixir of Health)</td><td>Earth (Potion of Stone Flesh)</td></tr>
	<tr><td>Taraxacum</td><td>Gather or grow the herb.</td><td>A slow breeze (Stamina Poison)</td><td>Sweet berries (Elixir of Health)</td><td>Wet moss (Antidote)</td></tr>
	<tr><td>Troll Horn</td><td>Butcher a troll.</td><td>Petrichor (Potion of Mountain Muscles)</td><td>Earth (Potion of Stone Flesh)</td><td>Mountain air (Potion of Enduring Fortitude)</td></tr>
	<tr><td>Urtica</td><td>Gather or grow the herb.</td><td>Sweet berries (Elixir of Health)</td><td>Clean air (Potion of Fleet Foot)</td><td>Ardent sweetness (Aphrodisiac Wine)</td></tr>
	<tr><td>Valeriana</td><td>Gather or grow the herb.</td><td>Sweet berries (Elixir of Health)</td><td>Clean air (Potion of Fleet Foot)</td><td>A slow breeze (Stamina Poison)</td></tr>
	<tr><td>Viscera</td><td>Butchery or grind sinew.</td><td>Berry pie (Elixir of Health (Strong))</td><td>Sweet berries (Elixir of Health)</td><td>Wet moss (Antidote)</td></tr>
	<tr><td>Water Essentia</td><td>Grind a whole fish or a blortz. Jacksberries can yield it as a bonus.</td><td>Water (Potion of Keen Mind)</td><td>Fear (Elixir of Mana (Strong))</td><td>Fire (Potion of Keen Eye)</td></tr>
	<tr><td>Westleach Dust</td><td>Grind fresh or dried westleach.</td><td>Fire (Potion of Keen Eye)</td><td>Fresh air (Elixir of Stamina)</td><td>Clean air (Potion of Fleet Foot)</td></tr>
	</table>
	"}

/datum/book_entry/alchemy_guide/cauldron
	name = "Cauldron Brewing"
	category = "Alchemy"
	chapter_order = 2

/datum/book_entry/alchemy_guide/cauldron/inner_book_html(mob/user)
	return {"
	<h3>Prepare a batch</h3>
	<ol><li>Fill a standard cauldron with at least 90 drams of water. A folding cauldron takes 60.</li>
	<li>Add up to four different alchemy ingredients, or up to three in a folding cauldron. Keep the cauldron lit until it finishes brewing.</li>
	<li>The highest-scoring potion wins if it reaches at least five points. The last person to add an ingredient must meet that potion's Alchemy skill requirement. A failed attempt due to low skill can turn the batch to sludge.</li></ol>
	<p>The combinations below are alternatives. Use the listed ingredient order for examples marked <em>in this order</em>. A tied score favors the first potion recorded, so changing the order can change the result.</p>
	<h3>Elixir of Health (Healing (Red))</h3>
	<p>Apprentice Alchemy &middot; 100 drams per batch</p>
	<ul>
	<li>Urtica + Valeriana</li>
	<li>Urtica + Symphitum</li>
	<li>Valeriana + Symphitum</li>
	<li>Urtica + Taraxacum</li>
	<li>Valeriana + Taraxacum</li>
	<li>Symphitum + Taraxacum <em>(in this order)</em></li>
	</ul>
	<h3>Elixir of Health (Strong) (Strong Healing)</h3>
	<p>Expert Alchemy &middot; 50 drams per batch</p>
	<ul>
	<li>Calendula + Viscera</li>
	</ul>
	<h3>Elixir of Mana (Mana (Blue))</h3>
	<p>Apprentice Alchemy &middot; 100 drams per batch</p>
	<ul>
	<li>Bone Meal + Berry Powder</li>
	<li>Manabloom Powder + Berry Powder</li>
	</ul>
	<h3>Elixir of Mana (Strong) (Strong Mana)</h3>
	<p>Expert Alchemy &middot; 100 drams per batch</p>
	<ul>
	<li>Hypericum + Water Essentia + Purified Salts</li>
	<li>Hypericum + Water Essentia + Berry Powder</li>
	<li>Gold Dust + Hypericum</li>
	<li>Gold Dust + Water Essentia</li>
	<li>Hypericum + Water Essentia + Manabloom Powder <em>(in this order)</em></li>
	</ul>
	<p>The sheet's Tin Dust alternative has no matching BD alchemy ingredient.</p>
	<h3>Elixir of Stamina (Stamina (Green))</h3>
	<p>Apprentice Alchemy &middot; 100 drams per batch</p>
	<ul>
	<li>Hypericum + Benedictus</li>
	<li>Hypericum + Air Essentia</li>
	<li>Air Essentia + Seed Dust + Mentha</li>
	</ul>
	<h3>Elixir of Stamina (Strong) (Strong Stamina)</h3>
	<p>Journeyman Alchemy &middot; 100 drams per batch</p>
	<ul>
	<li>Benedictus + Seed Dust</li>
	<li>Alchemical Ozium + Seed Dust</li>
	</ul>
	<h3>Antidote</h3>
	<p>Apprentice Alchemy &middot; 100 drams per batch</p>
	<ul>
	<li>Coal Dust + Purified Salts</li>
	<li>Purified Salts + Hypericum + Symphitum</li>
	<li>Coal Dust + Taraxacum + Bone Meal</li>
	</ul>
	<h3>Antidote (Strong) (Strong Antidote)</h3>
	<p>Apprentice Alchemy &middot; 100 drams per batch</p>
	<ul>
	<li>Tail Bone + Purified Salts</li>
	<li>Silver Dust + Purified Salts <em>(in this order)</em></li>
	</ul>
	<h3>Potion of Mountain Muscles (Strength)</h3>
	<p>Expert Alchemy &middot; 30 drams per batch</p>
	<ul>
	<li>Troll Horn + Salvia <em>(in this order)</em></li>
	<li>Fire Essentia + Salvia <em>(in this order)</em></li>
	<li>Troll Horn + Fire Essentia</li>
	</ul>
	<h3>Potion of Fleet Foot (Speed)</h3>
	<p>Expert Alchemy &middot; 30 drams per batch</p>
	<ul>
	<li>Euphrasia + Artemisia</li>
	<li>Euphrasia + Air Essentia</li>
	<li>Feau Dust + Air Essentia</li>
	</ul>
	<h3>Potion of Stone Flesh (Constitution)</h3>
	<p>Expert Alchemy &middot; 30 drams per batch</p>
	<ul>
	<li>Salvia + Earth Essentia</li>
	<li>Salvia + Troll Horn <em>(in this order)</em></li>
	<li>Salvia + Fire Essentia <em>(in this order)</em></li>
	<li>Earth Essentia + Iron Dust <em>(in this order)</em></li>
	</ul>
	<h3>Potion of Enduring Fortitude (Endurance)</h3>
	<p>Expert Alchemy &middot; 30 drams per batch</p>
	<ul>
	<li>Iron Dust + Calendula</li>
	<li>Calendula + Sinew + Salvia</li>
	</ul>
	<h3>Potion of Keen Mind (Intelligence)</h3>
	<p>Expert Alchemy &middot; 30 drams per batch</p>
	<ul>
	<li>Water Essentia + Mentha</li>
	<li>Water Essentia + Air Essentia + Benedictus</li>
	<li>Manabloom Powder + Solar Dust + Benedictus</li>
	</ul>
	<h3>Potion of Keen Eye (Perception)</h3>
	<p>Expert Alchemy &middot; 30 drams per batch</p>
	<ul>
	<li>Westleach Dust + Mentha</li>
	<li>Mentha + Bone Meal</li>
	</ul>
	<h3>Potion of Seven Clovers (Fortune)</h3>
	<p>Expert Alchemy &middot; 30 drams per batch</p>
	<ul>
	<li>Artemisia + Alchemical Ozium</li>
	</ul>
	<h3>Poison (Berry) (Death Poison)</h3>
	<p>Journeyman Alchemy &middot; 100 drams per batch</p>
	<ul>
	<li>Matricaria + Berry Powder</li>
	<li>Matricaria + Atropa</li>
	</ul>
	<h3>Poison (Doom) (Doom Poison)</h3>
	<p>Expert Alchemy &middot; 100 drams per batch</p>
	<ul>
	<li>Atropa + Mineral Dusts</li>
	</ul>
	<h3>Stamina Poison</h3>
	<p>Journeyman Alchemy &middot; 100 drams per batch</p>
	<ul>
	<li>Taraxacum + Symphitum <em>(in this order)</em></li>
	<li>Taraxacum + Paris + Atropa</li>
	</ul>
	<h3>Stamina Poison (Strong) (Strong Stamina Poison)</h3>
	<p>Expert Alchemy &middot; 100 drams per batch</p>
	<ul>
	<li>Infernal Dust + Paris</li>
	</ul>
	<h3>Potion of Fire Warding (Fire Resistance Potion)</h3>
	<p>Master Alchemy &middot; 30 drams per batch</p>
	<ul>
	<li>Solar Dust + Infernal Dust</li>
	</ul>
	<h3>Aphrodisiac Wine (Emberwine)</h3>
	<p>Apprentice Alchemy &middot; 60 drams per batch</p>
	<ul>
	<li>Sinew + Euphrasia</li>
	<li>Rosa + Euphrasia + Urtica <em>(in this order)</em></li>
	</ul>
	<h3>Potion of Equilibrium</h3>
	<p>Expert Alchemy &middot; 30 drams per batch</p>
	<ul>
	<li>Rosa + Swampweed Dust</li>
	</ul>
	<h3>Concentrated Rot</h3>
	<p>BD has no Concentrated Rot cauldron recipe. Coal Dust, Viscera and Atropa do not produce it.</p>
	"}

/datum/book_entry/alchemy_guide/workshop
	name = "Alchemy Recipes"
	category = "Alchemy"
	chapter_order = 3

/datum/book_entry/alchemy_guide/workshop/inner_book_html(mob/user)
	return {"
	<p>Start with the equipment below. For table recipes, use crafting by an Alchemy Station with the listed materials. The skill column shows recipe difficulty.</p>
	<p>Both Quicksilver recipes make the same poultice. For the alternate recipe, use a plain Fyritius flower on a bleeding transformed werewolf or vampire. Aim away from the mouth. Use the bloodied flower before it burns to ash.</p>
	<p>Leaving a bloodied Fyritius flower on an ordinary table roughly doubles its shelf life to 40 minutes. A storage chest pauses decay.</p>
	<h3>Equipment</h3>
	<table>
	<tr><th>Recipe</th><th>Materials</th><th>Difficulty</th></tr>
	<tr><td>Alchemy station</td><td>2 cloth, 4 stone, 1 small log</td><td>Untrained</td></tr>
	<tr><td>Alchemy cauldron</td><td>2 stick, 3 stone, 1 stone pot</td><td>Novice</td></tr>
	<tr><td>Alchemical mortar</td><td>1 stone</td><td>Novice</td></tr>
	<tr><td>Stone pestle</td><td>1 stone</td><td>Novice</td></tr>
	</table>
	<h3>Bottles and transmutations</h3>
	<table>
	<tr><th>Recipe</th><th>Materials</th><th>Difficulty</th></tr>
	<tr><td>Glass bottles</td><td>1 stone, 1 clod</td><td>Novice</td></tr>
	<tr><td>Alchemy bottles</td><td>1 stone, 1 clod</td><td>Novice</td></tr>
	<tr><td>Stone to coal</td><td>4 stone</td><td>Expert</td></tr>
	<tr><td>Coal to iron</td><td>2 coal</td><td>Expert</td></tr>
	<tr><td>Iron to gold</td><td>4 raw iron</td><td>Master</td></tr>
	<tr><td>Gold to toper</td><td>2 raw gold, 1 stone</td><td>Master</td></tr>
	<tr><td>Toper to gemerald</td><td>1 toper, 2 raw gold</td><td>Master</td></tr>
	<tr><td>Gemerald to saffira</td><td>1 gemerald, 2 raw gold</td><td>Master</td></tr>
	<tr><td>Saffira to blortz</td><td>1 saffira, 2 raw gold</td><td>Master</td></tr>
	<tr><td>Blortz to diamond</td><td>2 blortz, 2 raw gold</td><td>Master</td></tr>
	<tr><td>Diamond to riddle of steel</td><td>2 dorpel, 1 raw iron, 1 coal</td><td>Legendary</td></tr>
	<tr><td>Fiber to grain</td><td>4 fibers</td><td>Journeyman</td></tr>
	<tr><td>Grain to westleach</td><td>2 wheat grain</td><td>Journeyman</td></tr>
	<tr><td>Westleach to swampweed</td><td>2 fresh westleach leaf</td><td>Journeyman</td></tr>
	<tr><td>Berry to apple</td><td>2 jacksberries</td><td>Journeyman</td></tr>
	<tr><td>Distill water</td><td>1 bottle, 48 drams of dirty water</td><td>Novice</td></tr>
	<tr><td>Water to wine</td><td>1 bottle, 48 drams of Water</td><td>Journeyman</td></tr>
	</table>
	<h3>Powders, tools and remedies</h3>
	<table>
	<tr><th>Recipe</th><th>Materials</th><th>Difficulty</th></tr>
	<tr><td>Bottle bomb</td><td>1 bottle, 2 ash, 1 coal, 1 cloth</td><td>Apprentice</td></tr>
	<tr><td>Ozium</td><td>2 ash, 2 drams of Berry Poison, 1 dried swampweed</td><td>Apprentice</td></tr>
	<tr><td>Ozium (x3)</td><td>3 ash, 3 drams of Berry Poison, 2 dried swampweed</td><td>Journeyman</td></tr>
	<tr><td>Moondust</td><td>2 ash, 1 westleach leaf, 2 drams of Berry Poison</td><td>Apprentice</td></tr>
	<tr><td>Moondust (x3)</td><td>3 ash, 2 westleach leaf, 3 drams of Berry Poison</td><td>Journeyman</td></tr>
	<tr><td>Quicksilver</td><td>1 plain Fyritius flower, 45 drams of blessed water, 1 cloth, 1 silver dust</td><td>Expert</td></tr>
	<tr><td>Quicksilver (alternate)</td><td>1 bloodied Fyritius flower, 45 drams of blessed water, 1 cloth</td><td>Expert</td></tr>
	<tr><td>Sui dust</td><td>1 taraxacum seed, 1 euphrasia seed, 1 hypericum seed, 1 salvia seed</td><td>Journeyman</td></tr>
	<tr><td>Salt pile</td><td>1 ash, 10 drams of Water, 1 fat or 1 mince</td><td>Untrained</td></tr>
	<tr><td>Handmade mentha zig</td><td>1 zig, 1 mentha</td><td>Novice</td></tr>
	<tr><td>Rot cure potion</td><td>1 alchemical vial, 1 fyritius flower, 1 gold dust, 2 viscera</td><td>Master</td></tr>
	<tr><td>Paralytic venom activation</td><td>2 Pale spider gland, 1 moondust, 1 alchemical vial</td><td>Master</td></tr>
	<tr><td>Revival potion (with troll horn)</td><td>1 auric aril, 2 viscera, 1 alchemical vial, 1 Pale spider gland, 1 troll horn</td><td>Master</td></tr>
	<tr><td>Revival potion (with extra spider glands)</td><td>1 auric aril, 2 viscera, 1 alchemical vial, 3 Pale spider gland</td><td>Master</td></tr>
	<tr><td>Reanimation elixir</td><td>2 bottle, 1 mana bloom, 1 lux, 1 calendula, 98 drams of Water</td><td>Expert</td></tr>
	</table>
	<h3>Millstone</h3>
	<p><strong>Sleep Powder</strong> &mdash; Mill 1 Zizo's bane mushroom.</p>
	"}
