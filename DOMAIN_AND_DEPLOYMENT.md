# Getting Matchiva online

The source code cannot make a website publicly searchable by itself. A public deployment needs hosting, a domain and DNS configuration.

1. Create a GitHub repository and push this project.
2. Create a Supabase project and apply the SQL migration.
3. Import the GitHub repository into Vercel.
4. Add the public Supabase URL and anon key as Vercel environment variables. Add any server-only payment secrets only as server environment variables, never in `NEXT_PUBLIC_*` variables.
5. Deploy and test the Vercel-provided HTTPS URL.
6. Register a domain such as `matchiva.app` or `matchiva.co.ke` through a registrar after checking availability and renewal cost. No domain has been purchased or reserved by this project.
7. Add the domain to Vercel, configure the DNS records Vercel supplies, and update Supabase Auth allowed redirect URLs.
8. Test camera permissions, email verification, profile approval and all security policies on real Android/iPhone devices.

A `.app` domain requires HTTPS, which Vercel provides when configured. Domain registration is not normally free. A Vercel subdomain can be used for an initial no-domain test deployment.
