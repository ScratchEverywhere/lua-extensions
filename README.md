# Scratch Everywhere! Lua Extensions

A collection of Lua extensions for Scratch Everywhere!, including ports of
TurboWarp extensions. These extensions let you for example, store files
to the SD Card.

> [!WARNING]
> Custom extensions in Scratch Everywhere! are still in development.

# Building guide for Windows

To build the Lua extensions in Windows, you will need to follow these steps:

- **Installing the tools**
Firstly, install Bun from `https://bun.com/docs/installation`
Then, Download the Source Code from the Extension in Github as a
ZIP file and extract it. `https://github.com/ScratchEverywhere/lua-extensions`
Finally download seec from `https://github.com/ScratchEverywhere/seec/releases` 
and rename the .exe file to seec.exe and put it in the main folder from
lua-extensions.
Open Powershell in the extracted source code and type `bun install`

- **Compiling the Extension for the editor**
In Powershell type
`bun build custom/files/dummy.ts --outfile localfiles.js --target browser`
There will be a file named `localfiles.js`. This is the extension for the editor.

- **Compiling the extension for the SE! Runtime**
Create a folder in the main directory called `bin`
Open Powershell in the `/lua-extensions-main/custom/files` folder and type:
`..\..\seec.exe -o ..\..\bin\localfiles.see`
Now there should be a file called `localfiles.see` in the `bin` folder.
This is the extension for the SE! Runtime.

# Building guide for Linux

To build the Lua extensions, use `bun`:

```sh
bun build.ts
```

The compiled extensions can be found in the `bin` folder.

Then it should be as simple as copying the `.see` files to
`scratch-everywhere/extensions` and running Scratch Everywhere!!

# Using in an Editor

`bun` will also build JavaScript versions of the extensions. These are intended
for use in a Scratch editor that supports loading custom extensions.

> [!NOTE]
> These extensions will likely not work correctly in the editor.

# Notes
This extension lets you store .txt files locally.
