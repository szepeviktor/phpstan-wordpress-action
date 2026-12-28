# PHPStan for WordPress Action

Run PHPStan on WordPress plugins and themes in GitHub Actions without changing the project's Composer configuration.

## Usage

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

The Action installs PHPStan and
[`szepeviktor/phpstan-wordpress`](https://github.com/szepeviktor/phpstan-wordpress)
in the runner's temporary directory. Your repository does not need a Composer
configuration or a PHPStan installation.

## Inputs

| Input | Description | Default |
| --- | --- | --- |
| `php-version` | PHP version used to run PHPStan | `8.3` |
| `paths` | Paths to analyze, one per line | Repository root without a configuration; otherwise the configuration's paths |
| `level` | PHPStan rule level | `5` without a configuration; otherwise the configuration's level |
| `configuration` | Path to an existing PHPStan configuration file | Auto-detect `phpstan.neon`, `phpstan.neon.dist`, or `phpstan.dist.neon` |
| `autoload-file` | Path to an additional project autoload file | None |
| `wordpress-stubs-version` | Version or Composer constraint for `php-stubs/wordpress-stubs` matching the target WordPress release | Latest compatible version |

For project-specific classes and functions outside the analyzed paths, supply
`autoload-file` or configure PHPStan's `scanDirectories` and `scanFiles`. If the
project has Composer dependencies, install them in a separate workflow step
first. The Action does not modify the project's `composer.json` or lockfile.

For projects targeting an older WordPress release, set `wordpress-stubs-version`
to the matching stubs release, for example `6.6.2` for WordPress 6.6.
