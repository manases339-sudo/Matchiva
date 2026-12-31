import type { Config } from 'tailwindcss';
const config: Config = { content: ['./app/**/*.{ts,tsx}', './components/**/*.{ts,tsx}'], theme: { extend: { colors: { ink:'#171321', plum:'#6D3B91', rose:'#F06A91', cream:'#FFF9F6' }, boxShadow:{ glow:'0 20px 70px rgba(109,59,145,.18)' } } }, plugins: [] };
export default config;
