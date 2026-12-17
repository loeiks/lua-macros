- `macros.ahk`: your macros (key name -> action). This is the file you edit.
- `luamacros_engine.ahk`: entry point started by `Start.ahk`; it includes `macros.ahk`.

You can add more `.ahk` files here and `#Include` them from `macros.ahk` to keep things organized.
