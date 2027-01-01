# Third-Party Licenses & Notices

FilmTriangle bundles and interoperates with the following third-party resources and tools:

## YahiaAngelo/Film-Luts (Bundled `.cube` LUTs & Catalog)

Bundled `.cube` files in `Sources/FilmTriangle/Resources/BundledLUTs/` and catalog metadata in `Sources/FilmTriangle/Resources/film_luts.json` are sourced from [YahiaAngelo/Film-Luts](https://github.com/YahiaAngelo/Film-Luts) (converted from open-source GIMP/G'MIC film-emulation LUTs).

```text
MIT License

Copyright (c) 2024 Yahia

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## FFmpeg & FFprobe (External Runtime Dependency)

FilmTriangle does not bundle or link against FFmpeg libraries. It invokes the user's separately installed `ffmpeg` and `ffprobe` command-line binaries at runtime. FFmpeg is licensed under the LGPL v2.1+ or GPL v2+ depending on how it is built; see [ffmpeg.org/legal.html](https://ffmpeg.org/legal.html).

## Film & Trademark Notice

Preset names reference well-known films, television series, and film stocks solely as descriptive stylistic inspirations for color grading, aspect ratio, grain, and audio emulation. FilmTriangle is not affiliated with or endorsed by any studio, filmmaker, camera manufacturer, or film stock brand.
