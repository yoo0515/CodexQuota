# Third-party notices

CodexQuota uses Apple's system AppKit, Foundation, Objective-C runtime and Swift runtime. It has no third-party Swift Package dependencies. Apple's frameworks are provided by macOS and are not relicensed under MIT.

## Touch Bär — API usage reference

The Control Strip and system-modal selector sequence was informed by [a2/touch-baer](https://github.com/a2/touch-baer), particularly its AppDelegate example. CodexQuota's runtime selector checks, Swift UI and bridge implementation were written for this project. The reference license is retained conservatively:

MIT License

Copyright (c) 2017 Alexsander Akers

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

## Codex — external runtime, not bundled

[OpenAI Codex](https://github.com/openai/codex) is an independently installed external executable. Its repository is Apache-2.0 licensed. CodexQuota does not redistribute its binary or source, modify its credential store, or claim rights to its name or trademarks. The local executable is invoked through its documented app-server protocol. The MIT license for CodexQuota does not cover Codex, OpenAI services, account access or service terms.

## Original assets

The three-cell battery icon is an original geometric design rendered by `scripts/GenerateIcon.swift`. The PNG, ICNS and generator are covered by the project's MIT license. No OpenAI or Apple logos, icon packs, fonts, generated third-party artwork or CountdownTimer code are bundled. CountdownTimer was a conceptual reference supplied in the original requirements; its source was not copied.
