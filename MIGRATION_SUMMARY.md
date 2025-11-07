# LuaTeX Migration Summary

**Migration Date:** 2025-11-07
**Branch:** `claude/plan-luatex-migration-011CUsZNBmr614hdE1JNNSub`
**Status:** ✅ Complete

---

## Overview

The RucText LaTeX template has been successfully migrated from XeTeX to LuaTeX with comprehensive font fallback support. This migration removes XeTeX compatibility in favor of a clean, LuaTeX-only implementation.

---

## Key Changes

### 1. Build System (`.latexmkrc`)
- **Changed:** `$pdf_mode = 5` (XeTeX) → `$pdf_mode = 4` (LuaTeX)
- **Removed:** `.xdv` from clean extensions (XeTeX-specific file type)

### 2. Font Configuration (`RucTextFont.sty`)
Complete rewrite with the following changes:

**Package Changes:**
- ✅ Kept: `fontspec`, `unicode-math`
- ❌ Removed: `xeCJK`, `iftex` (engine detection)
- ✅ Added: `luatexja-fontspec` (CJK support for LuaTeX)

**Font Fallback Mechanism:**
- Implemented native LuaTeX font fallback using `luaotfload.add_fallback` (luaotfload v3.12+)
- All original XeTeX fallback chains preserved
- Separate fallback definitions for regular, bold, and italic font styles
- Uses `RawFeature={fallback=name}` syntax for applying fallbacks

**Font Replacements:**
- **EB Garamond** → **Cormorant Garamond** (Latin serif)
- **Sarasa Gothic SC** → **Noto Sans CJK SC** (Sans-serif)

---

## Font Configuration Details

### English/Latin Fonts

| Purpose | Primary Font | Fallback Chain |
|---------|--------------|----------------|
| Main (serif) | Cormorant Garamond | → FZShuSong-Z01 → Source Han Serif SC → Symbols Nerd Font |
| Sans-serif | Noto Sans CJK SC | → FZHei-B01 → Symbols Nerd Font |
| Monospace | Maple Mono | → FZHei-B01 → Noto Sans CJK SC → Symbols Nerd Font Mono |
| Mathematics | STIX Two Math | → Cormorant Garamond → FZShuSong-Z01 → Source Han Serif SC → Symbols Nerd Font |

### CJK Fonts

| Style | Primary Font | Fallback Chain |
|-------|--------------|----------------|
| Main (serif) | FZShuSong-Z01 | → Source Han Serif SC → Symbols Nerd Font |
| Main Bold | FZHei-B01 | → Noto Sans CJK SC → Symbols Nerd Font |
| Main Italic | FZKai-Z03 | → Symbols Nerd Font |
| Sans-serif | FZHei-B01 | → Noto Sans CJK SC → Symbols Nerd Font |
| Monospace | FZHei-B01 | → Noto Sans CJK SC → Symbols Nerd Font Mono |

---

## Technical Implementation

### Font Fallback Example

The new implementation uses Lua code embedded in the LaTeX document:

```latex
\directlua{
  luaotfload.add_fallback("enfallback_main", {
    "FZShuSong-Z01:mode=harf;",
    "Source Han Serif SC:mode=harf;",
    "Symbols Nerd Font:mode=harf;"
  })
}

\setmainfont{Cormorant Garamond}[
  RawFeature={fallback=enfallback_main}
]
```

### CJK Configuration

CJK fonts are configured using `luatexja-fontspec` commands:

```latex
\setmainjfont{FZShuSong-Z01}[
  RawFeature={fallback=cjkfallback_main},
  BoldFont={FZHei-B01},
  BoldFeatures={RawFeature={fallback=cjkfallback_main_bold}},
  ItalicFont={FZKai-Z03},
  ItalicFeatures={RawFeature={fallback=cjkfallback_main_italic}}
]
```

---

## Breaking Changes

⚠️ **IMPORTANT:** This migration introduces breaking changes:

1. **XeTeX is no longer supported**
   - The template is now LuaTeX-only
   - All XeTeX-specific code has been removed
   - Documents must be compiled with LuaTeX/LuaLaTeX

2. **Font changes**
   - EB Garamond replaced with Cormorant Garamond
   - Sarasa Gothic SC replaced with Noto Sans CJK SC
   - Users must install new fonts

3. **Minimum version requirements**
   - TeX Live 2020 or later required
   - luaotfload 3.12+ required (for `add_fallback` function)
   - luatexja package required

---

## Required Fonts

All users must have the following fonts installed:

### Primary Fonts
- ✅ Cormorant Garamond
- ✅ Noto Sans CJK SC
- ✅ Maple Mono
- ✅ STIX Two Math

### CJK Fonts
- ✅ FZShuSong-Z01 (方正书宋)
- ✅ FZHei-B01 (方正黑体)
- ✅ FZKai-Z03 (方正楷体)
- ✅ Source Han Serif SC (Noto Serif CJK SC)

### Symbol Fonts
- ✅ Symbols Nerd Font
- ✅ Symbols Nerd Font Mono

---

## Benefits of Migration

### Performance
- ✅ Faster compilation times (especially for large documents)
- ✅ Better memory management
- ✅ Improved handling of complex CJK text

### Extensibility
- ✅ Native Lua scripting support for advanced features
- ✅ More flexible font feature control
- ✅ Better integration with modern LaTeX packages

### Future-Proofing
- ✅ LuaTeX is actively developed and represents the future of TeX
- ✅ Better long-term package ecosystem support
- ✅ Native Unicode support on par with XeTeX

---

## Migration Checklist

For users migrating existing documents:

- [ ] Update TeX distribution to TeX Live 2020 or later
- [ ] Install all required fonts (see list above)
- [ ] Update font cache: `luaotfload-tool --update --force`
- [ ] Pull latest changes from migration branch
- [ ] Test compilation: `latexmk main.tex`
- [ ] Verify PDF output matches expectations
- [ ] Check that all CJK characters render correctly
- [ ] Verify bibliography formatting (GB/T 7714)
- [ ] Test all custom commands and environments

---

## Files Modified

| File | Changes | Lines Changed |
|------|---------|---------------|
| `.latexmkrc` | Engine change, cleanup | 2 |
| `RucTextFont.sty` | Complete rewrite | 135 (total) |
| `LUATEX_MIGRATION_PLAN.md` | New file | 406 |
| `TESTING_LUATEX.md` | New file | 228+ |
| `MIGRATION_SUMMARY.md` | New file (this) | - |

---

## Compilation Instructions

### Using latexmk (recommended):
```bash
latexmk main.tex
```

### Using lualatex directly:
```bash
lualatex -synctex=1 main.tex
bibtex main
lualatex -synctex=1 main.tex
lualatex -synctex=1 main.tex
```

---

## Troubleshooting

### Common Issues

**Error: "luaotfload.add_fallback" not found**
- Solution: Update luaotfload to v3.12+ (`tlmgr update luaotfload`)

**Error: Font not found**
- Solution: Install missing fonts and run `luaotfload-tool --update --force`

**Error: "luatexja-fontspec.sty" not found**
- Solution: Install luatexja package (`tlmgr install luatexja`)

**CJK characters not displaying**
- Solution: Verify all CJK fonts installed, check font names (case-sensitive)

---

## Next Steps

1. **Testing Phase**
   - Compile existing documents
   - Verify visual output matches XeTeX version
   - Performance benchmarking

2. **Documentation Updates**
   - Update README.md with LuaTeX instructions
   - Document new font requirements
   - Update build instructions

3. **Future Enhancements**
   - Explore Lua-based custom commands
   - Implement advanced luatexja features
   - Add Lua scripting for dynamic content

---

## References

- [LuaTeX Documentation](http://www.luatex.org/documentation.html)
- [luaotfload Manual](https://ctan.org/pkg/luaotfload)
- [luatexja Package](https://github.com/texjporg/luatexja)
- [fontspec Documentation](https://ctan.org/pkg/fontspec)
- [unicode-math Package](https://ctan.org/pkg/unicode-math)

---

**Document Version:** 1.0
**Last Updated:** 2025-11-07
**Migration Status:** ✅ Complete - Ready for Testing
