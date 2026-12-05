# depage-graphics

**Resizing and optimizing images.**

depage-graphics resizes, crops and thumbs an image with whichever tool the
server has — the gd extension, imagick, or the imagemagick and graphicsmagick
binaries. `Imgurl` does the same for an url, which is what a page that shows
thumbnails needs.

## Features

- **Four backends.** `gd` needs nothing, `imagick` is the php extension, and
  `im` and `gm` shell out to the imagemagick and graphicsmagick binaries. The
  last two fall back to gd when the binary is missing.
- **An action chain.** `addResize()`, `addCrop()`, `addThumb()`,
  `addThumbfill()` and `addBackground()` all return the graphics object, so a
  job is one expression and the actions run in order.
- **Formats.** jpg, jpeg, png, gif and webp are read and written by every
  backend; imagick also reads tif, tiff, pdf and eps.
- **Optimizers.** `jpegtran`, `jpegoptim`, `optipng` and `pngcrush` are run
  over the result when they are installed.
- **A memory limit.** The imagick limits are set per instance, so a large image
  cannot take the process down.
- **Url rendering.** `Imgurl` reads the actions out of the url, writes the
  result into a cache directory and serves it from there.
- **The cache is by mtime.** A cached image is reused until the source is newer,
  so a changed image is picked up without clearing anything.

## Requirements

- **PHP >= 8.3**
- the `gd` extension, or the `imagick` extension
- the imagemagick or graphicsmagick binaries, for the `im` and `gm` backends

## Installation

```sh
composer require depage/graphics
```

## Usage

Build a graphics object and describe the job:

```php
use Depage\Graphics\Graphics;

$graphics = Graphics::factory();

$graphics
    ->addResize(300, 200)
    ->addCrop(100, 100)
    ->render('photo.jpg', 'thumb.png');
```

The source can be larger than the target; `addResize()` keeps the ratio and
`addCrop()` cuts to the exact size.

### Backends

```php
$graphics = Graphics::factory(['extension' => 'gd']);        // the default
$graphics = Graphics::factory(['extension' => 'imagick']);   // the php extension
$graphics = Graphics::factory(['extension' => 'im']);        // the convert binary
$graphics = Graphics::factory(['extension' => 'gm']);        // the gm binary
```

`im` and `gm` look for their binary with `which()` and fall back to gd with a
warning when it is missing. An explicit path skips the lookup:

```php
$graphics = Graphics::factory(['extension' => 'im', 'executable' => '/usr/bin/convert']);
```

### Actions

```php
$graphics->addResize($width, $height);              // keep the ratio
$graphics->addCrop($width, $height, $x, $y);        // cut to an exact size
$graphics->addThumb($width, $height);               // a thumbnail
$graphics->addThumbfill($width, $height, $cx, $cy); // fill a square, centred
$graphics->addBackground('#ffffff');                // behind a transparent image
$graphics->setQuality(80);
```

`addThumbfill()` takes the centre as a percentage, so `addThumbfill(200, 200)`
centres the crop.

Which formats a backend handles:

```php
$graphics->canRead('webp');       // true
$graphics->canWrite('pdf');       // false
```

### Options

```php
$graphics = Graphics::factory([
    'extension' => 'im',
    'quality' => 80,
    'format' => 'webp',
    'background' => 'transparent',
    'optimize' => true,
    'optimizers' => ['pngcrush', 'optipng'],
    'limits' => ['memory' => '256MiB', 'map' => '512MiB'],
]);
```

`optimize` runs the optimizers over the rendered file. `limits` are the imagick
memory limits.

### Urls

`Imgurl` takes the actions from the url itself. The actions sit between the
source and the output extension:

```
https://example.com/photo.jpg.resize-300x200.quality-80.png
```

```php
use Depage\Graphics\Imgurl;

$imgurl = new Imgurl([
    'extension' => 'gd',
    'baseUrl' => 'https://example.com/',
    'cachePath' => '/var/cache/depage/graphics/',
    'relPath' => '/var/www/example/',
]);

$imgurl->render()->display();
```

`render()` without an argument uses the current request, and `display()` sends
the headers and the image. The result is written to `cachePath` and reused
while the source is unchanged.

The actions and their shortcuts:

| action | shortcut | parameters |
| --- | --- | --- |
| `resize` | `r` | `300x200` |
| `crop` | `c` | `100x100`, or `100x100-10-20` for the offset |
| `thumb` | `t` | `150x150` |
| `thumbfill` | `tf` | `200x200`, or `200x200-40-60` for the centre |
| `background` | `bg` | `ffffff` |
| `quality` | `q` | `80` |

Several actions chain, separated by a dot:

```
https://example.com/photo.jpg.thumbfill-200x200.crop-100x100.q80.png
```

Paths can also be given without an http base, by defining `DEPAGE_PATH` and
`DEPAGE_CACHE_PATH`.

## Development

```sh
make test       # run the PHPUnit test suite
make cs         # check the code style
make compat     # check the PHP version compatibility
make doc        # generate the API documentation
```

## License (dual)

- GPL-2.0: <https://www.gnu.org/licenses/gpl-2.0.html>
- MIT: <https://opensource.org/licenses/MIT>