import { type CSSProperties, memo } from 'react';

import { sanitizeHTML } from '../sanitize';

type Props = {
  html: string;
  style?: CSSProperties;
};

export const SanitizedHTML = memo(({ html, style }: Props) => {
  const sanitized = sanitizeHTML(html);
  // eslint-disable-next-line react/no-danger
  return <div style={style} dangerouslySetInnerHTML={{ __html: sanitized }} />;
});
