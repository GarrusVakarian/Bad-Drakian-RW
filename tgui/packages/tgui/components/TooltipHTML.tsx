/**
 * @file
 * @license MIT
 */

import { Tooltip } from 'tgui-core/components';

import type { TooltipProps } from '.';
import { SanitizedHTML } from './SanitizedHTML';

type TooltipHTMLProps = Omit<TooltipProps, 'content'> & { html: string };

export const TooltipHTML = ({ html, ...props }: TooltipHTMLProps) => (
  <Tooltip {...props} content={<SanitizedHTML html={html} />} />
);
