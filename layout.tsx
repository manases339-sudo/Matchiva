import type { Metadata } from 'next';
import './globals.css';
export const metadata: Metadata = { title:'Matchiva — Real people. Verified connections.', description:'Meet people with confidence on Matchiva, a modern dating community built around verified profiles and meaningful connections.', manifest:'/manifest.webmanifest', applicationName:'Matchiva', themeColor:'#6D3B91' };
export default function RootLayout({children}:{children:React.ReactNode}) { return <html lang="en"><body>{children}</body></html>; }
