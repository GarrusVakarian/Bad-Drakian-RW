document.addEventListener('DOMContentLoaded', function () {
	'use strict';

	var results = document.getElementById('log-results');
	var pov = results.classList.contains('pov');
	var rows = Array.prototype.slice.call(results.querySelectorAll(pov ? '.blk > .row:not(.plc)' : '.log-entry'));
	if (pov && !rows.length) return; // Generation prompt, cooldown or empty timeline.

	var compact = document.getElementById('log-compact');
	var mode = document.getElementById('log-copy-mode');
	var format = document.getElementById('log-format');
	var chronological = document.getElementById('log-chronological');
	var copyResults = document.getElementById('log-copy-results');
	var copySelected = document.getElementById('log-copy-selected');
	var selectAll = document.getElementById('log-select-all');
	var selection = document.getElementById('log-selection');
	var selectionCount = document.getElementById('log-selection-count');
	var status = document.getElementById('log-copy-status');
	var fallback = document.getElementById('log-copy-fallback');
	var mask = document.getElementById('povhck');
	var newestFirst = true;
	var anchor = null;
	var generation = 0;
	var timer;
	var filter;
	document.getElementById('log-copy-tools').hidden = false;
	if (pov) copyResults.textContent = 'Copy page results';

	// Read only event fields. Neither a row's textContent (both ckey variants) nor its
	// title (possibly shortened, or unmasked) is a clipboard representation.
	function eventText(node, includeRoster) {
		if (!node) return '';
		var text = '';
		for (var part = node.firstChild; part; part = part.nextSibling) {
			if (part.nodeType === 3) {
				text += part.nodeValue;
			} else if (part.nodeType === 1) {
				if (part.classList.contains('ck')) {
					if (!mask || !mask.checked) text += part.textContent;
				} else if (part.classList.contains('ckh')) {
					if (mask && mask.checked) text += '*';
				} else if (includeRoster || (!part.hidden && part.style.display !== 'none')) {
					text += eventText(part, includeRoster);
				}
			}
		}
		return text;
	}

	function formatEntry(row, style) {
		if (style === 'raw' && !pov) return row.originalText;
		var key = pov ? eventText(row.querySelector('.log-key')) : row.logKey;
		var stamp = key.match(/^\[[^\]]+\] /);
		var prefix = stamp ? stamp[0] : '';
		var meta = key.substring(prefix.length);
		var kind = pov ? row.getAttribute('data-kind') : row.querySelector('.log-kind').textContent;
		var raw = style === 'raw';
		var message = eventText(row.querySelector(raw && pov ? '.log-prose' : '.log-message'));
		if (style === 'compact') {
			var character = meta.match(/(?:\/|\*)\(([^)]+)\)/);
			return prefix + '[' + kind + '] ' + (character ? character[1] + ': ' : '') + message;
		}
		// Only Raw includes collapsed rosters. Account masking still applies inside them.
		message += eventText(row.querySelector('.log-witnesses'), raw);
		return raw ? key + '\n' + message : prefix + '[' + kind + '] ' + meta + ' — ' + message;
	}

	function invalidateCopy() {
		// A late clipboard rejection must never put an old, unmasked selection back on screen.
		generation++;
		fallback.hidden = true;
		fallback.value = '';
		status.textContent = '';
	}

	function copyText(text, button, size) {
		invalidateCopy();
		var request = generation;
		function copied() {
			if (request !== generation) return;
			status.textContent = 'Copied ' + size + (size === 1 ? ' entry.' : ' entries.');
			if (button.classList.contains('log-copy')) {
				button.textContent = 'Copied';
				setTimeout(function () { button.textContent = 'Copy'; }, 1600);
			}
		}
		function manualCopy() {
			if (request !== generation) return;
			fallback.value = text;
			fallback.hidden = false;
			fallback.focus();
			fallback.select();
			try {
				if (document.execCommand('copy')) {
					fallback.hidden = true;
					fallback.value = '';
					button.focus();
					copied();
					return;
				}
			} catch (error) {
				// Keep the selection for Ctrl+C.
			}
			status.textContent = 'Press Ctrl+C to copy the selected text.';
		}
		try {
			if (navigator.clipboard && navigator.clipboard.writeText) {
				navigator.clipboard.writeText(text).then(copied, manualCopy);
				return;
			}
		} catch (error) {
			// Some browser controls throw instead of returning a rejected promise.
		}
		manualCopy();
	}

	function visible(row) {
		return !row.hidden && !row.parentNode.hidden && row.style.display !== 'none';
	}

	function updateSelection() {
		invalidateCopy();
		var total = 0;
		var selected = 0;
		rows.forEach(function (row) {
			var show = visible(row);
			if (show) total++;
			if (!row.logBox) return;
			if (!show || selection.hidden) row.logBox.checked = false;
			row.classList.toggle('log-selected', row.logBox.checked);
			if (row.logBox.checked) selected++;
		});
		if (anchor && !visible(anchor)) anchor = null;
		selectAll.checked = total > 0 && total === selected;
		selectAll.indeterminate = selected > 0 && selected < total;
		selectAll.disabled = copyResults.disabled = !total;
		copySelected.disabled = !selected;
		selectionCount.textContent = selected + ' of ' + total + ' selected';
	}

	function flushFilter() {
		if (timer) filter();
	}

	// Even hidden account IDs can occur in HTML class names and links. Keep native
	// drag-copy plain text too, and leave selections in form fields to the browser.
	document.addEventListener('copy', function (event) {
		if (!event.clipboardData || /^(INPUT|TEXTAREA)$/.test(event.target.tagName) || document.activeElement === fallback) return;
		var selected = window.getSelection();
		if (!selected || !selected.rangeCount || selected.isCollapsed || !selected.getRangeAt(0).intersectsNode(results)) return;
		flushFilter();
		event.preventDefault();
		event.clipboardData.setData('text/plain', selected.toString());
	});

	function copyRows(selectedOnly) {
		flushFilter();
		var entries = rows.filter(function (row) {
			return visible(row) && (!selectedOnly || (row.logBox && row.logBox.checked));
		});
		if (!entries.length) return;
		if (chronological.checked && newestFirst) entries.reverse();
		var text = entries.map(function (row) { return formatEntry(row, format.value); });
		copyText(text.join('\n'), selectedOnly ? copySelected : copyResults, entries.length);
	}

	function showSummary(row) {
		if (!row.logSummary) {
			row.logSummary = document.createElement('span');
			row.logSummary.className = 'log-summary';
			row.appendChild(row.logSummary);
		}
		row.logSummary.textContent = formatEntry(row, 'compact');
	}

	compact.onclick = function () {
		var enabled = results.classList.toggle('compact');
		compact.setAttribute('aria-pressed', String(enabled));
		rows.forEach(function (row) {
			if (enabled) showSummary(row);
			else if (row.logSummary) row.logSummary.textContent = '';
		});
		invalidateCopy();
	};

	function toggleRow(event) {
		flushFilter();
		var row = this.parentNode;
		if (!visible(row)) return;
		if (event.shiftKey && anchor) {
			var start = rows.indexOf(anchor);
			var end = rows.indexOf(row);
			var checked = this.checked;
			rows.slice(Math.min(start, end), Math.max(start, end) + 1).forEach(function (item) {
				if (visible(item)) item.logBox.checked = checked;
			});
		}
		anchor = row;
		updateSelection();
	}

	mode.onclick = function () {
		flushFilter();
		selection.hidden = !selection.hidden;
		mode.setAttribute('aria-pressed', String(!selection.hidden));
		results.classList.toggle('selecting', !selection.hidden);
		anchor = null;
		rows.forEach(function (row) {
			if (row.logBox) return;
			var box = document.createElement('input');
			box.type = 'checkbox';
			box.className = 'log-select';
			box.setAttribute('aria-label', 'Select log entry');
			box.onclick = toggleRow;
			row.insertBefore(box, row.firstChild);
			row.logBox = box;
		});
		updateSelection();
	};
	selectAll.onclick = function () {
		var checked = selectAll.checked;
		flushFilter();
		anchor = null;
		rows.forEach(function (row) { row.logBox.checked = checked && visible(row); });
		updateSelection();
	};
	copyResults.onclick = function () { copyRows(false); };
	copySelected.onclick = function () { copyRows(true); };
	format.onchange = function () {
		invalidateCopy();
		document.getElementById('log-raw-note').hidden = format.value !== 'raw';
	};
	chronological.onchange = invalidateCopy;

	if (pov) {
		// povApply runs after every filter or highlight change. Initial preferences
		// may already have been restored inline before DOMContentLoaded.
		var lastMask = mask.checked;
		window.logVisibilityChanged = function () {
			if (lastMask !== mask.checked && results.classList.contains('compact')) rows.forEach(showSummary);
			lastMask = mask.checked;
			updateSelection();
		};
		updateSelection();
		return;
	}

	var search = document.getElementById('log-search');
	var highlight = document.getElementById('log-highlight');
	var from = document.getElementById('log-from');
	var to = document.getElementById('log-to');
	var sort = document.getElementById('log-sort');
	var count = document.getElementById('log-count');
	var hint = document.getElementById('log-hint');
	var defaultHint = hint.textContent;
	var empty = document.getElementById('log-empty');
	var groups = Array.prototype.slice.call(results.querySelectorAll('.log-group'));
	// Cache text once, before Original/Copy add controls. Include collapsed witness names.
	rows.forEach(function (row) {
		var day = row.parentNode.firstElementChild.textContent;
		var time = row.querySelector('.log-time').textContent;
		var key = (time ? '[' + day + ' ' + time + '] ' : '') + row.querySelector('.log-meta').textContent;
		var message = row.querySelector('.log-message').textContent;
		var kind = row.querySelector('.log-kind').textContent;
		var witnesses = row.querySelector('.log-witnesses');
		row.logKey = key;
		row.originalText = key + '\n' + message + (witnesses ? witnesses.textContent : '');
		row.logText = (kind + ' ' + row.originalText).toLowerCase();
		row.logTime = time;
	});

	// A minute-only upper bound includes that entire minute. A range can span midnight.
	function timeBound(input, seconds) {
		var value = input.value.trim();
		if (/^\d{4}$/.test(value)) value = value.slice(0, 2) + ':' + value.slice(2);
		var valid = !value || /^([01]\d|2[0-3]):[0-5]\d(:[0-5]\d)?$/.test(value);
		input.setAttribute('aria-invalid', String(!valid));
		if (!valid) return null;
		return value.length === 5 ? value + seconds : value;
	}

	filter = function () {
		clearTimeout(timer);
		timer = null;
		var start = timeBound(from, ':00');
		var end = timeBound(to, ':59');
		var invalid = start === null || end === null;
		var query = search.value.trim().toLowerCase();
		var mark = highlight.value.trim().toLowerCase();
		var visible = 0;
		var marked = 0;
		groups.forEach(function (group) { group.hasMatches = false; });
		rows.forEach(function (row) {
			var time = row.logTime;
			var inRange = invalid || (!start && !end) || (time && (
				start && end && start > end
					? time >= start || time <= end
					: (!start || time >= start) && (!end || time <= end)
			));
			var show = !!inRange && row.logText.indexOf(query) !== -1;
			var matched = show && !!mark && row.logText.indexOf(mark) !== -1;
			if (row.hidden === show) row.hidden = !show;
			row.classList.toggle('log-match', matched);
			if (show) {
				visible++;
				row.parentNode.hasMatches = true;
			}
			if (matched) marked++;
		});
		groups.forEach(function (group) { group.hidden = !group.hasMatches; });
		empty.hidden = visible > 0;
		empty.textContent = rows.length ? 'No entries match these filters.' : 'No entries in this view.';
		count.textContent = visible + ' of ' + rows.length + (rows.length === 1 ? ' entry' : ' entries')
			+ (mark ? ' \u00b7 ' + marked + ' highlighted' : '');
		hint.textContent = invalid ? 'Time filter paused. Use HH:MM or HH:MM:SS.'
			: start && end && start > end ? 'Range crosses midnight.' : defaultHint;
		results.scrollTop = 0;
		updateSelection();
	};

	[search, highlight, from, to].forEach(function (input) {
		input.addEventListener('input', function () {
			clearTimeout(timer);
			invalidateCopy();
			timer = setTimeout(filter, 120);
		});
	});
	document.getElementById('log-clear').onclick = function () {
		search.value = highlight.value = from.value = to.value = '';
		filter();
		search.focus();
	};
	sort.onclick = function () {
		newestFirst = !newestFirst;
		rows.reverse();
		invalidateCopy();
		sort.textContent = newestFirst ? 'Newest first \u2193' : 'Oldest first \u2191';
		var ordered = document.createDocumentFragment();
		groups.reverse().forEach(function (group) {
			ordered.appendChild(group);
			Array.prototype.slice.call(group.querySelectorAll('.log-entry')).reverse().forEach(function (row) {
				group.appendChild(row);
			});
		});
		results.insertBefore(ordered, empty);
		results.scrollTop = 0;
	};

	function originalField(row) {
		var field = row.querySelector('.log-original');
		if (!field) {
			field = document.createElement('textarea');
			field.readOnly = true;
			field.rows = 3;
			field.className = 'log-original';
			field.setAttribute('aria-label', 'Original log entry');
			field.value = row.originalText;
			field.hidden = true;
			row.querySelector('.log-body').appendChild(field);
		}
		return field;
	}

	results.addEventListener('click', function (event) {
		var button = event.target;
		if (button.tagName !== 'BUTTON') return;
		var row = button.parentNode;
		while (row !== results && !row.classList.contains('log-entry')) row = row.parentNode;
		if (row === results) return;
		if (button.classList.contains('log-details')) {
			var field = originalField(row);
			field.hidden = !field.hidden;
			button.setAttribute('aria-expanded', String(!field.hidden));
		} else if (button.classList.contains('log-copy')) {
			flushFilter();
			if (visible(row)) copyText(formatEntry(row, 'raw'), button, 1);
		}
	});
	filter();
});
