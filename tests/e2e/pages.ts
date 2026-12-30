import { readdirSync } from 'fs';
import { join } from 'path';

const root = join(__dirname, '..', '..');

const htmlFiles = (dir: string) =>
  readdirSync(join(root, dir))
    .filter((file) => file.endsWith('.html'))
    .sort()
    .map((file) => `/${dir ? `${dir}/` : ''}${file}`);

/**
 * Every page on the site, read from disk so that a new page is tested
 * without anyone having to add it to a list.
 */
export const sitePages = htmlFiles('');
export const newsletterPages = htmlFiles('newsletters');
export const allPages = [...sitePages, ...newsletterPages];
