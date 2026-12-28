# PHPStan for WordPress Action

Run PHPStan on a WordPress plugin or theme in GitHub Actions. You do not need to
add PHPStan to your project's `composer.json` or install it yourself.

## Get started

1. In your plugin or theme repository, create `.github/workflows/phpstan.yml`.
2. Paste this workflow into the file:

   ```yaml
   name: PHPStan

   on: [push, pull_request]

   jobs:
     phpstan:
       runs-on: ubuntu-latest
       steps:
         - uses: actions/checkout@v5
         - uses: szepeviktor/phpstan-wordpress-action@master
           with:
             paths: |
               plugin.php
               inc/
             level: '5'
   ```

3. Replace `plugin.php` and `inc/` with the PHP file or directories **in your
   repository** that you want to check. Remove either line if you do not have
   that path. Commit and push the workflow file.

Open the **Actions** tab in GitHub and select **PHPStan** to see the result. A
failed run lists the files and lines that PHPStan wants you to fix. The workflow
also runs when you open or update a pull request.

`actions/checkout` downloads your code into the runner. This Action then installs
PHPStan, the [WordPress extension](https://github.com/szepeviktor/phpstan-wordpress),
and WordPress stubs in a temporary directory. It does not change your
`composer.json` or `composer.lock`.

## Action inputs

Add inputs under `with:` in the workflow. All inputs are optional.

| Input | What it does | Default |
| --- | --- | --- |
| `paths` | Files or directories to check, **one path per line**. Paths start at your repository root. | Uses the paths in your PHPStan configuration, or checks the repository root if there is no configuration. |
| `level` | How strict PHPStan should be. Higher levels find more problems and may require more precise types in your code. Start with `5` if you are new to PHPStan. | Uses the level in your PHPStan configuration, or `5` if there is no configuration. |
| `php-version` | PHP version used to run PHPStan. Set this to a version your project supports. | `8.3` |
| `configuration` | Path to your PHPStan configuration file. Use this when the file has a custom name or location. | Looks for `phpstan.neon`, then `phpstan.neon.dist`, then `phpstan.dist.neon` in the repository root. |
| `autoload-file` | Path to a PHP file that registers your project's custom autoloader. | None. |
| `wordpress-stubs-version` | Version of `php-stubs/wordpress-stubs` to use. Choose a release matching the WordPress version your project targets. | Latest version compatible with the extension. |

For example, a project targeting WordPress 6.6 can select the `6.6.2` stubs
release:

```yaml
- uses: szepeviktor/phpstan-wordpress-action@master
  with:
    paths: src/
    wordpress-stubs-version: '6.6.2'
```

If your repository already has a `phpstan.neon` file, the Action uses its paths,
level, exclusions, and other settings automatically. You can omit `paths` and
`level` from the workflow. For a configuration with a different filename, set
`configuration: path/to/your-file.neon`. An explicitly supplied `paths` or
`level` input overrides the corresponding setting in that configuration.

## If your project has other dependencies

The Action installs the analysis tools, not your plugin's or theme's own
dependencies. If your code uses Composer packages, install those dependencies
before running the Action:

```yaml
steps:
  - uses: actions/checkout@v5
  - uses: shivammathur/setup-php@v2
    with:
      php-version: '8.3'
      tools: composer:v2
  - run: composer install --no-interaction --no-progress
  - uses: szepeviktor/phpstan-wordpress-action@master
    with:
      paths: src/
```

If your project does not use Composer but has a custom autoloader, pass the PHP
file that registers it with `autoload-file`. For classes or functions outside
the paths being checked, you can also use PHPStan's `scanDirectories` and
`scanFiles` settings in a [configuration file](https://phpstan.org/config-reference).
