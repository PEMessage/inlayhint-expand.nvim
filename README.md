# InlayHint Expand

A Neovim plugin to expand LSP inlay hints into actual text.

## Installation

### Using [lazy.nvim](https://github.com/folke/lazy.nvim)

```lua
{
  'your-username/inlayhint-expand.nvim',
  config = function()
    require('inlayhint-expand').setup({
      keymap = '<leader>th',  -- Keymap for expanding inlay hints
      create_commands = true, -- Create user commands
    })
  end,
  -- Lazy load on LspAttach when inlay hints are likely available
  event = 'LspAttach',
}
```

### Using [packer.nvim](https://github.com/wbthomason/packer.nvim)

```lua
use {
  'your-username/inlayhint-expand.nvim',
  config = function()
    require('inlayhint-expand').setup()
  end
}
```

## Configuration

The plugin uses a `setup()` function for configuration:

```lua
require('inlayhint-expand').setup({
  -- Keymap to trigger inlay hint expansion (set to false to disable)
  keymap = '<leader>th',

  -- Whether to create user commands
  create_commands = true,
})
```

### Options

| Option | Type | Default | Description |
|--------|------|---------|-------------|
| `keymap` | `string\|false` | `'<leader>th'` | Keymap to expand inlay hints. Set to `false` to disable. |
| `create_commands` | `boolean` | `true` | Whether to create `:InlayHintExpand` and `:InlayHintExpandBuffer` commands. |

## Commands

- `:InlayHintExpand` - Expand inlay hints in the current line or visual selection
- `:InlayHintExpandBuffer` - Expand all inlay hints in the current buffer

## Usage

In normal mode, place your cursor on a line with inlay hints and press your configured keymap (default `<leader>th`) to expand them into actual text.

In visual mode, select a range and use the keymap or command to expand hints within that range.

## Features

- **Lazy-loaded**: Core functionality is only loaded when needed
- **Range support**: Works in both normal and visual mode
- **Buffer-wide expansion**: Expand all hints in a buffer at once
- **Configurable**: Set up your preferred keymap and disable commands if needed

## Requirements

- Neovim 0.9.0 or later
- LSP client with inlay hint support enabled
