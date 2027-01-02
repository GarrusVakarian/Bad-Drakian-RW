export type Draft = { text: string; start: number; end: number };
export type Edit = {
  text: string;
  deletions: ('back' | 'forward' | 'wordBack' | 'wordForward')[];
};

export function mergeDraft(
  saved: Draft | undefined,
  edit: Edit,
  limit: number,
) {
  let { text, start, end } = saved ?? { text: '', start: 0, end: 0 };
  for (const direction of edit.deletions) {
    if (start === end) {
      if (direction === 'wordBack') {
        start -= text.slice(0, start).match(/\S+\s*$|\s+$/)?.[0].length ?? 0;
      } else if (direction === 'wordForward') {
        end += text.slice(end).match(/^\s*\S+|^\s+/)?.[0].length ?? 0;
      } else if (direction === 'back') {
        start -= Array.from(text.slice(0, start)).pop()?.length ?? 0;
      } else {
        end += Array.from(text.slice(end))[0]?.length ?? 0;
      }
    }
    text = text.slice(0, start) + text.slice(end);
    end = start;
  }
  if (edit.text) {
    const space = limit - text.length + end - start;
    let inserted = edit.text.slice(0, Math.max(0, space));
    if (/[\uD800-\uDBFF]$/.test(inserted)) inserted = inserted.slice(0, -1);
    text = text.slice(0, start) + inserted + text.slice(end);
    start += inserted.length;
    end = start;
  }
  return { text, start, end };
}

export class SpeechDrafts {
  private saved = new Map<string, Draft>();
  channel?: string;
  private requests: string[] = [];

  request(key: string) {
    // DM coalesces a repeated binding until its first open is acknowledged.
    if (this.requests.at(-1) !== key) this.requests.push(key);
  }

  select(
    key: string,
    current: Draft,
    deletions: Edit['deletions'],
    limit: number,
  ) {
    if (this.channel && current.text) this.saved.set(this.channel, current);
    const saved = this.saved.get(key);
    this.saved.delete(key);
    const early = this.channel ? '' : current.text;
    this.channel = key;
    return mergeDraft(saved, { text: early, deletions }, limit);
  }

  // An older reply cannot adopt the current text or consume a pending Enter.
  confirm(key: string) {
    if (this.requests[0] === key) this.requests.shift();
    return !this.requests.length;
  }

  finish() {
    this.channel = undefined;
    this.requests.length = 0;
  }

  dismiss(closeAll = false) {
    this.saved.clear();
    // Server messages are ordered. If the new hotkey's open hasn't arrived
    // yet, Close All was issued before that request. Keep its early edits.
    if (closeAll && this.requests.length) return false;
    this.finish();
    return true;
  }
}
