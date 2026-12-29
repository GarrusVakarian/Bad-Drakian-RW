"""Match static outfit prompt lists to the choices in the read-only class preview."""

import re
from collections import Counter, defaultdict
from difflib import unified_diff
from pathlib import Path

JOBS = Path("code/modules/jobs")
OUTFIT = r"/datum/outfit/[\w/]+"
QUOTED = r'"((?:[^"\\]|\\.)*)"'
# Only compare flat lists of literal choices. Computed menus need manual review.
FLAT = rf'list\(\s*((?:{QUOTED}\s*,?\s*)+)\)'
MAPPED = rf'list\(\s*(?:{QUOTED}\s*=\s*(?:"[^"]*"|/[\w/]+|null)\s*,?\s*)+\)'
PROMPT = re.compile(
    r'\b(?:input|tgui_input_list|browser_input_list|prompt_paladin_choice|choose_outfit_option)\([^\n]*?'
    r'(?:\) as (?:anything|text) in |",\s*)(\w+)\s*[,)]?\s*$'
)


def prompts(text):
    for block in re.split(r"(?m)(?=^/(?!/))", text):
        outfit = re.match(rf"({OUTFIT})/(?:pre_equip|post_equip|choose_loadout)\(", block)
        if not outfit:
            continue
        # Multi-line literal declarations are common for helmets and equipment.
        block = re.sub(r"//[^\n]*", "", block)
        for pattern in (FLAT, MAPPED):
            block = re.sub(pattern, lambda m: m[0].replace("\n", " "), block)
        lists = {}
        for line in block.splitlines():
            line = line.strip()
            inline = re.search(rf"\bas (?:null\|)?anything in {FLAT}$", line)
            if inline and "input(" in line:
                options = re.findall(QUOTED, inline[1])
                if options != ["Yes", "No"]:
                    yield outfit[1], options
                continue
            assignment = re.fullmatch(rf"(?:var/(?:list/)?)?(\w+)\s*=\s*{FLAT}", line)
            if assignment:
                lists[assignment[1]] = re.findall(QUOTED, assignment[2])
            mapped = re.fullmatch(rf"(?:var/(?:list/)?)?(\w+)\s*=\s*{MAPPED}", line)
            if mapped:
                lists[mapped[1]] = re.findall(rf'{QUOTED}\s*=', line)
            prompt = PROMPT.search(line)
            # Personal history and cosmetic titles are not equipment choices.
            if prompt and prompt[1] in lists and prompt[1] not in ("wanted", "cosmetic_titles"):
                yield outfit[1], lists[prompt[1]]


def previews(text):
    result = {}
    for block in text.split("/datum/class_preview/proc/starting_spells")[0].split("\n\t\tif(")[1:]:
        paths, _, body = block.partition(")")
        options = [re.findall(QUOTED, match[1]) for match in re.finditer(FLAT, body)]
        for pairs in re.findall(r'list\(\s*((?:"[^"]*"\s*=\s*"[^"]*",\s*)+)\)', body):
            names = re.findall(QUOTED, pairs)
            options.append(names[::2])
            # Forester prompts include the skill in parentheses after each weapon.
            if all(value.startswith("Expert ") for value in names[1::2]):
                options.append([
                    f"{key} ({value.removeprefix('Expert ')})"
                    for key, value in zip(names[::2], names[1::2])
                ])
        for path in paths.split(", "):
            result[path] = options.copy()
    return result


# Static job_traits and traits_applied flow directly into the UI. Imperative grants
# need review because they may be conditional, inherited or internal-only.
REVIEWED = Path(__file__).with_name("class_preview_grants.txt")
GRANT = re.compile(r"\bADD_TRAIT\(\s*\w+\s*,\s*(TRAIT_\w+)\s*,")


def collect_grants(text, grants):
    proc = None
    for line in re.sub(r"/\*.*?\*/", "", text, flags=re.S).splitlines():
        line = line.partition("//")[0]
        if line.startswith("/"):
            proc = line.partition("(")[0].strip()
        if proc and proc.startswith(("/datum/job/", "/datum/outfit/", "/datum/advclass/")):
            grants[proc].update(GRANT.findall(line))


def check_grants(grants):
    # Count repeated grants separately, e.g. the same training in two weapon branches.
    current = []
    for proc, counts in sorted(grants.items()):
        if counts:
            labels = [name if n == 1 else f"{name}*{n}" for name, n in sorted(counts.items())]
            current.append(f"{proc} {' '.join(labels)}")
    reviewed = REVIEWED.read_text(encoding="utf-8").splitlines()
    if reviewed == current:
        print(f"{len(current)} class grant sources match the reviewed list")
        return True
    print("Review changed grants for the class preview. Update the affected summaries "
          "and the reviewed entries in tools/ci/class_preview_grants.txt.")
    print("\n".join(unified_diff(reviewed, current, "reviewed", "current", n=0, lineterm="")))
    return False


def main():
    preview = previews((JOBS / "class_preview_loadouts.dm").read_text(encoding="utf-8"))
    grants = defaultdict(Counter)
    failures = checked = 0
    for file in sorted((JOBS / "job_types").rglob("*.dm")):
        text = file.read_text(encoding="utf-8-sig", errors="replace")
        collect_grants(text, grants)
        for outfit, options in prompts(text):
            if len(options) < 2:
                continue
            checked += 1
            # Separate prompts can have identical choices (e.g. Amazon armors).
            remaining = preview.get(outfit, [])
            if options in remaining:
                remaining.remove(options)
            else:
                failures += 1
                print(f"{file}: update {outfit} in class_preview_loadouts.dm to match {options}")
    print(f"{checked} menus checked, {failures} inconsistent")
    return int(not check_grants(grants) or bool(failures) or not checked)


if __name__ == "__main__":
    raise SystemExit(main())
