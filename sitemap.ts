import type { MetadataRoute } from 'next';
export default function sitemap(): MetadataRoute.Sitemap { const base=process.env.NEXT_PUBLIC_APP_URL||'https://matchiva.example'; return ['','/policies','/privacy','/terms','/support','/premium'].map(path=>({url:`${base}${path}`,lastModified:new Date()})); }
