# GlyphCheck Tools website

Public product, support, and privacy pages for the GlyphCheck and Review Ledger Windows apps.

## Local preview

From this directory, run a static file server:

```powershell
npx --yes serve .
```

The site uses root-relative URLs, so preview it through a server instead of opening HTML files directly.

## Structure

- `/` - shared product home page
- `/products/<product>/` - one page per product
- `/support/` - public support instructions
- `/privacy/` - privacy overview
- `/privacy/<product>/` - one stable privacy policy URL per product

## Check

```powershell
./scripts/check-site.ps1
```

The site is plain HTML and CSS. It has no framework, account system, analytics, advertising, external fonts, or third-party scripts.

## Production

The intended public origin is `https://products.purepage.one`. The Nginx HTTP configuration is stored in `deploy/products.purepage.one.nginx.conf`; HTTPS is added with Certbot after the DNS record points to the server.
