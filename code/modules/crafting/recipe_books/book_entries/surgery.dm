/datum/book_entry/surgery
	abstract_type = /datum/book_entry/surgery
	category = null

/datum/book_entry/surgery/preparation
	name = "01. Preparing for Surgery"

/datum/book_entry/surgery/preparation/inner_book_html(mob/user)
	return {"
		<ol>
			<li>Have the patient lie down on a bed. Examine them and inspect the injured part. Select the precise target zone, such as <strong>Skull</strong>, <strong>Mouth</strong>, or an individual arm. Remove equipment covering the site.</li>
			<li>Turn off combat mode and select <strong>Weak</strong> before making an incision. With other intents, an incision tool can attack the patient. Hold the tool for the next step and left-click the patient. Some steps use an empty hand. If several steps match, choose the one you need from the prompt.</li>
			<li>Let the action finish before moving or switching tools. Leave clamps and retractors in place until the procedure is done. Remove them through the embedded-item links in examine. Close incisions with a threaded sewing needle or heated cautery. Use cautery on Oozes, whose wounds cannot be sewn.</li>
		</ol>
		<p>If a step is missing, check the body zone, the tool, the patient's wound, and the skill listed for that step. For example, clamp bleeders with Apprentice Medicine or higher. Turning on <strong>Show Rolls</strong> in Toggles shows the calculated chance when a step reports a failed roll. Strong intent makes tool steps fail deliberately.</p>
		<h3>What improves the odds</h3>
		<p>Use a purpose-made tool when you can. A scalpel is more reliable for an incision than a sharp item used in its place. Higher Medicine generally improves the odds, and Expert, Master, or Legendary Medicine also speeds up steps. For construct procedures, Engineering affects the odds.</p>
		<p>Have the patient lie on a bed for the best chance. A bed applies no penalty. A patient lying on a table gets 80% of the chance they would have on a bed. That falls to 70% on the ground and 60% while standing. These percentages adjust your existing chance with the tool and skill you have.</p>
		<h3>Infection and other risks</h3>
		<p>Failed surgical steps can cause infection. For steps that follow the usual rule, failures at 0–15% success chance cause major infection, failures at 16–50% cause standard infection, and failures at 51–70% cause minor infection. Some steps instead cause burns, disfigurement, or other damage. Infection causes fever and toxin damage. Major infection can worsen and become fatal.</p>
		<p><strong>Diagnose</strong> and <strong>Secular Diagnosis</strong> both report signs of infection, toxicity, and missing organs. Physicians, Apothecaries, and Barber Surgeons are among the roles with Secular Diagnosis. Both actions also identify constructs, dolls, and oozes.</p>
		<p>Incisions and opened veins can keep bleeding until closed. Rest alone will not close a surgical incision. Use a threaded needle or a hot cautery to close it, and check the patient for other wounds and fractures before sending them away.</p>
	"}

/datum/book_entry/surgery/tools
	name = "02. Tools and Field Recipes"

/datum/book_entry/surgery/tools/inner_book_html(mob/user)
	return {"
		<p>Gather the materials, open the crafting menu, and search for <strong>improvised</strong>. You can also look up the recipes in <strong>Survival</strong> in the Encyclopedia. The recipes use <strong>Crafting</strong>. The listed difficulty affects your odds of making the tool.</p>
		<table>
			<thead><tr><th scope="col">Improvised tool</th><th scope="col">Ingredients</th><th scope="col">Crafting difficulty</th></tr></thead>
			<tbody>
				<tr><td>Surgery saw</td><td>1 fiber, 1 stone, 1 stick</td><td>Novice</td></tr>
				<tr><td>Clamp</td><td>1 fiber and 2 sticks</td><td>Novice</td></tr>
				<tr><td>Retractor</td><td>1 fiber and 2 sticks</td><td>Novice</td></tr>
				<tr><td>Scalpel</td><td>2 fibers, 2 sticks, 1 whetstone, 1 stone</td><td>Apprentice</td></tr>
			</tbody>
		</table>
		<p>Use the following steps as preparation for the procedures on the next pages. The ranks here are the minimum for each individual step. Procedure ranks include any required preparation.</p>
		<table>
			<thead><tr><th scope="col">Step</th><th scope="col">Medicine</th><th scope="col">Tool choices</th></tr></thead>
			<tbody>
				<tr><td>Incise</td><td>Novice</td><td>Scalpel, or a sharp item such as the improvised scalpel</td></tr>
				<tr><td>Clamp bleeders</td><td>Apprentice</td><td>Forceps or an improvised clamp on an incised site</td></tr>
				<tr><td>Retract incision</td><td>Apprentice</td><td>Speculum or an improvised retractor on an incised site</td></tr>
				<tr><td>Saw bone</td><td>Journeyman</td><td>Saw, improvised saw, shovel, or sharp item on an incised and retracted site</td></tr>
				<tr><td>Cauterize wounds</td><td>Novice</td><td>Heated cautery iron, surgical multitool in Cautery mode, or a lit torch in a pinch</td></tr>
			</tbody>
		</table>
		<p>Bring separate tools for clamping and retracting. If you have a surgical multitool, activate it in hand to select a mode. Hemostat and Retractor modes place temporary staples. Cautery mode is already hot.</p>
		<h3>Cauterizing wounds</h3>
		<p>A regular cautery iron holds up to 10 units of fuel. Activate it in hand to spend one unit and heat it, or select <strong>Use</strong> and click a lit fire sconce. Refill the iron with fibers, thorns, sticks, or coal dust. Fire dust makes it stay hot longer. A lit torch works in an emergency, but it is much less reliable than a cautery iron.</p>
		<p>Select the wounded body part. <strong>Cauterize wounds</strong> is available when that part has a wound that can be cauterized, including a surgical incision. A success closes incisions and stops the bleeding from treatable wounds. Check the site afterward for damage that still needs care. Even a success can burn the patient, but higher Medicine reduces the burn. A failure can cause a severe burn. Master or better can cauterize through clothing while the patient is out of combat mode.</p>
	"}

/datum/book_entry/surgery/wounds
	name = "03. Breathing, Wounds, and Bones"

/datum/book_entry/surgery/wounds/inner_book_html(mob/user)
	return {"
		<p>Use the tool list from <strong>02. Tools and Field Recipes</strong> for any preparation or closure named below.</p>
		<dl>
			<dt><strong>Mouth to Mouth · No minimum Medicine</strong></dt>
			<dd>Lay a patient with oxygen damage down, expose the mouth, select <strong>Mouth</strong>, and left-click with an empty hand on <strong>Help</strong> and <strong>Weak</strong>. Successful breaths repeat while needed. You must be able to breathe and must be treating someone else.</dd>
			<dt><strong>Remove embedded objects · Novice</strong></dt>
			<dd>Incise the affected part. Clamp first if trained and the patient is bleeding. Use a second set of forceps, an improvised clamp, or an empty hand and choose <strong>Remove embedded objects</strong>. This also removes any clamps and retractors at the site. Close the incision afterward.</dd>
			<dt><strong>Relocate bones · Apprentice</strong></dt>
			<dd>Target a dislocated part and use bone forceps or an empty hand. No incision is needed. This step can be done through clothing.</dd>
			<dt><strong>Set bones · Journeyman</strong></dt>
			<dd>Incise the fractured part, clamp if needed, then retract. Use bone forceps or an empty hand to set the fracture. Remove the tools, close the incision, and let the patient rest. An existing fracture supplies the broken-bone state, so skip sawing.</dd>
			<dt><strong>Debride frostbitten tissue · Journeyman</strong></dt>
			<dd>Target the frostbitten part. Incise and retract, clamping as needed. Use a scalpel, improvised scalpel, or sharp item. Debridement removes the frostbite and deals a little damage. Remove the tools and close the site.</dd>
			<dt><strong>Tend bruises, burns, or both · Apprentice</strong></dt>
			<dd>Incise and clamp a part. Use a sewing needle, another set of forceps, or an improvised clamp to select <strong>Tend bruises</strong>, <strong>Tend burns</strong>, or <strong>Tend damage</strong>. Advanced and Expert menu variants share the Apprentice minimum. Select an available step matching the patient's damage. Treatment repeats while the step remains available and can deal damage on a fumble. Remove the clamp and close the site.</dd>
			<dt><strong>Bloodletting · Journeyman</strong></dt>
			<dd>Incise and clamp an arm or leg. Use a scalpel or sharp item to <strong>Cut vein</strong>, then click with an empty hand to <strong>Force out bad blood</strong>. This reduces toxin damage at the cost of blood. Remove the clamp and close the vein and incision. No extra reagent is required.</dd>
		</dl>
	"}

/datum/book_entry/surgery/transplants
	name = "04. Organs, Limbs, and Reconstruction"

/datum/book_entry/surgery/transplants/inner_book_html(mob/user)
	return {"
		<dl>
			<dt><strong>Organ removal and transplant · Journeyman</strong></dt>
			<dd>Target the organ's exact zone and incise, clamp as needed, and retract. For organs in the <strong>Skull</strong> or <strong>Chest</strong>, also saw the bone unless the site is already fractured. To remove an organ, use spare forceps, an improvised clamp, or an empty hand and choose the organ. To transplant, click with an intact organ that matches the zone and an empty organ slot. The eyes use one organ slot. Set any fracture before removing the tools and closing.</dd>
			<dt><strong>Mold organs · Journeyman</strong></dt>
			<dd>Prepare the site as for an organ transplant. At the chest or groin, use spare forceps, an improvised clamp, or an empty hand and choose <strong>Mold organs</strong>. This restores a missing organ supported by the patient's existing anatomy. It needs no donor organ. Set any fracture, remove the tools, and close.</dd>
			<dt><strong>Sever external organs · Novice</strong></dt>
			<dd>Incise the exact zone. Use a scalpel, saw, improvised saw, or another sharp tool, then choose the external part to remove. The tongue is also eligible. Close the site afterward.</dd>
			<dt><strong>Reshape face · Journeyman</strong></dt>
			<dd>Target the head. Incise, clamp, and retract. Use a scalpel, improvised scalpel, or a sharp item. Success repairs an existing disfigurement or offers a new name if the face is intact. Failure can disfigure the face. Remove the tools and close.</dd>
			<dt><strong>Amputation · Apprentice with an existing fracture, otherwise Journeyman</strong></dt>
			<dd>Target an arm, leg, or the head. Incise the site. If it is intact, clamp as needed, retract, and saw the bone first. Choose <strong>Amputate</strong> with a scalpel, saw, improvised saw, or sharp item. Treat the remaining wound and bleeding.</dd>
			<dt><strong>Replace an attached limb with a prosthetic · Journeyman</strong></dt>
			<dd>Target the attached arm or leg. Incise and retract, clamping as needed, then saw the bone if it is intact. Use a wooden or metal prosthetic for the same limb and side, and choose <strong>Replace limb</strong>. Check the new part for wounds.</dd>
			<dt><strong>Implant a missing limb · Journeyman</strong></dt>
			<dd>Target the missing arm, leg, or head. Click with a matching donor part or prosthetic and choose <strong>Implant limb</strong>. No incision is needed on a missing part. Necra's Vow requires the patient's own flesh, and Dullahan heads have additional compatibility checks.</dd>
			<dt><strong>Implant a taur body · Journeyman</strong></dt>
			<dd>Both legs must be absent. Target the leg area and use the taur body part to select <strong>Implant taur</strong>. Necra's Vow can reject a donor part. Check the new part for wounds.</dd>
			<dt><strong>Remove a prosthetic · Journeyman</strong></dt>
			<dd>Target the prosthetic arm or leg and use a saw, including the improvised saw. Choose <strong>Remove prosthetic</strong>. No incision is needed. A prosthetic can also be removed through a grab using Twist.</dd>
		</dl>
		<p>Wooden prosthetic arms and legs are made through Crafting. An artificer can make metal prosthetics. Activate an unshaped metal prosthetic in hand to pick the limb and side before attaching it. Prosthetic arms and legs also have their own direct attachment interaction on a matching missing limb.</p>
	"}

/datum/book_entry/surgery/chest
	name = "05. Rot, Lux, and Revival"

/datum/book_entry/surgery/chest/inner_book_html(mob/user)
	return {"
		<p>Target the <strong>Chest</strong> for these procedures. To open the chest for Lux or a leechtick, incise, clamp, retract, then saw the ribs unless already fractured. When done, set any fracture, recover the tools, and close the wound.</p>
		<dl>
			<dt><strong>Burn rot · Apprentice</strong></dt>
			<dd>Incise the chest. Use a heated cautery iron, a surgical multitool in Cautery mode, a psycross, or a lit torch. Choose <strong>Burn rot</strong>. This treats deadite rot and can burn the patient. Close the incision afterward and revive the patient separately if needed.</dd>
			<dt><strong>Excise black rot · Expert</strong></dt>
			<dd>Incise the chest. Clamp and retract if needed, then choose <strong>Excise black rot</strong> with a proper scalpel. Excising active Black Rot damages the patient, with less damage at higher Medicine. Remove any tools and close afterward.</dd>
			<dt><strong>Extract Lux · Expert</strong></dt>
			<dd>Open the chest of a living patient, then use a scalpel, improvised scalpel, or sharp item. The step produces one dose of impure Lux and leaves the donor devitalised. A donor whose Lux is already depleted or who resists extraction cannot provide it.</dd>
			<dt><strong>Infuse Lux · Expert</strong></dt>
			<dd>Open the chest and use Lux on an eligible corpse. Purify any impure Lux before trying to infuse it. A successful infusion consumes the dose. Treat severe injuries before revival. The revived patient may still need treatment.</dd>
			<dt><strong>Infuse Leechtick · Apprentice if the ribs are already fractured, otherwise Journeyman</strong></dt>
			<dd>Open the chest and use a bloated leech tick on an eligible corpse. Sawing intact ribs requires Journeyman. Success consumes the tick and leaves temporary aftereffects on the patient.</dd>
		</dl>
		<p>Both infusions require an eligible dead patient with a head, brain, heart, and a soul that can return. Treat severe damage first and cure the rot before trying to revive undead patients. A foreign brain blocks ordinary infusion.</p>
		<h3>Fulmenor chair · Expert Medicine</h3>
		<p>Buckle the body in, fill the chair with Reanimation Elixir, right-click to crank it to full charge, and middle-click to start. A normal attempt needs 50 units of elixir and the soul's agreement. Binding a foreign brain requires Master Medicine and a full 100-unit tank. The Zizo chair accepts Apprentice Medicine for ordinary reanimation.</p>
	"}

/datum/book_entry/surgery/constructs
	name = "06. Construct Surgery"

/datum/book_entry/surgery/constructs/inner_book_html(mob/user)
	return {"
		<p>Construct versions of surgery use <strong>Engineering</strong> instead of Medicine and take the same tool choices unless noted. Finish by removing clamps and retractors and stitching the hatch closed with a threaded needle. Cautery does not close a construct hatch.</p>
		<table>
			<thead><tr><th scope="col">Step or procedure</th><th scope="col">Engineering</th><th scope="col">What to do</th></tr></thead>
			<tbody>
				<tr><td>Uncover</td><td>Novice</td><td>Use a scalpel or sharp item to open the outer hatch.</td></tr>
				<tr><td>Secure cogs / Open inner-hatch</td><td>Apprentice</td><td>Use clamping tools to secure the cogs and retracting tools to open the inner hatch.</td></tr>
				<tr><td>Saw support structure</td><td>Journeyman</td><td>Uncover and open the hatch, then use one of the tools listed for sawing bone.</td></tr>
				<tr><td>Resecure internal support structure</td><td>Apprentice</td><td>Use bone forceps or an empty hand on a dislocated part.</td></tr>
				<tr><td>Set bones</td><td>Journeyman</td><td>Uncover and open the hatch over an unset fracture. Use bone forceps or an empty hand.</td></tr>
				<tr><td>Manipulate internal components / Mold auxiliary components</td><td>Journeyman</td><td>Uncover and open the hatch. For the chest or skull, also saw the support structure. Remove or mold components with the same tools as organ surgery. Use the matching component itself to insert it into an empty slot.</td></tr>
				<tr><td>Reshape face</td><td>Journeyman</td><td>Uncover and open the head hatch and secure the cogs. Use the face surgery tools from the reconstruction page.</td></tr>
				<tr><td>Sever external organs</td><td>Novice</td><td>Uncover the site and use a scalpel, saw, or other sharp item.</td></tr>
				<tr><td>Amputate</td><td>Apprentice if already fractured, otherwise Journeyman</td><td>Uncover the site and saw the support structure if intact. Use a scalpel, saw, or other sharp item for the amputation.</td></tr>
				<tr><td>Implant limb / Remove prosthetic</td><td>Journeyman</td><td>Apply the matching body part directly to a missing slot, or saw off a prosthetic arm or leg.</td></tr>
				<tr><td>Extract Lux</td><td>Expert</td><td>Uncover the chest, secure the cogs, open the hatch, and saw the support structure. Use the extraction tools from the previous page. Extracting Lux from a living construct kills it.</td></tr>
				<tr><td>Infuse Lux</td><td>Expert</td><td>Prepare the chest as for extraction and apply Lux to the eligible corpse. Purify any impure Lux first.</td></tr>
			</tbody>
		</table>
	"}
