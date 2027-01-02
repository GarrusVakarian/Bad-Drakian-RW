import { describe, expect, test } from 'bun:test';

import { mergeDraft, SpeechDrafts } from './drafts';

const limit = 2047;

describe('speech drafts', () => {
  const blank = { text: '', start: 0, end: 0 };

  test('isolates typing when two switches beat both replies', () => {
    const drafts = new SpeechDrafts();
    drafts.request('Admin');
    drafts.select('Admin', blank, [], limit);
    const privateDraft = { text: 'private\nnotes', start: 13, end: 13 };
    drafts.request('Say');
    expect(drafts.select('Say', privateDraft, [], limit)).toEqual(blank);
    expect(drafts.confirm('Admin')).toBe(false);
    expect(drafts.confirm('Say')).toBe(true);
    drafts.finish();
    expect(drafts.select('Admin', blank, [], limit)).toEqual(privateDraft);
    drafts.finish();
    expect(drafts.select('Admin', blank, [], limit)).toEqual(blank);
  });

  test('only the last reply can submit after switching back', () => {
    for (const [first, other] of [
      ['Say', 'Admin'],
      ['Admin', 'Say'],
    ]) {
      const drafts = new SpeechDrafts();
      drafts.request(first);
      drafts.request(first);
      drafts.request(other);
      drafts.request(first);
      expect(drafts.confirm(first)).toBe(false);
      expect(drafts.confirm(other)).toBe(false);
      expect(drafts.confirm(first)).toBe(true);
    }
  });

  test('keeps local, wall-piercing and targeted LOOC drafts separate', () => {
    const drafts = new SpeechDrafts();
    const local = { text: 'one\ntwo', start: 7, end: 7 };
    const targeted = { text: 'private', start: 7, end: 7 };
    drafts.select('LOOC', blank, [], limit);
    expect(drafts.select('SLOOC', local, [], limit)).toEqual(blank);
    expect(drafts.select('LOOC (WP)', targeted, [], limit)).toEqual(blank);
    expect(drafts.select('LOOC', blank, [], limit)).toEqual(local);
    drafts.finish();
    expect(drafts.select('SLOOC', blank, [], limit)).toEqual(targeted);
  });

  test('preserves selections and keeps second voice separate', () => {
    const drafts = new SpeechDrafts();
    const selected = { text: 'waves\nslowly', start: 6, end: 12 };
    drafts.select('Me', blank, [], limit);
    expect(drafts.select('Me II', selected, [], limit)).toEqual(blank);
    expect(drafts.select('Me', blank, [], limit)).toEqual(selected);
    const edit = { text: 'once', deletions: [] };
    expect(mergeDraft(selected, edit, limit)).toEqual({
      text: 'waves\nonce',
      start: 10,
      end: 10,
    });
  });

  test('applies early Backspace and Delete at the saved caret', () => {
    const draft = { text: 'a🙂bc', start: 3, end: 3 };
    const updated = mergeDraft(
      draft,
      { text: 'x', deletions: ['back', 'forward'] },
      limit,
    );
    expect(updated).toEqual({ text: 'axc', start: 2, end: 2 });
    expect(mergeDraft(draft, { text: '🙂', deletions: [] }, 6)).toEqual(draft);
  });

  test('merges word and boundary deletions with early text', () => {
    const draft = { text: 'waves once!', start: 10, end: 10 };
    const result = mergeDraft(
      draft,
      { text: 'twice', deletions: ['wordBack', 'forward'] },
      limit,
    );
    expect(result.text).toBe('waves twice');
  });

  test('a delayed Close All cannot erase a newer hotkey draft', () => {
    const drafts = new SpeechDrafts();
    drafts.select('Me', blank, [], limit);
    drafts.request('Admin');
    drafts.select('Admin', { text: 'waves', start: 5, end: 5 }, [], limit);
    expect(drafts.dismiss(true)).toBe(false);
    expect(drafts.channel).toBe('Admin');
    expect(drafts.confirm('Admin')).toBe(true);
    expect(drafts.select('Me', blank, [], limit)).toEqual(blank);
    expect(drafts.dismiss(true)).toBe(true);
    expect(drafts.channel).toBeUndefined();
  });

  test('dismissal clears drafts and pending switches', () => {
    const drafts = new SpeechDrafts();
    drafts.select('Me', blank, [], limit);
    drafts.request('Admin');
    drafts.select('Admin', { text: 'waves', start: 5, end: 5 }, [], limit);
    expect(drafts.dismiss()).toBe(true);
    expect(drafts.confirm('Me')).toBe(true);
    expect(drafts.select('Me', blank, [], limit)).toEqual(blank);
  });
});
