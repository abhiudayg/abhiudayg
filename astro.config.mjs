// @ts-check

import mdx from '@astrojs/mdx';
import sitemap from '@astrojs/sitemap';
import { defineConfig } from 'astro/config';
import { unified } from '@astrojs/markdown-remark';
import remarkMath from 'remark-math';
import rehypeKatex from 'rehype-katex';

import tailwindcss from '@tailwindcss/vite';

// https://astro.build/config
export default defineConfig({
  site: 'https://www.abhiudayg.dev',
  integrations: [
    mdx(),
    sitemap({
      filter: (page) => !page.includes('/rss.xml'),
      serialize(item) {
        item.lastmod = new Date();
        if (item.url === 'https://www.abhiudayg.dev/' || item.url === 'https://www.abhiudayg.dev') {
          item.priority = 1.0;
          item.changefreq = 'daily';
        } else if (item.url.includes('/scripts/')) {
          item.priority = 0.95;
          item.changefreq = 'weekly';
        } else if (item.url.includes('/blog/series/')) {
          item.priority = 0.9;
          item.changefreq = 'weekly';
        } else if (item.url.includes('/blog/')) {
          item.priority = 0.85;
          item.changefreq = 'weekly';
        } else {
          item.priority = 0.7;
          item.changefreq = 'monthly';
        }
        return item;
      },
    }),
  ],

  markdown: {
    processor: unified({
      remarkPlugins: [remarkMath],
      rehypePlugins: [rehypeKatex],
    }),
    syntaxHighlight: {
      type: 'shiki',
      excludeLangs: ['mermaid', 'math'],
    },
  },

  vite: {
    plugins: [tailwindcss()],
  },

  redirects: {
    '/loopback': '/scripts/loopback',
    '/loopbacks': '/scripts/loopback',
    '/share': '/scripts/share',
    '/shares': '/scripts/share',
    '/oom': '/scripts/oom',
    '/sitemap.xml': '/sitemap-index.xml',
  },
});