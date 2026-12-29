// Polyfills and compatibility ------------------------------------------------
var decoder = decodeURIComponent || unescape;
if (!Array.prototype.includes) {
  Array.prototype.includes = function (thing) {
    for (var i = 0; i < this.length; i++) {
      if (this[i] == thing) return true;
    }
    return false;
  };
}
if (!String.prototype.trim) {
  String.prototype.trim = function () {
    return this.replace(/^[\s\uFEFF\xA0]+|[\s\uFEFF\xA0]+$/g, '');
  };
}

function send_stat_panel_message(type, data) {
  Byond.sendMessage(type, { generation: statPanelGeneration, data });
}

// Status panel implementation ------------------------------------------------
//status_tab_parts expects a list to be returned, to which we'll send a list within a list
//with just "loading" to not appear broken.
var status_tab_parts = [['Loading...']];
var stats_tab_parts = [];
var current_tab = null;
//mc_tab_parts expects a list to be returned, to which we'll send a list within a list
//with just "loading" to not appear broken.
var mc_tab_parts = [['Loading...']];
var href_token = null;
var verb_tabs = [];
var verbs = [['', '']]; // list with a list inside
var verbSearch = '';
var lastVerbCat = '';
var emoteFavourites = [];
var emoteFavouritesOnly = false;
var emoteStarsUnlocked = true;
var emoteStateLoaded = false;

function save_emote_state(key, value) {
  try {
    window.hubStorage.setItem(key, String(value));
  } catch (e) {}
}

function load_emote_state() {
  emoteStateLoaded = true;
  try {
    Promise.all([
      window.hubStorage.getItem('statbrowser-emote-stars'),
      window.hubStorage.getItem('statbrowser-emote-favourites-only'),
    ])
      .then(([stars, favouritesOnly]) => {
        emoteStarsUnlocked = stars !== 'false';
        emoteFavouritesOnly = favouritesOnly === 'true';
        if (is_emote_tab(current_tab)) draw_verbs(current_tab);
      })
      .catch(() => {});
  } catch (e) {}
}
var changelogUnread = false;
var ticketLink = null;
var sdql2 = [];
var permanent_tabs = []; // tabs that won't be cleared by wipes
var turfname = '';
var turfTab = 'Listed Turf';
var imageRetryDelay = 500;
var imageRetryLimit = 10;
var menu = document.getElementById('menu');
var statcontentdiv = document.getElementById('statcontent');
statcontentdiv.addEventListener('mouseover', (e) => {
  var item =
    e.target.closest && e.target.closest('.grid-item, .turf-entry');
  if (!item) return;
  var text = item.querySelector('.grid-item-text, .turf-name');
  item.classList.toggle(
    'truncated',
    !!text && text.scrollWidth > text.clientWidth,
  );
});
var southedimages = {};
var split_admin_tabs = false;

function admin_split_name(section) {
  return section === 'Preferences' ? 'Admin Prefs' : section;
}
//The 'default' tab that everyone should have, that we swap to if the tab you're on is deleted or anything similar.
var defaultTab = 'Round Info';

// Any BYOND commands that could result in the client's focus changing go through this
// to ensure that when we relinquish our focus, we don't do it after the result of
// a command has already taken focus for itself.
function run_after_focus(callback) {
  setTimeout(callback, 0);
}

function createStatusTab(name) {
  if (name.indexOf('.') != -1) {
    var splitName = name.split('.');
    if (split_admin_tabs && splitName[0] === 'Admin') name = admin_split_name(splitName[1]);
    else name = splitName[0];
  }
  if (document.getElementById(name) || name.trim() == '') {
    return;
  }
  if (!verb_tabs.includes(name) && !permanent_tabs.includes(name)) {
    return;
  }
  var button = document.createElement('DIV');
  button.onclick = function () {
    tab_change(name);
    this.blur();
    statcontentdiv.focus();
  };
  button.id = name;
  button.textContent = name === turfTab ? turfname : name;
  button.className = 'button';
  if (name == 'OOC' && changelogUnread) button.classList.add('unread');
  //ORDERING ALPHABETICALLY
  button.style.order =
    { 'Round Info': 1, Stats: 2, MC: 3 }[name] || name.charCodeAt(0);
  //END ORDERING
  menu.appendChild(button);
  reportTabsToByond();
}

function removeStatusTab(name) {
  if (!document.getElementById(name) || permanent_tabs.includes(name)) {
    return;
  }
  for (var i = verb_tabs.length - 1; i >= 0; --i) {
    if (verb_tabs[i] == name) {
      verb_tabs.splice(i, 1);
    }
  }
  menu.removeChild(document.getElementById(name));
  reportTabsToByond();
}

function sortVerbs() {
  verbs.sort((a, b) => {
    var selector = a[0] == b[0] ? 1 : 0;
    if (a[selector].toUpperCase() < b[selector].toUpperCase()) {
      return 1;
    } else if (a[selector].toUpperCase() > b[selector].toUpperCase()) {
      return -1;
    }
    return 0;
  });
}

function addPermanentTab(name) {
  if (!permanent_tabs.includes(name)) {
    permanent_tabs.push(name);
  }
  createStatusTab(name);
}

function removePermanentTab(name) {
  for (var i = permanent_tabs.length - 1; i >= 0; --i) {
    if (permanent_tabs[i] == name) {
      permanent_tabs.splice(i, 1);
    }
  }
  removeStatusTab(name);
}

function checkStatusTab() {
  for (var i = menu.children.length - 1; i >= 0; i--) {
    if (
      !verb_tabs.includes(menu.children[i].id) &&
      !permanent_tabs.includes(menu.children[i].id)
    ) {
      menu.removeChild(menu.children[i]);
    }
  }
}

function remove_verb(v) {
  var verb_to_remove = v; // to_remove = [verb:category, verb:name]
  for (var i = verbs.length - 1; i >= 0; i--) {
    var part_to_remove = verbs[i];
    if (part_to_remove[0] === verb_to_remove[0] && part_to_remove[1] === verb_to_remove[1]) {
      verbs.splice(i, 1);
    }
  }
}

function check_verbs() {
  for (var v = verb_tabs.length - 1; v >= 0; v--) {
    verbs_cat_check(verb_tabs[v]);
  }
}

function verbs_cat_check(cat) {
  if (cat === 'Admin' && ticketLink) return;
  var tabCat = cat;
  if (cat.indexOf('.') != -1) {
    var splitName = cat.split('.');
    if (split_admin_tabs && splitName[0] === 'Admin') tabCat = admin_split_name(splitName[1]);
    else tabCat = splitName[0];
  }
  var verbs_in_cat = 0;
  var verbcat = '';
  if (!verb_tabs.includes(tabCat)) {
    removeStatusTab(tabCat);
    return;
  }
  for (var v = 0; v < verbs.length; v++) {
    var part = verbs[v];
    verbcat = part[0];
    if (verbcat.indexOf('.') != -1) {
      var splitName = verbcat.split('.');
      if (split_admin_tabs && splitName[0] === 'Admin') verbcat = admin_split_name(splitName[1]);
      else verbcat = splitName[0];
    }
    if (verbcat != tabCat || verbcat.trim() == '') {
    } else {
      verbs_in_cat = 1;
      break; // we only need one
    }
  }
  if (verbs_in_cat != 1) {
    removeStatusTab(tabCat);
    if (current_tab == tabCat) tab_change(defaultTab);
  }
}

function wipe_verbs() {
  verbs = [['', '']];
  verb_tabs = [];
  checkStatusTab(); // remove all empty verb tabs
}

function update_verbs() {
  wipe_verbs();
  send_stat_panel_message('Update-Verbs');
}

var tabReportTimer = null;
function reportTabsToByond() {
  if (tabReportTimer !== null) return;
  tabReportTimer = setTimeout(() => {
    tabReportTimer = null;
    send_stat_panel_message('Sync-Tabs', Array.from(new Set(permanent_tabs.concat(verb_tabs))));
  }, 0);
}

function tab_change(tab) {
  if (tab == current_tab) return;
  if (document.getElementById(current_tab))
    document.getElementById(current_tab).className = 'button'; // disable active on last button
  if (current_tab === turfTab) reset_listed_turf_rows();
  current_tab = tab;
  set_byond_tab(tab);
  if (document.getElementById(tab))
    document.getElementById(tab).className = 'button active'; // make current button active
  var verb_tabs_thingy = verb_tabs.includes(tab);
  statcontentdiv.className = 'statcontent';
  if (tab == 'Round Info') {
    draw_status();
  } else if (tab == 'Stats') {
    draw_stats();
  } else if (tab == 'MC') {
    draw_mc();
  } else if (verb_tabs_thingy) {
    draw_verbs(tab);
  } else if (tab == 'Debug Stat Panel') {
    draw_debug();
  } else if (tab == 'SDQL2') {
    draw_sdql2();
  } else if (tab == turfTab) {
    statcontentdiv.textContent = "Loading...";
  } else {
    statcontentdiv.textContent = 'Loading...';
  }
}

function set_byond_tab(tab) {
  send_stat_panel_message('Set-Tab', { tab: tab });
}

function draw_debug() {
  statcontentdiv.textContent = '';
  var wipeverbstabs = document.createElement('div');
  var link = document.createElement('a');
  link.onclick = () => {
    wipe_verbs();
  };
  link.textContent = 'Wipe All Verbs';
  wipeverbstabs.appendChild(link);
  document.getElementById('statcontent').appendChild(wipeverbstabs);
  var wipeUpdateVerbsTabs = document.createElement('div');
  var updateLink = document.createElement('a');
  updateLink.onclick = () => {
    update_verbs();
  };
  updateLink.textContent = 'Wipe and Update All Verbs';
  wipeUpdateVerbsTabs.appendChild(updateLink);
  document.getElementById('statcontent').appendChild(wipeUpdateVerbsTabs);
  var text = document.createElement('div');
  text.textContent = 'Verb Tabs:';
  document.getElementById('statcontent').appendChild(text);
  var table1 = document.createElement('table');
  for (var i = 0; i < verb_tabs.length; i++) {
    var part = verb_tabs[i];
    // Hide subgroups except admin subgroups if they are split
    if (verb_tabs[i].lastIndexOf('.') != -1) {
      var splitName = verb_tabs[i].split('.');
      if (split_admin_tabs && splitName[0] === 'Admin') part = admin_split_name(splitName[1]);
      else continue;
    }
    var tr = document.createElement('tr');
    var td1 = document.createElement('td');
    td1.textContent = part;
    var a = document.createElement('a');
    a.onclick = ((part) => () => {
      removeStatusTab(part);
    })(part);
    a.textContent = ' Delete Tab ' + part;
    td1.appendChild(a);
    tr.appendChild(td1);
    table1.appendChild(tr);
  }
  document.getElementById('statcontent').appendChild(table1);
  var header2 = document.createElement('div');
  header2.textContent = 'Verbs:';
  document.getElementById('statcontent').appendChild(header2);
  var table2 = document.createElement('table');
  for (var v = 0; v < verbs.length; v++) {
    var part2 = verbs[v];
    var trr = document.createElement('tr');
    var tdd1 = document.createElement('td');
    tdd1.textContent = part2[0];
    var tdd2 = document.createElement('td');
    tdd2.textContent = part2[1];
    trr.appendChild(tdd1);
    trr.appendChild(tdd2);
    table2.appendChild(trr);
  }
  document.getElementById('statcontent').appendChild(table2);
  var text3 = document.createElement('div');
  text3.textContent = 'Permanent Tabs:';
  document.getElementById('statcontent').appendChild(text3);
  var table3 = document.createElement('table');
  for (var i = 0; i < permanent_tabs.length; i++) {
    var part3 = permanent_tabs[i];
    var trrr = document.createElement('tr');
    var tddd1 = document.createElement('td');
    tddd1.textContent = part3;
    trrr.appendChild(tddd1);
    table3.appendChild(trrr);
  }
  document.getElementById('statcontent').appendChild(table3);
}

let renderedStatusParts = [];
let statusTable;

// Fast path for periodic updates. Keep the calendar button, links and focus
// intact unless the shape of the data or one of the structured rows changes.
function update_status_rows() {
  if (
    statusTable?.parentNode !== statcontentdiv ||
    renderedStatusParts.length !== status_tab_parts.length ||
    statusTable.children.length !== status_tab_parts.length
  ) {
    return false;
  }
  const changes = [];
  for (let i = 0; i < status_tab_parts.length; i++) {
    const oldPart = renderedStatusParts[i];
    const newPart = status_tab_parts[i];
    if (oldPart === newPart) continue;
    const row = statusTable.children[i];
    if (typeof oldPart === 'string' && typeof newPart === 'string'
      && oldPart.trim() && newPart.trim()) {
      changes.push(() => { row.textContent = newPart; });
      continue;
    }
    if (Array.isArray(oldPart) && Array.isArray(newPart)) {
      if (oldPart.length === newPart.length &&
        oldPart.every((value, index) => value === newPart[index])) continue;
      if (oldPart[0] === 'load' && newPart[0] === 'load' &&
        oldPart.length === 4 && newPart.length === 4) {
        changes.push(() => {
          row.firstChild.textContent = newPart[2];
          const value = row.lastChild;
          value.className = 'load-' + newPart[1];
          value.textContent = newPart[3];
        });
        continue;
      }
    }
    return false;
  }
  for (const update of changes) update();
  renderedStatusParts = status_tab_parts;
  return true;
}

function draw_status() {
  if (!document.getElementById('Round Info')) {
    createStatusTab('Round Info');
    current_tab = 'Round Info';
  }
  if (update_status_rows()) return;
  statcontentdiv.textContent = '';
  let lastdiv;
  const table = document.createElement('table');
  for (let i = 0; i < status_tab_parts.length; i++) {
    const part = status_tab_parts[i];
    // status tab elements can be a simple string, or an array with instructions
    if (!Array.isArray(part)) {
      // if it's a string, just make a div and slap the text in it
      const div = document.createElement('div');
      lastdiv = div;
      if (part.trim() === '') {
        table.appendChild(document.createElement('br'));
      } else {
        div.textContent = part;
        table.appendChild(div);
      }
      continue;
    }

    // complex handling needed
    let div;
    const base = part[0].trim();
    if (base === 'calendar') {
      div = document.createElement('div');
      const button = document.createElement('button');
      button.type = 'button';
      button.className = 'calendar-button';
      button.textContent = part[1];
      button.onclick = () => send_stat_panel_message('Open-Calendar');
      div.appendChild(button);
      table.appendChild(div);
      lastdiv = div;
      continue;
    }
    if (base === 'tod') {
      div = document.createElement('div');
      lastdiv = div;
      const todText = part[2];
      let todWord;
      let todIdx;
      if (part[3]) {
        todWord = part[3];
        todIdx = todText.lastIndexOf(todWord);
      } else {
        todWord = part[1].charAt(0).toUpperCase() + part[1].slice(1);
        todIdx = todText.indexOf(todWord);
        if (todWord === 'Dae') todIdx = todText.indexOf(todWord, todIdx + 1);
      }
      if (todIdx === -1) {
        div.textContent = todText;
      } else {
        div.appendChild(document.createTextNode(todText.slice(0, todIdx)));
        const todSpan = document.createElement('span');
        todSpan.className = 'tod-' + part[1];
        todSpan.textContent = todWord;
        div.appendChild(todSpan);
        div.appendChild(
          document.createTextNode(todText.slice(todIdx + todWord.length)),
        );
      }
      table.appendChild(div);
      continue;
    }
    if (base === 'load' || base === 'god') {
      div = document.createElement('div');
      lastdiv = div;
      if (part[3] !== undefined) {
        div.appendChild(document.createTextNode(part[2]));
        const loadSpan = document.createElement('span');
        loadSpan.className = base + '-' + part[1];
        loadSpan.textContent = part[3];
        div.appendChild(loadSpan);
      } else {
        div.className = base + '-' + part[1];
        div.textContent = part[2];
      }
      table.appendChild(div);
      continue;
    }
    // 'same_line' = append the following content to the last div created
    // as a link, rather than creating a new div
    if (base === 'same_line') {
      const a = document.createElement('a');
      a.href = 'byond://?' + part[2];
      a.textContent = part[1];
      lastdiv.appendChild(a);
    } else {
      div = document.createElement('div');
      lastdiv = div;
    }

    // '' = newline
    if (base === '') {
      table.appendChild(document.createElement('br'));
      // 'img' = display an image with optional caption
    } else if (base === 'img') {
      if (part.length > 3) {
        const img_with_caption_table = document.createElement('table');
        const mainrow = document.createElement('tr');
        const img = document.createElement('img');
        img.src = part[1];
        img.alt = part[2];
        img.title = part[2];
        const img_td = document.createElement('td');
        img_td.appendChild(img);
        mainrow.appendChild(img_td);
        const caption_td = document.createElement('td');
        caption_td.textContent = part[3];
        caption_td.title = part.length > 4 ? part[4] : '';
        mainrow.appendChild(caption_td);
        img_with_caption_table.appendChild(mainrow);
        table.appendChild(img_with_caption_table);
      } else {
        const img = document.createElement('img');
        img.src = part[1];
        img.alt = part[2];
        div.appendChild(img);
        table.appendChild(div);
      }
      // default = interpret it as a link
    } else {
      div.textContent = part[0];
      if (part[2]) {
        const a = document.createElement('a');
        a.href = 'byond://?' + part[2];
        a.textContent = part[1];
        div.appendChild(a);
      }
      table.appendChild(div);
    }
  }
  document.getElementById('statcontent').appendChild(table);
  statusTable = table;
  renderedStatusParts = status_tab_parts;
}

function draw_mc() {
  statcontentdiv.textContent = '';
  statcontentdiv.className = 'mcstatcontent';
  var table = document.createElement('table');
  for (var i = 0; i < mc_tab_parts.length; i++) {
    var part = mc_tab_parts[i];
    var tr = document.createElement('tr');
    var td0 = document.createElement('td');
    td0.className = 'monospace';
    td0.textContent = part[0];
    var td1 = document.createElement('td');
    td1.textContent = part[1];
    var td2 = document.createElement('td');
    if (part[3]) {
      var a = document.createElement('a');
      a.href =
        'byond://?_src_=vars;admin_token=' + href_token + ';Vars=' + part[3];
      a.textContent = part[2];
      td2.appendChild(a);
    } else if (part[4]) {
      var a = document.createElement('a');
      a.href = '#';
      a.onclick = make_verb_onclick(part[4]);
      a.textContent = part[2];
      td2.appendChild(a);
    } else {
      td2.textContent = part[2];
    }
    tr.appendChild(td0);
    tr.appendChild(td1);
    tr.appendChild(td2);
    table.appendChild(tr);
  }
  document.getElementById('statcontent').appendChild(table);
}

function remove_tickets() {
  if (!ticketLink) return;
  ticketLink = null;
  if (current_tab === 'Admin') draw_verbs('Admin');
  verbs_cat_check('Admin');
}

function remove_sdql2() {
  if (sdql2) {
    sdql2 = [];
    removePermanentTab('SDQL2');
    if (current_tab == 'SDQL2') tab_change(defaultTab);
  }
  checkStatusTab();
}

function iconError(e) {
  if (current_tab != turfTab) {
    return;
  }
  // Retry only the failed node in place. Rebuilding the whole grid here used to
  // reset every node's data-attempts to 0, so the retry cap never accrued and N
  // dead icons spun up N full-grid rebuilds every tick. Keeping the node lets the
  // cap actually terminate.
  var node = e.target;
  var failedSrc = node.src;
  setTimeout(() => {
    if (current_tab != turfTab || !node.isConnected || node.src !== failedSrc || node.style.display === 'none') {
      return;
    }
    var current_attempts = Number(node.getAttribute('data-attempts')) || 0;
    if (current_attempts > imageRetryLimit) {
      return;
    }
    var src = node.src.split('#')[0].replace(/[?&]r=\d+$/, '');
    node.src = null;
    node.src =
      src + (src.indexOf('?') == -1 ? '?' : '&') + 'r=' + current_attempts;
    node.setAttribute('data-attempts', current_attempts + 1);
  }, imageRetryDelay);
}

function iconLoad(e) {
  var node = e.target;
  if (!/[?&]dir=(?!2(?:&|$))\d+/.test(node.src) || !icon_is_empty(node)) {
    return;
  }
  var src = node.src.replace(/([?&]dir=)\d+/, (match, key) => key + '2');
  southedimages[node.getAttribute('data-origin')] = src;
  node.src = src;
}

function icon_is_empty(img) {
  if (!img.naturalWidth || !img.naturalHeight) {
    return true;
  }
  try {
    var canvas = document.createElement('canvas');
    canvas.width = img.naturalWidth;
    canvas.height = img.naturalHeight;
    var context = canvas.getContext('2d');
    context.drawImage(img, 0, 0);
    var pixels = context.getImageData(0, 0, canvas.width, canvas.height).data;
    for (var i = 3; i < pixels.length; i += 4) {
      if (pixels[i]) {
        return false;
      }
    }
    return true;
  } catch (err) {
    return false;
  }
}

var turfDrag = null;

function turf_href(ref, e) {
  var href = 'byond://?src=' + ref;
  if (e.shiftKey) href += ';statpanel_item_shiftclick=1';
  if (e.ctrlKey) href += ';statpanel_item_ctrlclick=1';
  if (e.altKey) href += ';statpanel_item_altclick=1';
  return href;
}

function turf_button(e) {
  return e.button == 1 ? 'middle' : e.button == 2 ? 'right' : 'left';
}

function turf_icon_offset(e, target) {
  if (!target?.closest('.turf-furniture')) return '';
  // Names and row padding aim at the center, even when no preview is loaded.
  if (!target.classList.contains('turf-icon')) {
    return ';statpanel_item_x=0.500;statpanel_item_y=0.500';
  }
  var rect = target.getBoundingClientRect();
  var fx = (e.clientX - rect.left) / rect.width;
  var fy = 1 - (e.clientY - rect.top) / rect.height;
  if (fx < 0 || fx > 1 || fy < 0 || fy > 1) return '';
  return (
    ';statpanel_item_x=' + fx.toFixed(3) + ';statpanel_item_y=' + fy.toFixed(3)
  );
}

function turf_entry_at(e) {
  var el = document.elementFromPoint(e.clientX, e.clientY);
  return el && el.closest ? el.closest('.turf-entry') : null;
}

function end_turf_drag() {
  if (!turfDrag) return;
  document.body.classList.remove('turf-dragging');
  var over = document.querySelector('.turf-entry.drop-target');
  if (over) over.classList.remove('drop-target');
  turfDrag = null;
}

document.addEventListener('mousemove', (e) => {
  if (!turfDrag) return;
  if (!turfDrag.dragging) {
    if (
      Math.abs(e.clientX - turfDrag.x) + Math.abs(e.clientY - turfDrag.y) <
      5
    ) {
      return;
    }
    if (turfDrag.button == 'right') return;
    turfDrag.dragging = true;
    document.body.classList.add('turf-dragging');
  }
  var row = turf_entry_at(e);
  var old = document.querySelector('.turf-entry.drop-target');
  if (old && old != row) old.classList.remove('drop-target');
  if (row && row.dataset.ref && row.dataset.ref != turfDrag.ref) {
    row.classList.add('drop-target');
  }
});

document.addEventListener('mouseup', (e) => {
  if (!turfDrag) return;
  var drag = turfDrag;
  end_turf_drag();
  if (!drag.dragging) {
    window.location.href =
      turf_href(drag.ref, drag.event) +
      ';statpanel_item_click=' +
      drag.button +
      drag.offset;
    return;
  }
  var row = turf_entry_at(e);
  if (!row || !row.dataset.ref || row.dataset.ref == drag.ref) return;
  window.location.href =
    turf_href(drag.ref, drag.event) +
    ';statpanel_item_drop=' +
    row.dataset.ref +
    ';statpanel_item_button=' +
    drag.button +
    turf_icon_offset(e, document.elementFromPoint(e.clientX, e.clientY));
});

var turfSectionTitles = {
  mob: 'Creatures',
  furniture: 'Furniture',
  item: 'Items',
};

const turfRows = new Map();
const visibleTurfRows = new Set();
let turfEpoch = null;
let retiredTurfEpoch = -1;
let turfObserver;
let turfGrids;
let turfThumbnailTimer;
let lastTurfRequest = [];

function reset_listed_turf_rows() {
  end_turf_drag();
  if (turfEpoch != null) retiredTurfEpoch = Math.max(retiredTurfEpoch, turfEpoch);
  turfObserver?.disconnect();
  turfObserver = null;
  if (turfThumbnailTimer != null) clearTimeout(turfThumbnailTimer);
  turfThumbnailTimer = null;
  visibleTurfRows.clear();
  turfRows.clear();
  turfGrids = null;
  turfEpoch = null;
  lastTurfRequest = [];
}

function queue_turf_thumbnails() {
  if (turfThumbnailTimer != null || current_tab !== turfTab) return;
  turfThumbnailTimer = setTimeout(() => {
    turfThumbnailTimer = null;
    if (current_tab !== turfTab || turfEpoch == null) return;
    const refs = [...visibleTurfRows].filter(ref => turfRows.has(ref)).slice(0, 32);
    if (refs.length === lastTurfRequest.length &&
        refs.every((ref, i) => ref === lastTurfRequest[i])) return;
    lastTurfRequest = refs;
    send_stat_panel_message('Listed-Turf-Thumbnails', { epoch: turfEpoch, refs });
  }, 80);
}

function draw_listedturf() {
  if (turfGrids) return;
  statcontentdiv.textContent = '';
  const top = document.createElement('table');
  top.className = 'turf-grid';
  statcontentdiv.appendChild(top);
  turfGrids = { top };
  for (const [kind, title] of Object.entries(turfSectionTitles)) {
    const wrapper = document.createElement('div');
    wrapper.style.display = 'none';
    const heading = document.createElement('div');
    heading.className = 'turf-section-title';
    heading.textContent = title;
    const grid = document.createElement('div');
    grid.className = 'turf-grid';
    wrapper.append(heading, grid);
    statcontentdiv.appendChild(wrapper);
    turfGrids[kind] = grid;
  }
  if (typeof IntersectionObserver === 'function') {
    turfObserver = new IntersectionObserver(entries => {
      for (const entry of entries) {
        const ref = entry.target.dataset.ref;
        // Ignore late callbacks for a row that a newer snapshot removed.
        if (turfRows.get(ref)?.node !== entry.target) continue;
        if (entry.isIntersecting) visibleTurfRows.add(ref);
        else visibleTurfRows.delete(ref);
      }
      queue_turf_thumbnails();
    }, { root: statcontentdiv });
  }
}

function make_turf_entry(ref) {
  const node = document.createElement('div');
  node.oncontextmenu = e => e.preventDefault();
  const image = document.createElement('img');
  image.className = 'turf-icon';
  const name = document.createElement('span');
  image.draggable = false;
  image.onerror = iconError;
  image.onload = iconLoad;
  image.style.display = 'none';
  name.className = 'link turf-name';
  node.append(image, name);
  if (ref) {
    node.dataset.ref = ref;
    image.id = ref;
    node.onmousedown = e => {
      e.preventDefault();
      turfDrag = {
        ref,
        button: turf_button(e),
        event: { shiftKey: e.shiftKey, ctrlKey: e.ctrlKey, altKey: e.altKey },
        offset: turf_icon_offset(e, e.target),
        x: e.clientX,
        y: e.clientY,
        dragging: false,
      };
      return false;
    };
  }
  return { node, image, name, section: 'top' };
}

function update_turf_entry(entry, [name, , self, section]) {
  entry.section = section || 'top';
  entry.node.className =
    'turf-entry' +
    (self ? ' turf-self' : '') +
    (section === 'furniture' ? ' turf-furniture' : '');
  // Loadout names can include rendered Markdown. Keep the row and tooltip plain.
  if (name && name.includes('<')) {
    name = name.replace(/<\/?(?:font|b|i|u|s|strong|em|small|big|hr|ol|ul|li|h[1-6])(?:\s[^<>]*)?>/gi, '');
  }
  entry.node.setAttribute('data-fullname', name);
  entry.name.textContent = name;
}

function set_turf_thumbnail(entry, url) {
  const image = entry.image;
  if (url) {
    image.style.display = '';
    image.setAttribute('data-origin', url);
    image.setAttribute('data-attempts', '0');
    image.src = southedimages[url] || url;
  } else {
    image.style.display = 'none';
    image.removeAttribute('src');
  }
}

function remove_listedturf() {
  reset_listed_turf_rows();
  removePermanentTab(turfTab);
  checkStatusTab();
  if (current_tab == turfTab) tab_change(defaultTab);
}

function remove_mc() {
  removePermanentTab('MC');
  if (current_tab == 'MC') {
    tab_change(defaultTab);
  }
}

function draw_sdql2() {
  statcontentdiv.textContent = '';
  var table = document.createElement('table');
  for (var i = 0; i < sdql2.length; i++) {
    var part = sdql2[i];
    var tr = document.createElement('tr');
    var td1 = document.createElement('td');
    td1.textContent = part[0];
    var td2 = document.createElement('td');
    if (part[2]) {
      var a = document.createElement('a');
      a.href = 'byond://?src=' + part[2] + ';statpanel_item_click=left';
      a.textContent = part[1];
      td2.appendChild(a);
    } else {
      td2.textContent = part[1];
    }
    tr.appendChild(td1);
    tr.appendChild(td2);
    table.appendChild(tr);
  }
  document.getElementById('statcontent').appendChild(table);
}

function update_ticket_link(rows) {
  var row = rows[0];
  ticketLink.href = 'byond://?src=' + row[3] + ';statpanel_item_click=left';
  ticketLink.firstChild.textContent = row[1];
  var badge = ticketLink.lastChild;
  badge.hidden = !row[4];
  badge.textContent = row[4] ? row[4] + ' unhandled' : '';
  if (current_tab === 'Admin' && verbSearch) filterVerbs();
}

function is_emote_tab(cat) {
  return cat == 'Emotes';
}

function make_verb_onclick(command) {
  return (event) => {
    event.preventDefault();
    run_after_focus(() => {
      Byond.command(command);
    });
  };
}

function count_tab_verbs(cat) {
  var count = 0;
  for (var i = 0; i < verbs.length; i++) {
    var name = verbs[i][0];
    if (!verbs[i][1] || !name) continue;
    if (split_admin_tabs && name.lastIndexOf('.') != -1) {
      var splitName = name.split('.');
      if (splitName[0] === 'Admin') name = admin_split_name(splitName[1]);
    }
    if (
      name.lastIndexOf(cat, 0) != -1 &&
      (name.length == cat.length || name.charAt(cat.length) == '.')
    ) {
      count++;
    }
  }
  return count;
}

function draw_verbs(cat) {
  statcontentdiv.textContent = '';
  if (cat != lastVerbCat) {
    verbSearch = '';
    lastVerbCat = cat;
  }
  var verbSearchBox = document.createElement('input');
  verbSearchBox.type = 'text';
  verbSearchBox.className = 'verb-search';
  verbSearchBox.placeholder = 'Search verbs...';
  verbSearchBox.value = verbSearch;
  verbSearchBox.oninput = function () {
    verbSearch = this.value;
    filterVerbs();
  };
  var isEmotes = is_emote_tab(cat);
  var showSearch = cat === 'Preferences' || count_tab_verbs(cat) >= 20;
  if (!showSearch) {
    verbSearch = '';
  }
  if (isEmotes) {
    if (!emoteStateLoaded) load_emote_state();
    var toolbar = document.createElement('div');
    toolbar.className = 'emote-toolbar';
    var toggle = document.createElement('div');
    toggle.className = 'emote-page-toggle';
    var pages = [
      ['All', false],
      ['Favourites', true],
    ];
    for (var p = 0; p < pages.length; p++) {
      var pageButton = document.createElement('button');
      pageButton.type = 'button';
      pageButton.className =
        'grid-item-text' + (emoteFavouritesOnly == pages[p][1] ? ' active' : '');
      pageButton.textContent = pages[p][0];
      pageButton.onclick = ((onlyFavourites) => () => {
        emoteFavouritesOnly = onlyFavourites;
        save_emote_state('statbrowser-emote-favourites-only', onlyFavourites);
        draw_verbs(current_tab);
      })(pages[p][1]);
      toggle.appendChild(pageButton);
    }
    var lockButton = document.createElement('button');
    lockButton.type = 'button';
    lockButton.className =
      'grid-item-text emote-lock' + (emoteStarsUnlocked ? ' active' : '');
    lockButton.title = emoteStarsUnlocked
      ? 'Hide favourite buttons'
      : 'Show favourite buttons';
    var lockIcon = document.createElement('i');
    lockIcon.className = emoteStarsUnlocked ? 'fas fa-lock-open' : 'fas fa-lock';
    lockButton.appendChild(lockIcon);
    lockButton.onclick = () => {
      emoteStarsUnlocked = !emoteStarsUnlocked;
      save_emote_state('statbrowser-emote-stars', emoteStarsUnlocked);
      draw_verbs(current_tab);
    };
    toggle.appendChild(lockButton);
    toolbar.appendChild(toggle);
    if (showSearch) {
      toolbar.appendChild(verbSearchBox);
    }
    statcontentdiv.appendChild(toolbar);
  } else if (showSearch) {
    statcontentdiv.appendChild(verbSearchBox);
  }
  var table = document.createElement('div');
  var additions = {}; // additional sub-categories to be rendered
  table.className = 'grid-container';
  sortVerbs();
  if (split_admin_tabs && cat.lastIndexOf('.') != -1) {
    var splitName = cat.split('.');
    if (splitName[0] === 'Admin') cat = admin_split_name(splitName[1]);
  }
  verbs.reverse(); // sort verbs backwards before we draw
  for (var i = 0; i < verbs.length; ++i) {
    var part = verbs[i];
    var name = part[0];
    if (split_admin_tabs && name.lastIndexOf('.') != -1) {
      var splitName = name.split('.');
      if (splitName[0] === 'Admin') name = admin_split_name(splitName[1]);
    }
    var command = part[1];

    if (
      command &&
      name.lastIndexOf(cat, 0) != -1 &&
      (name.length == cat.length || name.charAt(cat.length) == '.')
    ) {
      var subCat = name.lastIndexOf('.') != -1 ? name.split('.')[1] : null;
      if (subCat && !additions[subCat]) {
        var newTable = document.createElement('div');
        newTable.className = 'grid-container';
        additions[subCat] = newTable;
      }

      if (isEmotes) {
        (subCat ? additions[subCat] : table).appendChild(make_emote_cell(command));
        continue;
      }
      var a = document.createElement('a');
      a.href = '#';
      a.onclick = make_verb_onclick(command.replace(/\s/g, '-'));
      a.className = 'grid-item';
      var label = command === '_Help-Controls' ? 'Help-Controls'
        : command === 'open-changelog' ? 'Open Changelog'
        : command;
      a.setAttribute('data-label', label);
      if (command == 'Changelog' && changelogUnread) a.classList.add('unread');
      var t = document.createElement('span');
      t.textContent = label;
      t.className = 'grid-item-text';
      a.appendChild(t);
      (subCat ? additions[subCat] : table).appendChild(a);
    }
  }

  if (cat === 'Admin' && ticketLink) {
    var heading = document.createElement('h3');
    heading.textContent = 'Tickets';
    var ticketGrid = document.createElement('div');
    ticketGrid.className = 'grid-container';
    ticketGrid.appendChild(ticketLink);
    statcontentdiv.appendChild(heading);
    statcontentdiv.appendChild(ticketGrid);
  }

  // Append base table to view
  var content = document.getElementById('statcontent');
  content.appendChild(table);

  for (var section in additions) {
    if (!Object.hasOwn(additions, section)) continue;
    var header = document.createElement('h3');
    header.textContent = section;
    var before = cat === 'IC' && section === 'Role Unique' ? table : null;
    content.insertBefore(header, before);
    content.insertBefore(additions[section], before);
  }
  filterVerbs();
}

function make_emote_cell(command) {
  var favourite = emoteFavourites.includes(command);
  var cell = document.createElement('div');
  cell.className = 'grid-item emote-cell';
  cell.setAttribute('data-label', command);
  var a = document.createElement('a');
  a.href = '#';
  a.className = 'grid-item-text emote-item-name';
  a.title = command;
  a.textContent = command;
  a.onclick = make_verb_onclick(command.replace(/\s/g, '-'));
  cell.appendChild(a);
  if (!emoteStarsUnlocked) return cell;
  var star = document.createElement('button');
  star.type = 'button';
  star.className = 'emote-star' + (favourite ? ' active' : '');
  star.title = favourite ? 'Remove from favourites' : 'Add to favourites';
  star.setAttribute('aria-pressed', favourite ? 'true' : 'false');
  star.textContent = '\u2605';
  star.onclick = function () {
    send_stat_panel_message('Emote-Favourite', { name: command });
  };
  cell.appendChild(star);
  return cell;
}

function filterVerbs() {
  var q = (verbSearch || '').toLowerCase();
  var items = document
    .getElementById('statcontent')
    .getElementsByClassName('grid-item');
  for (var i = 0; i < items.length; i++) {
    var label = items[i].getAttribute('data-label') || items[i].textContent;
    var show = !q || label.toLowerCase().indexOf(q) !== -1;
    if (
      show &&
      emoteFavouritesOnly &&
      items[i].classList.contains('emote-cell') &&
      !emoteFavourites.includes(label)
    ) {
      show = false;
    }
    items[i].style.display = show ? '' : 'none';
  }
  var sections = document
    .getElementById('statcontent')
    .getElementsByTagName('h3');
  for (var s = 0; s < sections.length; s++) {
    var grid = sections[s].nextElementSibling;
    if (!grid) continue;
    var anyShown = false;
    for (var c = 0; c < grid.children.length; c++) {
      if (grid.children[c].style.display != 'none') {
        anyShown = true;
        break;
      }
    }
    sections[s].style.display = anyShown ? '' : 'none';
    grid.style.display = anyShown ? '' : 'none';
  }
}

function set_theme(which) {
  if (which == 'light') {
    document.body.className = '';
    document.documentElement.className = 'light';
  } else if (which == 'dark') {
    document.body.className = 'dark';
    document.documentElement.className = 'dark';
  }
}

function set_font_size(size) {
  document.documentElement.style.setProperty('font-size', size);
}

function set_tab_font_size(size) {
  document.documentElement.style.setProperty('--tab-font-size', size);
}

function set_verb_font_size(size) {
  document.documentElement.style.setProperty('--verb-font-size', size);
}

function set_tabs_style(style) {
  if (style == 'default') {
    menu.classList.add('menu-wrap');
    menu.classList.remove('tabs-classic');
  } else if (style == 'classic') {
    menu.classList.add('menu-wrap');
    menu.classList.add('tabs-classic');
  } else if (style == 'scrollable') {
    menu.classList.remove('menu-wrap');
    menu.classList.remove('tabs-classic');
  }
}

function restoreFocus() {
  if (document.activeElement && document.activeElement.tagName === 'INPUT') {
    return;
  }
  run_after_focus(() => {
    Byond.winset('map', {
      focus: true,
    });
  });
}

function getCookie(cname) {
  var name = cname + '=';
  var ca = document.cookie.split(';');
  for (var i = 0; i < ca.length; i++) {
    var c = ca[i];
    while (c.charAt(0) == ' ') c = c.substring(1);
    if (c.indexOf(name) === 0) {
      return decoder(c.substring(name.length, c.length));
    }
  }
  return '';
}

function add_verb_list(payload, redraw = true) {
  var seen = new Set(verbs.map((part) => part.join('\u0000')));
  var redrawCurrent = false;
  for (var part of payload) {
    if (!part[0] || !part[1]) continue;
    var key = part.join('\u0000');
    if (seen.has(key)) continue;
    seen.add(key);
    var category = part[0];
    if (category.includes('.')) {
      var splitName = category.split('.');
      category = split_admin_tabs && splitName[0] === 'Admin'
        ? admin_split_name(splitName[1]) : splitName[0];
    }
    verbs.push(part);
    if (!verb_tabs.includes(category)) {
      verb_tabs.push(category);
      createStatusTab(category);
    }
    redrawCurrent ||= current_tab === category;
  }
  sortVerbs();
  if (redraw && redrawCurrent) draw_verbs(current_tab);
}

document.addEventListener('mouseup', restoreFocus);
document.addEventListener('keyup', restoreFocus);
document.addEventListener(
  'wheel',
  (e) => {
    if (e.ctrlKey) {
      e.preventDefault();
    }
  },
  { passive: false },
);

if (!current_tab) {
  addPermanentTab(defaultTab);
  tab_change(defaultTab);
}

Byond.subscribeTo('remove_verb_list', (v) => {
  var to_remove = v;
  for (var i = 0; i < to_remove.length; i++) {
    remove_verb(to_remove[i]);
  }
  check_verbs();
  sortVerbs();
  if (verb_tabs.includes(current_tab)) draw_verbs(current_tab);
});

// passes a 2D list of (verbcategory, verbname) creates tabs and adds verbs to respective list
// example (IC, Say)
Byond.subscribeTo('init_verbs', (payload) => {
  split_admin_tabs = !!payload.split_admin_tabs;
  wipe_verbs();
  add_verb_list(payload.verblist || [], false);
  if (ticketLink) ensure_admin_tab();
  if (verb_tabs.includes(current_tab)) {
    document.getElementById(current_tab)?.classList.add('active');
    draw_verbs(current_tab);
  } else if (!permanent_tabs.includes(current_tab)) {
    tab_change(defaultTab);
  }
  reportTabsToByond();
});

Byond.subscribeTo('update_stat', (payload) => {
  status_tab_parts = [];

  var parsed = payload.global_data || [];

  for (var i = 0; i < parsed.length; i++)
    if (parsed[i] != null) status_tab_parts.push(parsed[i]);

  if (payload.ping_str) status_tab_parts.push(payload.ping_str);

  parsed = payload.other_str || [];

  for (var i = 0; i < parsed.length; i++)
    if (parsed[i] != null) status_tab_parts.push(parsed[i]);

  if (current_tab == 'Round Info') {
    draw_status();
  } else if (current_tab == 'Debug Stat Panel') {
    draw_debug();
  }
});

function draw_stats() {
  statcontentdiv.textContent = '';
  var table = document.createElement('table');
  for (var i = 0; i < stats_tab_parts.length; i++) {
    var div = document.createElement('div');
    var text = stats_tab_parts[i];
    var idx = text.indexOf(':');
    if (idx === -1) {
      div.textContent = text;
    } else {
      var label = text.substring(0, idx);
      var span = document.createElement('span');
      span.className = 'stat-label stat-label-' + label.trim().toLowerCase();
      span.textContent = label + ':';
      div.appendChild(span);
      div.appendChild(document.createTextNode(text.substring(idx + 1)));
    }
    table.appendChild(div);
  }
  document.getElementById('statcontent').appendChild(table);
}

Byond.subscribeTo('update_stats', (payload) => {
  stats_tab_parts = payload;
  if (current_tab == 'Stats') {
    draw_stats();
  }
});

Byond.subscribeTo('add_stats_tab', () => {
  addPermanentTab('Stats');
});

Byond.subscribeTo('remove_stats_tab', () => {
  removePermanentTab('Stats');
  if (current_tab == 'Stats') {
    tab_change(defaultTab);
  }
});

Byond.subscribeTo('update_mc', (payload) => {
  mc_tab_parts = payload.mc_data;
  mc_tab_parts.splice(0, 0, ['', 'Location:', payload.coord_entry]);

  if (!verb_tabs.includes('MC')) {
    verb_tabs.push('MC');
  }

  createStatusTab('MC');

  if (current_tab == 'MC') {
    draw_mc();
  }
});

Byond.subscribeTo('create_debug', () => {
  if (!document.getElementById('Debug Stat Panel')) {
    addPermanentTab('Debug Stat Panel');
  } else {
    removePermanentTab('Debug Stat Panel');
  }
});

Byond.subscribeTo('create_listedturf', (TN) => {
  reset_listed_turf_rows();
  turfname = TN;
  addPermanentTab(turfTab);
  tab_change(turfTab);
  statcontentdiv.textContent = "Loading...";
});

Byond.subscribeTo('remove_admin_tabs', () => {
  href_token = null;
  remove_mc();
  remove_tickets();
  remove_sdql2();
});

Byond.subscribeTo('update_listedturf', ({ epoch, changed, removed, order }) => {
  if (current_tab !== turfTab) return;
  if (turfEpoch !== epoch) {
    if (epoch <= retiredTurfEpoch || (turfEpoch != null && epoch < turfEpoch) ||
        !order || order.length !== changed.length || removed.length) return;
    reset_listed_turf_rows();
    turfEpoch = epoch;
    draw_listedturf();
  }
  for (const id of removed) {
    const row = turfRows.get(id);
    if (!row) continue;
    if (turfDrag?.ref === id) end_turf_drag();
    turfObserver?.unobserve(row.node);
    visibleTurfRows.delete(id);
    turfRows.delete(id);
    row.node.remove();
  }
  for (const [id, part] of changed) {
    let row = turfRows.get(id);
    if (!row) {
      row = make_turf_entry(part[1]);
      turfRows.set(id, row);
      if (part[1]) turfObserver?.observe(row.node);
    }
    update_turf_entry(row, part);
  }
  if (order) {
    const previousRows = new Map();
    for (const id of order) {
      const row = turfRows.get(id);
      if (!row) continue;
      const grid = turfGrids[row.section] || turfGrids.top;
      const previous = previousRows.get(grid);
      const next = previous ? previous.nextSibling : grid.firstChild;
      if (row.node !== next) grid.insertBefore(row.node, next);
      previousRows.set(grid, row.node);
    }
    for (const kind of Object.keys(turfSectionTitles)) {
      const grid = turfGrids[kind];
      grid.parentNode.style.display = grid.firstChild ? '' : 'none';
    }
  }
  if (removed.length) queue_turf_thumbnails();
});

Byond.subscribeTo('update_listedturf_thumbnails', ({ epoch, changed }) => {
  if (current_tab !== turfTab || epoch !== turfEpoch) return;
  for (const [ref, url] of changed) {
    const row = turfRows.get(ref);
    if (row) set_turf_thumbnail(row, url);
  }
});

Byond.subscribeTo('update_split_admin_tabs', (status) => {
  status = status == true;

  if (split_admin_tabs !== status) {
    if (split_admin_tabs === true) {
      removeStatusTab('Special');
      removeStatusTab('Admin Prefs');
    }
    update_verbs();
  }
  split_admin_tabs = status;
});

function ensure_admin_tab() {
  if (!verb_tabs.includes('Admin')) {
    verb_tabs.push('Admin');
    createStatusTab('Admin');
  }
}

Byond.subscribeTo('add_admin_tabs', (payload) => {
  href_token = payload.href_token;
  if (payload.mc) {
    addPermanentTab('MC');
  } else {
    remove_mc();
  }
  if (payload.tickets) {
    if (!ticketLink) {
      ticketLink = document.createElement('a');
      ticketLink.className = 'grid-item';
      ticketLink.style.gridColumn = '1 / -1';
      var label = document.createElement('span');
      label.className = 'grid-item-text';
      ticketLink.appendChild(label);
      var badge = document.createElement('span');
      badge.className = 'ticket-badge';
      ticketLink.appendChild(badge);
      ensure_admin_tab();
      if (current_tab === 'Admin') draw_verbs('Admin');
    }
    update_ticket_link(payload.tickets);
  } else {
    remove_tickets();
  }
});

Byond.subscribeTo('update_sdql2', (S) => {
  sdql2 = S;
  if (sdql2.length > 0 && !verb_tabs.includes('SDQL2')) {
    verb_tabs.push('SDQL2');
    addPermanentTab('SDQL2');
  }
  if (current_tab == 'SDQL2') {
    draw_sdql2();
  }
});

Byond.subscribeTo('update_tickets', (T) => {
  if (ticketLink) update_ticket_link(T);
});

Byond.subscribeTo('remove_listedturf', remove_listedturf);

Byond.subscribeTo('remove_sdql2', remove_sdql2);

Byond.subscribeTo('remove_mc', remove_mc);

Byond.subscribeTo('add_verb_list', add_verb_list);

function set_changelog_unread(unread) {
  changelogUnread = unread;
  var oocTab = document.getElementById('OOC');
  if (oocTab) oocTab.classList.toggle('unread', unread);
  if (current_tab == 'OOC') draw_verbs(current_tab);
}

Byond.subscribeTo('unread_changelog', () => set_changelog_unread(true));
Byond.subscribeTo('read_changelog', () => set_changelog_unread(false));

Byond.subscribeTo('emote_panel_data', (payload) => {
  emoteFavourites = Array.isArray(payload.favourites) ? payload.favourites : [];
  if (current_tab && is_emote_tab(current_tab)) {
    draw_verbs(current_tab);
  }
});

Byond.subscribeTo('set_theme', (payload) => set_theme(payload));

set_theme('dark');

send_stat_panel_message('Stat-Panel-Ready');
