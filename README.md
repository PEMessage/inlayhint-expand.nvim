# InlayHint Expand

A Neovim plugin to expand LSP inlay hints into actual text.

## Installation

### Using [lazy.nvim](https://github.com/folke/lazy.nvim)

```lua
{
    'PEMessage/inlayhint-expand.nvim',
    cmd = {'InlayHintExpand'},
    opts = {},
}
```

### Using [packer.nvim](https://github.com/wbthomason/packer.nvim)

```lua
use {
    'PEMessage/inlayhint-expand.nvim',
    config = function()
        require('inlayhint-expand').setup()
    end
}
```

## Configuration

The plugin uses a `setup()` function for configuration:

```lua
require('inlayhint-expand').setup {}
```

## Commands

- `:InlayHintExpand` - Expand inlay hints in the current line or visual selection

## Usage

In normal mode, place your cursor on a line with inlay hints and press your configured keymap (default `<leader>th`) to expand them into actual text.

In visual mode, select a range and use the keymap or command to expand hints within that range.

## Requirements

- Neovim 0.9.0 or later
- LSP client with inlay hint support enabled
